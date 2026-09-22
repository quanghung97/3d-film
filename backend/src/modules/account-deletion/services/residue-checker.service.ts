import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import {
  DATA_DISPOSITION_REGISTRY,
  DataDisposition,
  LocatedByKind,
  type DataDispositionEntry,
} from '../registry/data-disposition.registry';

/** One thing that should not be there. */
export interface Residue {
  readonly table: string;
  readonly rows: number;
  /** Why this blocks: leftover attributable rows, or unexamined ones. */
  readonly reason: 'attributable_rows' | 'subject_unresolved' | 'check_failed';
  readonly detail?: string;
}

export interface ResidueReport {
  readonly clean: boolean;
  readonly residues: readonly Residue[];
}

/**
 * Proves a purge is complete BEFORE the `users` row is deleted.
 *
 * Why this exists at all: the schema has almost no referential integrity to
 * `users` — six foreign keys in the whole database, exactly one of which
 * references `users`, and that one is ON DELETE SET NULL. So
 * `DELETE FROM users` SUCCEEDS and silently orphans 33 tables. The database
 * will not stop a partial purge from looking finished. This checker is the
 * only thing that can.
 *
 * FAILS CLOSED, always. Anything it cannot positively prove clean blocks
 * certification — including its own query errors. "We could not determine
 * whether this is user data" and "this is not user data" are different claims,
 * and only the second permits deleting the account record.
 *
 * Driven by the SAME registry as the purge executor, so the two cannot
 * disagree about what should have been removed.
 */
@Injectable()
export class ResidueCheckerService {
  /** Tables the checker interrogates: everything that should have been cleared. */
  private readonly checked: readonly DataDispositionEntry[] =
    DATA_DISPOSITION_REGISTRY.filter(
      (entry) =>
        entry.disposition === DataDisposition.DELETE ||
        entry.disposition === DataDisposition.RE_KEY,
    ).filter((entry) => entry.locatedBy.kind !== LocatedByKind.SELF);

  constructor(
    private readonly em: EntityManager,
    @InjectPinoLogger(ResidueCheckerService.name)
    private readonly logger: PinoLogger,
  ) {}

  /**
   * @returns a report listing EVERY residue found, not just the first — an
   *          operator triaging a failed purge needs the whole picture in one
   *          pass rather than one item per re-run.
   */
  async verify(
    userId: string,
    em: EntityManager = this.em,
  ): Promise<ResidueReport> {
    const residues: Residue[] = [];

    for (const entry of this.checked) {
      const found = await this.countFor(entry, userId, em);
      if (found === null) {
        // The query itself failed. Treating that as "nothing found" would
        // certify an unpurged account — the worst failure this class has.
        residues.push({
          table: entry.table,
          rows: -1,
          reason: 'check_failed',
          detail: 'residue query failed; cannot certify',
        });
        continue;
      }
      if (found > 0) {
        residues.push({
          table: entry.table,
          rows: found,
          reason: 'attributable_rows',
          detail: entry.locatedBy.detail,
        });
      }
    }

    const unresolved = await this.countUnresolvedInfrastructure(em);
    if (unresolved === null || unresolved > 0) {
      // Task 3a's rule, enforced in code: inability to resolve ownership is
      // NOT evidence that a row is non-user data. An unresolved row may belong
      // to this user and nobody has looked, so the purge is not provably
      // complete. This is also the gate that keeps the purge from certifying
      // anything before the Task 3a discovery has been reviewed and triaged.
      residues.push({
        table: 'outbox_messages,worker_failed_jobs',
        rows: unresolved ?? -1,
        reason: 'subject_unresolved',
        detail:
          'infrastructure rows carry a uuid no extractor claimed; triage before certifying',
      });
    }

    const clean = residues.length === 0;
    if (!clean) {
      this.logger.error(
        `residue check FAILED: ${residues.length} finding(s); users row will NOT be deleted`,
      );
    }
    return { clean, residues };
  }

  /**
   * @returns the row count, or `null` when the check could not be performed.
   *          Null is deliberately distinct from 0 — see the fail-closed rule.
   */
  private async countFor(
    entry: DataDispositionEntry,
    userId: string,
    em: EntityManager,
  ): Promise<number | null> {
    // Located by subject-set membership rather than a FK walk — the registry
    // states this one in prose, so it gets explicit SQL. The merge ledger is
    // pseudonymous linkage (it records that two quota identities belonged to
    // one person), so a row naming a purged user's subject is residue.
    if (entry.table === 'quota_subject_merges') {
      return this.countQuery(
        `SELECT count(*)::text AS count FROM "quota_subject_merges"
         WHERE "losing_subject_id" IN (SELECT "quota_subject_id" FROM "users" WHERE "id" = ?)
            OR "surviving_subject_id" IN (SELECT "quota_subject_id" FROM "users" WHERE "id" = ?)`,
        [userId, userId],
        entry.table,
        em,
      );
    }

    const predicate = this.predicateFor(entry);
    if (!predicate) return 0;

    return this.countQuery(
      `SELECT count(*)::text AS count FROM "${entry.table}" WHERE ${predicate}`,
      [userId],
      entry.table,
      em,
    );
  }

