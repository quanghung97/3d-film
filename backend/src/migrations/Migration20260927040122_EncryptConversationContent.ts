import { Migration } from '@mikro-orm/migrations';
import { EncryptedType } from '../common/database/encrypted.type';

export class Migration20260927040122_EncryptConversationContent extends Migration {
  private readonly encrypted = new EncryptedType();
  private readonly batchSize = 500;

  override isTransactional(): boolean {
    return false;
  }

  override async up(): Promise<void> {
    this.assertEncryptionKey();
    await this.execute(
      `alter table "stream_events" add column if not exists "content" text null`,
    );
    await this.encryptScalarColumn('conversations', 'title');
    await this.encryptScalarColumn('messages', 'content');
    await this.encryptScalarColumn('message_reports', 'reason');
    await this.encryptStreamContent();
    await this.assertForwardComplete();
    await this.execute(
      `alter table "messages" alter column "content" drop default`,
    );
  }

  override async down(): Promise<void> {
    this.assertEncryptionKey();
    await this.decryptStreamContent();
    await this.decryptScalarColumn('message_reports', 'reason');
    await this.decryptScalarColumn('messages', 'content');
    await this.decryptScalarColumn('conversations', 'title');
    await this.execute(
      `alter table "messages" alter column "content" set default ''`,
    );
    await this.execute(
      `alter table "stream_events" drop column if exists "content"`,
    );
  }

  private assertEncryptionKey(): void {
    this.encrypted.convertToDatabaseValue('');
  }

  private async encryptScalarColumn(
    table: 'conversations' | 'messages' | 'message_reports',
    column: 'title' | 'content' | 'reason',
  ): Promise<void> {
    while (true) {
      const rows = await this.execute(
        `select "id", "${column}" as "value" from "${table}"
         where "${column}" is not null
           and "${column}" not like 'v1:%'
         order by "id"
         limit ${this.batchSize}`,
      );
      if (rows.length === 0) return;

      for (const row of rows as Array<{ id: string; value: string }>) {
        const plaintext = this.encrypted.isEncryptedDatabaseValue(row.value)
          ? this.encrypted.convertToJSValue(row.value)
          : row.value;
        await this.execute(
          `update "${table}" set "${column}" = ? where "id" = ?`,
          [this.encrypted.convertToDatabaseValue(plaintext), row.id],
        );
      }
    }
  }

  private async decryptScalarColumn(
    table: 'conversations' | 'messages' | 'message_reports',
    column: 'title' | 'content' | 'reason',
  ): Promise<void> {
    while (true) {
      const rows = await this.execute(
        `select "id", "${column}" as "value" from "${table}"
         where "${column}" like 'v1:%'
         order by "id"
         limit ${this.batchSize}`,
      );
      if (rows.length === 0) return;

      for (const row of rows as Array<{ id: string; value: string }>) {
        await this.execute(
          `update "${table}" set "${column}" = ? where "id" = ?`,
          [this.encrypted.convertToJSValue(row.value), row.id],
        );
      }
    }
  }

  private async encryptStreamContent(): Promise<void> {
    while (true) {
      const rows = await this.execute(
        `select "id", "content", "payload"->>'content' as "legacyContent"
         from "stream_events"
         where "kind" = 'text_delta'
           and (
             "payload" ? 'content'
             or ("content" is not null and "content" not like 'v1:%')
           )
         order by "id"
         limit ${this.batchSize}`,
      );
      if (rows.length === 0) return;

      for (const row of rows as Array<{
        id: string;
        content: string | null;
        legacyContent: string | null;
      }>) {
        const stored = row.content;
        if (
          stored?.startsWith('v1:') &&
          !this.encrypted.isEncryptedDatabaseValue(stored)
        ) {
          throw new Error(
            `Conversation encryption migration: text_delta ${row.id} has invalid authenticated ciphertext`,
          );
        }
        const plaintext =
          stored && this.encrypted.isEncryptedDatabaseValue(stored)
            ? this.encrypted.convertToJSValue(stored)
            : (stored ?? row.legacyContent);
        if (plaintext == null) {
          throw new Error(
            `Conversation encryption migration: text_delta ${row.id} has no content`,
          );
        }
        await this.execute(
          `update "stream_events"
           set "content" = ?, "payload" = "payload" - 'content'
           where "id" = ?`,
          [this.encrypted.convertToDatabaseValue(plaintext), row.id],
        );
      }
    }
  }

  private async decryptStreamContent(): Promise<void> {
    while (true) {
      const rows = await this.execute(
        `select "id", "content" from "stream_events"
         where "kind" = 'text_delta' and "content" like 'v1:%'
         order by "id"
         limit ${this.batchSize}`,
      );
      if (rows.length === 0) return;

      for (const row of rows as Array<{ id: string; content: string }>) {
        await this.execute(
          `update "stream_events"
           set "payload" = jsonb_set("payload", '{content}', to_jsonb(?::text), true),
               "content" = null
           where "id" = ?`,
          [this.encrypted.convertToJSValue(row.content), row.id],
        );
      }
    }
  }

  private async assertForwardComplete(): Promise<void> {
    const [row] = await this.execute(
      `select
         (select count(*)::int from "conversations" where "title" not like 'v1:%')
           + (select count(*)::int from "messages" where "content" not like 'v1:%')
           + (select count(*)::int from "message_reports" where "reason" not like 'v1:%')
           + (select count(*)::int from "stream_events"
              where "kind" = 'text_delta'
                and ("content" is null or "content" not like 'v1:%' or "payload" ? 'content'))
           as "remaining"`,
    );
    if (Number((row as { remaining: number }).remaining) !== 0) {
      throw new Error('Conversation encryption migration: backfill incomplete');
    }
    await this.validateScalarColumn('conversations', 'title');
    await this.validateScalarColumn('messages', 'content');
    await this.validateScalarColumn('message_reports', 'reason');
    await this.validateStreamContent();
  }

  private async validateScalarColumn(
    table: 'conversations' | 'messages' | 'message_reports',
    column: 'title' | 'content' | 'reason',
  ): Promise<void> {
    let after = '00000000-0000-0000-0000-000000000000';
    while (true) {
      const rows = await this.execute(
        `select "id", "${column}" as "value" from "${table}"
         where "id" > ? and "${column}" is not null
         order by "id"
         limit ${this.batchSize}`,
        [after],
      );
      if (rows.length === 0) return;
      for (const row of rows as Array<{ id: string; value: string }>) {
        if (!this.encrypted.isEncryptedDatabaseValue(row.value)) {
          throw new Error(
            `Conversation encryption migration: ${table}.${column} ${row.id} is not authenticated ciphertext`,
          );
        }
        after = row.id;
      }
    }
  }

  private async validateStreamContent(): Promise<void> {
    let after = '00000000-0000-0000-0000-000000000000';
    while (true) {
      const rows = await this.execute(
        `select "id", "content" from "stream_events"
         where "id" > ? and "kind" = 'text_delta'
         order by "id"
         limit ${this.batchSize}`,
        [after],
      );
      if (rows.length === 0) return;
      for (const row of rows as Array<{
        id: string;
        content: string | null;
      }>) {
        if (
          row.content == null ||
          !this.encrypted.isEncryptedDatabaseValue(row.content)
        ) {
          throw new Error(
            `Conversation encryption migration: stream_events.content ${row.id} is not authenticated ciphertext`,
          );
        }
        after = row.id;
      }
    }
  }
}
