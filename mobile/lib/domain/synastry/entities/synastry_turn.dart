import 'package:json_annotation/json_annotation.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:astara/shared/enums/astrology_tag.dart';

/// Relationship context selected independently of the astrology engine.
enum SynastryRelationshipIntent {
  @JsonValue('love')
  love,
  @JsonValue('friendship')
  friendship,
  @JsonValue('partnership')
  partnership,
}

/// Engine-owned window selection; never infer the actual date boundaries.
enum SynastryWindowPreset {
  @JsonValue('1y')
  oneYear,
  @JsonValue('3y')
  threeYears,
  @JsonValue('7y')
  sevenYears,
}

/// Persistence lifecycle of one asynchronous reading.
enum SynastryTurnStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('answered_sealed')
  answeredSealed,
  @JsonValue('answered_opened')
  answeredOpened,
  @JsonValue('answered_locked')
  answeredLocked,
  @JsonValue('failed')
  failed,
}

extension SynastryTurnStatusX on SynastryTurnStatus {
  String get wireValue => switch (this) {
    SynastryTurnStatus.pending => 'pending',
    SynastryTurnStatus.answeredSealed => 'answered_sealed',
    SynastryTurnStatus.answeredOpened => 'answered_opened',
    SynastryTurnStatus.answeredLocked => 'answered_locked',
    SynastryTurnStatus.failed => 'failed',
  };

  static SynastryTurnStatus? fromWireValue(String? value) => switch (value) {
    'pending' => SynastryTurnStatus.pending,
    'answered_sealed' => SynastryTurnStatus.answeredSealed,
    'answered_opened' => SynastryTurnStatus.answeredOpened,
    'answered_locked' => SynastryTurnStatus.answeredLocked,
    'failed' => SynastryTurnStatus.failed,
    _ => null,
  };

  bool get isAnswered =>
      this == SynastryTurnStatus.answeredSealed ||
      this == SynastryTurnStatus.answeredOpened ||
      this == SynastryTurnStatus.answeredLocked;
}

/// What the current user is allowed to render for one reading.
enum SynastryContentAccess {
  @JsonValue('preview')
  preview,
  @JsonValue('sealed')
  sealed,
  @JsonValue('full')
  full,
  @JsonValue('locked')
  locked,
}

enum SynastryDashaEventKind {
  @JsonValue('aspect')
  aspect,
  @JsonValue('station')
  station,
  @JsonValue('ingress')
  ingress,
  @JsonValue('nakshatra_change')
  nakshatraChange,
  @JsonValue('pada_change')
  padaChange,
}

enum SynastryDashaGranularity {
  @JsonValue('year')
  year,
  @JsonValue('month')
  month,
}

/// Synastry's name for the shared [AstrologyTag].
typedef SynastryDashaTag = AstrologyTag;

enum SynastryPartnerLabel {
  @JsonValue('A')
  a,
  @JsonValue('B')
  b,
}

enum SynastryLordRelationship {
  @JsonValue('same')
  same,
  @JsonValue('friend')
  friend,
  @JsonValue('enemy')
  enemy,
  @JsonValue('neutral')
  neutral,
}

/// Backend-projected Synastry turn. Protected fields are absent until authorized.
final class SynastryTurn {
  const SynastryTurn({
    required this.id,
    required this.profileId,
    required this.relationshipIntent,
    required this.astrologyMode,
    required this.dashaWindowPreset,
    required this.status,
    required this.createdAt,
    this.contentAccess,
    this.progressPercent = 0,
    this.resultText,
    this.result,
    this.dashaTimeline,
    this.answeredAt,
    this.envelopeOpenedAt,
  });

  final String id;
  final String profileId;
  final SynastryRelationshipIntent relationshipIntent;
  final AstrologyMode astrologyMode;
  final SynastryWindowPreset dashaWindowPreset;
  final SynastryTurnStatus status;
  final DateTime createdAt;
  final SynastryContentAccess? contentAccess;

  /// Completed backend generation milestones, from 0 to 100 percent.
  final int progressPercent;
  final String? resultText;
  final SynastryCompatibilityResult? result;
  final SynastryDashaTimeline? dashaTimeline;
  final DateTime? answeredAt;
  final DateTime? envelopeOpenedAt;
}

/// Compatibility score and chart overlay facts returned for every opened
/// unlocked reading.
final class SynastryCompatibilityResult {
  const SynastryCompatibilityResult({
    required this.mode,
    required this.partnerA,
    required this.partnerB,
    required this.ashtaKoota,
    required this.synastry,
  });

  final AstrologyMode mode;
  final SynastryPartnerInfo partnerA;
  final SynastryPartnerInfo partnerB;
  final SynastryAshtaKoota ashtaKoota;
  final SynastryFacts synastry;
}

final class SynastryPartnerInfo {
  const SynastryPartnerInfo({required this.birthInfo, required this.ascSign});

  final SynastryBirthInfo birthInfo;
  final String ascSign;
}

