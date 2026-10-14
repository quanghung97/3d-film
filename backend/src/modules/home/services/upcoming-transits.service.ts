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
  UPCOMING_TRANSITS_MAX_PAGES,
} from '../constants';
import { UpcomingTransitCardDto, UpcomingTransitsResponseDto } from '../dto';

/**
 * The Home transit orbit's data: the user's own upcoming transits from the
 * partner's LLM-free, cursor-paginated `upcomingTransits` gRPC call, read on
 * every view (no table, no cache).
 *
 * The window and vocabulary are fixed server-side: 90 days in the user's
 * timezone, in their `conversationMode`. Pages are read until the result holds
 * `UPCOMING_TRANSITS_MAX_CARDS` cards, the timeline ends, or
 * `UPCOMING_TRANSITS_MAX_PAGES` pages have been read. A user with no partner
 * chart yet gets an empty result rather than an error. Only a first-page
 * failure fails the request; a failed continuation keeps the cards read so far.
 */
@Injectable()
export class UpcomingTransitsService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    @InjectPinoLogger(UpcomingTransitsService.name)
    private readonly logger: PinoLogger,
  ) {}

  async getUpcoming(
    userId: string,
    language?: Language,
  ): Promise<UpcomingTransitsResponseDto> {
    const birth = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['customerId', 'chartId'] },
    );
    if (!birth?.customerId || !birth.chartId) {
      return { cards: [], asOf: new Date().toISOString(), empty: true };
    }

    const user = await this.em.findOne(User, { id: userId });
    // The partner cursor is bound to every field here, so each continuation
    // page spreads this exact object and only adds `cursor`.
    const request: UpcomingTransitsRequest = {
      customerId: birth.customerId,
      chartId: birth.chartId,
      horizonDays: UPCOMING_TRANSITS_HORIZON_DAYS,
      mode: user?.conversationMode ?? ConversationMode.WESTERN,
      currentTimezone: user?.timezone ?? 'UTC',
      language:
        language ??
        (user?.language === Language.VI ? Language.VI : Language.EN),
    };

    let page = await this.readFirstPage(request);
    const asOf = page.asOfUtc;
    const cards = this.toCardDtos(page.cards);
    for (
      let pagesRead = 1;
      pagesRead < UPCOMING_TRANSITS_MAX_PAGES &&
      cards.length < UPCOMING_TRANSITS_MAX_CARDS &&
      page.nextCursor;
      pagesRead++
    ) {
      try {
        page = await this.vedic.upcomingTransits({
          ...request,
          cursor: page.nextCursor,
        });
      } catch (error) {
        this.logger.warn(
          { err: error },
          'upcoming transits continuation page unavailable; keeping available cards',
        );
        break;
      }
      cards.push(...this.toCardDtos(page.cards));
    }

    const kept = cards.slice(0, UPCOMING_TRANSITS_MAX_CARDS);
    return { cards: kept, asOf, empty: kept.length === 0 };
  }

  /** Full source pagination for scheduling; a partial read must not cancel valid intents. */
  async getForPlanning(
    user: User,
    birth: BirthData,
  ): Promise<UpcomingTransitCardDto[]> {
    if (!birth.customerId || !birth.chartId) return [];
    const request: UpcomingTransitsRequest = {
      customerId: birth.customerId,
      chartId: birth.chartId,
      horizonDays: UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS,
      mode: user.conversationMode ?? ConversationMode.WESTERN,
      currentTimezone: user.timezone ?? 'UTC',
      language: user.language === Language.VI ? Language.VI : Language.EN,
    };
    const cards: UpcomingTransitCardDto[] = [];
    const cursors = new Set<string>();
    let cursor: string | undefined;
    do {
      const page = await this.vedic.upcomingTransits({
        ...request,
        ...(cursor ? { cursor } : {}),
      });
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
   * catalog's `AI-001` (503), as the transit-news reads do — left alone, the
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
      timing: card.timing,
      eventType: card.eventType,
      planet: fact.planet,
      sign: fact.sign,
      house: fact.house,
      title: card.title,
      narrative: card.narrative,
      astroNote: card.astroNote,
      chatQuestions: card.chatQuestions,
      highlighted: card.highlighted,
      resonance: card.resonance,
      why: card.why,
      sortAtUtc: card.sortAtUtc,
      ...(card.narrativeWindow
        ? { narrativeWindow: card.narrativeWindow }
        : {}),
      milestones: {
        entryAtUtc: card.milestones.entryAtUtc || null,
        exactAtUtc: card.milestones.exactAtUtc || null,
        exitAtUtc: card.milestones.exitAtUtc || null,
        earlierMilestoneMissing: card.milestones.earlierMilestoneMissing,
      },
    };
  }
}
