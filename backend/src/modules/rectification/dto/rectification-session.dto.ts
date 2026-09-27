import { CONFIDENCE_SCORE_BY_TIER } from '../constants';
import type { ProposedTime, TimeWindow } from '../interfaces';
import type { RectificationSession } from '../entities/rectification-session.entity';
import type { RectificationEvent } from '../entities/rectification-event.entity';
import { RectificationEventAuthor } from '../enums';

/** One Q&A history row (RectificationEvent) — outbound shape only. */
export class RectificationEventDto {
  id!: string;
  eventText!: string;
  eventDate!: string; // YYYY-MM-DD
  author!: RectificationEventAuthor;
  createdAt!: Date;
}

/**
 * RectificationSession history item. No pagination — a user has few
 * rectification sessions (per the "rectification không cần phân trang"
 * directive), so the full list is returned newest-first.
 */
export class RectificationSessionDto {
  id!: string;
  /** Persisted RectificationStatus value; clients reject unknown states. */
  status!: string;
  isFirst!: boolean;
  reRectQuotaUsed!: number;
  timeRangeLimit!: TimeWindow;
  searchWindow?: TimeWindow;
  questionCount!: number;
  proposedTimes!: ProposedTime[];
  selectedTimeId?: string;
  firstAppliedAt?: Date;
  freeSwapUntil?: string; // YYYY-MM-DD
  events!: RectificationEventDto[];
  createdAt!: Date;
  updatedAt!: Date;

  static fromEntity(
    session: RectificationSession,
    events: RectificationEvent[],
  ): RectificationSessionDto {
    const dto = new RectificationSessionDto();
    dto.id = session.id;
    dto.status = session.status;
    dto.isFirst = session.isFirst;
    dto.reRectQuotaUsed = session.reRectQuotaUsed;
    dto.timeRangeLimit = session.timeRangeLimit;
    dto.searchWindow = session.searchWindow;
    dto.questionCount = session.questionCount;
    // Back-fill: `proposedTimes` is jsonb, so a row persisted before A1 lacks
    // `confidenceScore` — derive it on read rather than migrating stored data.
    dto.proposedTimes = session.proposedTimes.map((p) => ({
      ...p,
      confidenceScore:
        p.confidenceScore ?? CONFIDENCE_SCORE_BY_TIER[p.confidenceTier],
    }));
    dto.selectedTimeId = session.selectedTimeId;
    dto.firstAppliedAt = session.firstAppliedAt;
    dto.freeSwapUntil = session.freeSwapUntil;
    dto.createdAt = session.createdAt;
    dto.updatedAt = session.updatedAt;
    dto.events = events.map((e) => {
      const ev = new RectificationEventDto();
      ev.id = e.id;
      ev.eventText = e.eventText;
      ev.eventDate = e.eventDate;
      ev.author = e.author;
      ev.createdAt = e.createdAt;
      return ev;
    });
    return dto;
  }
}