final class SynastryBirthInfo {
  const SynastryBirthInfo({
    required this.date,
    required this.time,
    required this.place,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  final String date;
  final String time;
  final String place;
  final double latitude;
  final double longitude;
  final String timezone;
}

final class SynastryAshtaKoota {
  const SynastryAshtaKoota({
    required this.scores,
    required this.total,
    required this.maxTotal,
  });

  final List<SynastryKootaScore> scores;
  final num total;
  final num maxTotal;
}

final class SynastryKootaScore {
  const SynastryKootaScore({
    required this.vedicFactor,
    required this.score,
    required this.maxScore,
    required this.detail,
  });

  final KootaFactorEnum vedicFactor;
  final num score;
  final num maxScore;
  final String detail;
}

final class SynastryFacts {
  const SynastryFacts({
    required this.lagnaComparison,
    required this.houseOverlay,
    required this.crossAspects,
    required this.tightConjunctions,
  });

  final SynastryLagnaComparison? lagnaComparison;
  final List<SynastryHouseOverlay> houseOverlay;
  final List<SynastryCrossAspect> crossAspects;
  final List<SynastryTightConjunction> tightConjunctions;
}

final class SynastryLagnaComparison {
  const SynastryLagnaComparison({
    required this.signA,
    required this.signB,
    required this.sameSign,
    required this.lordRelationship,
  });

  final ZodiacSign signA;
  final ZodiacSign signB;
  final bool sameSign;
  final SynastryLordRelationship lordRelationship;
}

final class SynastryHouseOverlay {
  const SynastryHouseOverlay({
    required this.planet,
    required this.ownerLabel,
    required this.houseInPartnerChart,
  });

  final AstrologyPlanet planet;
  final SynastryPartnerLabel ownerLabel;
  final int houseInPartnerChart;
}

final class SynastryCrossAspect {
  const SynastryCrossAspect({
    required this.fromPlanet,
    required this.fromOwner,
    required this.toHouseInOtherChart,
    required this.toOwner,
    required this.houseCount,
    required this.strength,
  });

  final AstrologyPlanet fromPlanet;
  final SynastryPartnerLabel fromOwner;
  final int toHouseInOtherChart;
  final SynastryPartnerLabel toOwner;
  final int houseCount;
  final String strength;
}

final class SynastryTightConjunction {
  const SynastryTightConjunction({
    required this.planetA,
    required this.planetB,
    required this.sign,
    required this.orbDegrees,
  });

  final AstrologyPlanet planetA;
  final AstrologyPlanet planetB;
  final ZodiacSign sign;
  final double orbDegrees;
}

/// Date boundaries are returned by core-vedic; the preset is not a date span.
final class SynastryDashaTimeline {
  const SynastryDashaTimeline({
    required this.windowPreset,
    required this.granularity,
    required this.anchorDate,
    required this.from,
    required this.to,
    required this.points,
    this.mergedCount,
  });

  final SynastryWindowPreset windowPreset;
  final SynastryDashaGranularity granularity;
  final String anchorDate;
  final String from;
  final String to;
  final List<SynastryDashaPoint> points;
  final int? mergedCount;
}

final class SynastryDashaPoint {
  const SynastryDashaPoint({
    required this.startDate,
    required this.endDate,
    required this.representativeDate,
    required this.mahaLordA,
    required this.antarLordA,
    required this.pratyantarLordA,
    required this.mahaLordB,
    required this.antarLordB,
    required this.pratyantarLordB,
    required this.tag,
    required this.score,
    required this.signals,
    this.meaning,
    this.events,
  });

  final String startDate;
  final String endDate;
  final String representativeDate;
  final AstrologyPlanet mahaLordA;
  final AstrologyPlanet antarLordA;
  final AstrologyPlanet pratyantarLordA;
  final AstrologyPlanet mahaLordB;
  final AstrologyPlanet antarLordB;
  final AstrologyPlanet pratyantarLordB;
  final SynastryDashaTag tag;
  final num score;
  final SynastryDashaSignals signals;

  /// Localized explanation of this interval; unavailable in legacy timelines.
  final String? meaning;

  final List<SynastryDashaEvent>? events;

  @override
  String toString() =>
      'SynastryDashaPoint(startDate: $startDate, endDate: $endDate, representativeDate: $representativeDate, mahaLordA: $mahaLordA, antarLordA: $antarLordA, pratyantarLordA: $pratyantarLordA, mahaLordB: $mahaLordB, antarLordB: $antarLordB, pratyantarLordB: $pratyantarLordB, tag: $tag, score: $score, signals: $signals, events: $events)';
}

final class SynastryDashaSignals {
  const SynastryDashaSignals({
    required this.relationship,
    required this.strength,
    required this.varga,
    this.eventDensity,
  });

  final String relationship;
  final String strength;
  final String varga;
  final int? eventDensity;

  @override
  String toString() =>
      'SynastryDashaSignals(relationship: $relationship, strength: $strength, varga: $varga, eventDensity: $eventDensity)';
}

final class SynastryDashaEvent {
  const SynastryDashaEvent({
    required this.kind,
    required this.planet,
    required this.occursAtUtc,
    required this.detail,
  });

  final SynastryDashaEventKind kind;
  final String planet;
  final String occursAtUtc;
  final String detail;

  @override
  String toString() =>
      'SynastryDashaEvent(kind: $kind, planet: $planet, occursAtUtc: $occursAtUtc, detail: $detail)';
}