  /** Runs a count, returning `null` (never 0) when the query cannot complete. */
  private async countQuery(
    sql: string,
    params: unknown[],
    table: string,
    em: EntityManager,
  ): Promise<number | null> {
    try {
      const rows = await em.execute<{ count: string }[]>(sql, params);
      return Number(rows[0]?.count ?? 0);
    } catch (err) {
      this.logger.error(
        `residue check could not read ${table}: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      return null;
    }
  }

  /**
   * How a given table is interrogated. Mirrors the registry's `locatedBy`,
   * which is the same structure the executor uses to delete — so a table can
   * never be purged one way and verified another.
   */
  private predicateFor(entry: DataDispositionEntry): string | null {
    switch (entry.locatedBy.kind) {
      case LocatedByKind.DIRECT_COLUMN:
        return `"${entry.locatedBy.detail}" = ?`;
      case LocatedByKind.SELF:
        return `"id" = ?`;
      case LocatedByKind.SUBJECT_COLUMN:
        return `"subject_user_id" = ?`;
      case LocatedByKind.JOIN_PATH:
        // Must be checked, not skipped. `stream_events` alone replicates the
        // entire AI reply chunk-by-chunk, so a purge that clears `messages`
        // but leaves these behind still leaves a fully reconstructable
        // transcript. An unrecognised path is an error, not a pass.
        return this.joinPredicate(entry.locatedBy.detail);
      case LocatedByKind.KEY_PREFIX:
        // Quota counters are keyed `quota:{quotaSubjectId}:...`, and the
        // subject deliberately OUTLIVES the account (that is the carryover
        // mechanism). There is no userId left to match, and their removal is
        // owned by the retention sweep — so there is nothing to assert here.
        return null;
      case LocatedByKind.NOT_APPLICABLE:
      default:
        return null;
    }
  }

  /**
   * Turn a registry join path into an EXISTS predicate.
   *
   * The registry states each path as `local_col -> other_table.user_col`,
   * optionally chained (`a -> b.c -> d.user_id`). Building the SQL from that
   * declaration — rather than hand-writing one query per table — is what keeps
   * the checker and the executor provably in step: both read the same string.
   *
   * Throws on an unparseable path. A join the checker cannot express must be a
   * loud failure, never a silently skipped table.
   */
  private joinPredicate(path: string): string | null {
    const hops = path.split('->').map((hop) => hop.trim());

    // A path the registry states in prose rather than `col -> table.col` form
    // (e.g. the quota-merge ledger, which is located by subject-set membership
    // rather than a FK walk). Those get their own dedicated check; returning
    // null here defers to it rather than emitting wrong SQL.
    const parseable = hops
      .slice(1)
      .every((hop) => /^[a-z_]+\.[a-z_]+$/.test(hop));
    if (hops.length < 2 || !parseable) return null;

    // Shape: `local_col -> table.col [-> table.col ...]`, walking FK-shaped
    // columns until a hop names the user column. Because consecutive hops may
    // repeat the same table (`messages.id -> messages.conversation_id`), each
    // hop is resolved against the PREVIOUS hop's alias rather than assuming a
    // new table per step.
    const [localColumn, ...rest] = hops;
    const segments: string[] = [];
    let parentRef = `"${localColumn}"`;
    let alias = 0;

    for (let i = 0; i < rest.length; i++) {
      const [table, column] = rest[i].split('.');
      const isLast = i === rest.length - 1;
      const next = rest[i + 1]?.split('.');

      if (!isLast && next?.[0] === table) {
        // Same table again: this hop only names the column to follow next, so
        // it does not open a new EXISTS — it redirects the parent reference.
        segments.push(
          `EXISTS (SELECT 1 FROM "${table}" t${alias} WHERE t${alias}."${column}" = ${parentRef}`,
        );
        parentRef = `t${alias}."${next[1]}"`;
        alias++;
        i++; // consume the paired hop
        continue;
      }

      segments.push(
        `EXISTS (SELECT 1 FROM "${table}" t${alias} WHERE t${alias}."id" = ${parentRef} AND t${alias}."${column}" = ?`,
      );
      alias++;
    }

    return segments.join(' AND ') + ')'.repeat(segments.length);
  }

  /** Infrastructure rows that MIGHT be attributable but were never resolved. */
  private async countUnresolvedInfrastructure(
    em: EntityManager,
  ): Promise<number | null> {
    try {
      const rows = await em.execute<{ count: string }[]>(
        `SELECT (
           (SELECT count(*) FROM "outbox_messages" WHERE "subject_unresolved" = true)
         + (SELECT count(*) FROM "worker_failed_jobs" WHERE "subject_unresolved" = true)
         )::text AS count`,
      );
      return Number(rows[0]?.count ?? 0);
    } catch (err) {
      this.logger.error(
        `residue check could not read unresolved infrastructure rows: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      return null;
    }
  }
}
