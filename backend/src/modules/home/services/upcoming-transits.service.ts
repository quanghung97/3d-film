import { HttpStatus, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type {
  UpcomingTransitCard,
  UpcomingTransitsRequest,
  UpcomingTransitsResponse,
  UpcomingTransitTransitFact,
} from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import { Language } from '@common/enums';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { ConversationMode } from '@/modules/conversation/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';

import {
  UPCOMING_TRANSITS_HORIZON_DAYS,
  UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS,
  UPCOMING_TRANSITS_MAX_CARDS,
} from '../constants';
import {
  FilmUpcomingCardDto,
  UpcomingTransitCardDto,
  UpcomingTransitsResponseDto,
} from '../dto';
import { UpcomingTransitCacheService } from './upcoming-transit-cache.service';

/**
 * The Home transit orbit's data: the user's own upcoming transits from the
 * partner's LLM-free, cursor-paginated `upcomingTransits` gRPC call. Home
 * responses are persisted until the next event boundary or 24 hours.
 *
 * The window and vocabulary are fixed server-side: 30 days in the user's
 * timezone, in their `conversationMode`. Core supplies the deck in one call;
 * Home maps at most `UPCOMING_TRANSITS_MAX_CARDS` cards without following
 * continuation cursors. A user with no partner chart yet gets an empty result
 * rather than an error.
 */
@Injectable()
export class UpcomingTransitsService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly cache: UpcomingTransitCacheService,
    @InjectPinoLogger(UpcomingTransitsService.name)
    private readonly logger: PinoLogger,
  ) {}

  async getUpcoming(
    userId: string,
    language?: Language,
  ): Promise<UpcomingTransitsResponseDto> {
    const birth = await this.findBirthData(userId);
    if (!birth?.customerId || !birth.chartId) {
      return { cards: [], asOf: new Date().toISOString(), empty: true };
    }

    const user = await this.em.findOne(User, { id: userId });
    const request: UpcomingTransitsRequest = {
      customerId: birth.customerId,
      chartId: birth.chartId,
      horizonDays: UPCOMING_TRANSITS_HORIZON_DAYS,
      mode: user?.conversationMode ?? ConversationMode.WESTERN,
      currentTimezone: user?.timezone ?? 'UTC',
      language:
        language ??
        Object.values(Language).find((code) => code === user?.language) ??
        Language.EN,
    };

    return this.cache.getOrFetch(
      userId,
      user?.notificationPlanVersion ?? 0,
      request,
      async () => {
        const page = await this.readFirstPage(request);
        const kept = this.toCardDtos(page.cards).slice(
          0,
          UPCOMING_TRANSITS_MAX_CARDS,
        );
        return { cards: kept, asOf: page.asOfUtc, empty: kept.length === 0 };
      },
    );
  }

  async getFilmCards(
    userId: string,
    asOfUtc: string,
    language?: Language,
  ): Promise<FilmUpcomingCardDto[]> {
    const birth = await this.findBirthData(userId);
    if (!birth?.customerId || !birth.chartId) return [];
    const user = await this.em.findOne(User, { id: userId });
    const page = await this.readFirstPage({
      customerId: birth.customerId,
      chartId: birth.chartId,
      mode: user?.conversationMode ?? ConversationMode.WESTERN,
      currentTimezone: user?.timezone ?? 'UTC',
      language: (language ?? user?.language) === Language.VI ? Language.VI : Language.EN,
      horizonDays: UPCOMING_TRANSITS_HORIZON_DAYS,
      lookbackDays: 14,
      asOfUtc,
    });
    if (page.asOfUtc !== asOfUtc) {
      this.logger.warn({ requestedAt: asOfUtc, receivedAt: page.asOfUtc }, 'Film Upcoming anchor mismatch');
      throw new AppException('AI-001', HttpStatus.SERVICE_UNAVAILABLE);
    }
    return page.cards
      .flatMap((card) => {
        const { id, masterTitle, eventType, house, topics, scene } = card;
        if (!masterTitle || !topics?.length) return [];
        return [
          {
            id,
            masterTitle,
            ...this.toCardTimingDto(card),
            eventType,
            house,
            topics,
            ...(scene && { scene }),
          },
        ];
      })
      .slice(0, UPCOMING_TRANSITS_MAX_CARDS);
  }

  private findBirthData(userId: string) {
    return this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['customerId', 'chartId'] },
    );
  }

  /** Full source pagination for scheduling; a partial read must not cancel valid intents. */
  async getForPlanning(
    user: User,
    birth: BirthData,
    signal?: AbortSignal,
  ): Promise<UpcomingTransitCardDto[]> {
    if (!birth.customerId || !birth.chartId) return [];
    const request: UpcomingTransitsRequest = {
      customerId: birth.customerId,
      chartId: birth.chartId,
      horizonDays: UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS,
      mode: user.conversationMode ?? ConversationMode.WESTERN,
      currentTimezone: user.timezone ?? 'UTC',
      language: user.language ?? Language.EN,
    };
    const cards: UpcomingTransitCardDto[] = [];
    const cursors = new Set<string>();
    let cursor: string | undefined;
    do {
      signal?.throwIfAborted();
      const page = await this.vedic.upcomingTransits(
        { ...request, ...(cursor ? { cursor } : {}) },
        { signal },
      );
      signal?.throwIfAborted();
      cards.push(...this.toCardDtos(page.cards));
      cursor = page.nextCursor || undefined;
      if (cursor && cursors.has(cursor))
        throw new AppException('AI-001', HttpStatus.SERVICE_UNAVAILABLE);
      if (cursor) cursors.add(cursor);
    } while (cursor);
    return cards;
  }

  /**
   * The first partner page. A gRPC failure or unary timeout here becomes the
   * catalog's `AI-001` (503) — left alone, the
   * global filter would scrub it to a 500.
   */
  private async readFirstPage(
    request: UpcomingTransitsRequest,
  ): Promise<UpcomingTransitsResponse> {
    try {
      return await this.vedic.upcomingTransits(request);
    } catch (error) {
      this.logger.error(
        { err: error },
        'upcoming transits partner read failed',
      );
      throw new AppException('AI-001', HttpStatus.SERVICE_UNAVAILABLE);
    }
  }

  /** Keeps the partner order; drops a card with no transit fact to draw. */
  private toCardDtos(cards: UpcomingTransitCard[]): UpcomingTransitCardDto[] {
    return cards.flatMap((card) => {
      const fact = card.why.transit[0];
      return fact ? [this.toCardDto(card, fact)] : [];
    });
  }

  private toCardDto(
    card: UpcomingTransitCard,
    fact: UpcomingTransitTransitFact,
  ): UpcomingTransitCardDto {
    return {
      id: card.id,
      kind: card.kind,
      eventType: card.eventType,
      planet: fact.planet,
      sign: fact.sign,
      house: fact.house,
      title: card.title,
      narrative: card.narrative,
      ...(card.masterTitle !== undefined
        ? { masterTitle: card.masterTitle }
        : {}),
      ...(card.topics !== undefined ? { topics: card.topics } : {}),
      astroNote: card.astroNote,
      chatQuestions: card.chatQuestions,
      highlighted: card.highlighted,
      resonance: card.resonance,
      why: card.why,
      ...(card.narrativeWindow
        ? { narrativeWindow: card.narrativeWindow }
        : {}),
      ...this.toCardTimingDto(card),
    };
  }

  private toCardTimingDto(
    card: UpcomingTransitCard,
  ): Pick<UpcomingTransitCardDto, 'sortAtUtc' | 'timing' | 'milestones'> {
    const { sortAtUtc, timing, milestones } = card;
    return {
      sortAtUtc,
      timing,
      milestones: {
        entryAtUtc: milestones.entryAtUtc || null,
        exactAtUtc: milestones.exactAtUtc || null,
        exitAtUtc: milestones.exitAtUtc || null,
        earlierMilestoneMissing: milestones.earlierMilestoneMissing,
      },
    };
  }
}
