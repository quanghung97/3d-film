import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

/// Scripted stand-in for the transit feed, so Home's loading, empty, and
/// populated states are all reachable without a backend.
///
/// Test-only support double (`test/support/`), not part of the app's DI
/// graph: [TransitRepositoryImpl] is the sole production binding.
class FakeTransitRepository implements ITransitRepository {
  FakeTransitRepository({
    List<TransitEvent>? events,
    List<TransitAspect>? aspects,
  }) : events = events ?? defaultEvents,
       aspects = aspects ?? defaultAspects;

  /// What the next [loadLatest] returns. Set to `[]` for the empty feed.
  List<TransitEvent> events;

  /// The aspect half of the same read.
  List<TransitAspect> aspects;

  /// Thrown instead of returning [events] when set, for the failure path.
  AppFailure? failure;

  /// Completes before the load resolves when set, so a test can assert what
  /// Home renders while the request is still in flight.
  Future<void>? pendingLoad;

  int loadCallCount = 0;
  AstrologyMode? lastRequestedMode;

  static final defaultEvents = <TransitEvent>[
    TransitEvent(
      id: 'evt-moon',
      planet: AstrologyPlanet.moon,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.taurus,
      nakshatra: 'Rohini',
      occursAt: DateTime(2026, 9, 21, 9),
    ),
    TransitEvent(
      id: 'evt-sun',
      planet: AstrologyPlanet.sun,
      type: TransitEventType.signChange,
      sign: ZodiacSign.virgo,
      nakshatra: 'Hasta',
      occursAt: DateTime(2026, 9, 21, 6),
    ),
  ];

  /// Two aspects covering what the cards must get right: a 7th-house Drishti
  /// (OPPOSITION in western wording), and a 3rd-house one whose English
  /// ordinal is "3rd" — naive interpolation would render "3th".
  static final defaultAspects = <TransitAspect>[
    TransitAspect(
      pairKey: 'Moon:Mercury:7th House',
      aspectingPlanet: AstrologyPlanet.moon,
      aspectedPlanet: AstrologyPlanet.mercury,
      aspectingSign: ZodiacSign.aries,
      aspectedSign: ZodiacSign.libra,
      aspectHouse: 7,
      westernEquivalentAspectType: WesternEquivalentAspectType.opposition,
      aspectingRetrograde: false,
      aspectedRetrograde: false,
      entryAt: DateTime(2026, 9, 21, 7, 56),
      exactAt: DateTime(2026, 9, 21, 9, 50),
      exitAt: DateTime(2026, 9, 21, 11, 45),
    ),
    TransitAspect(
      pairKey: 'Mars:Venus:3rd House',
      aspectingPlanet: AstrologyPlanet.mars,
      aspectedPlanet: AstrologyPlanet.venus,
      aspectingSign: ZodiacSign.aries,
      aspectedSign: ZodiacSign.gemini,
      aspectHouse: 3,
      westernEquivalentAspectType: WesternEquivalentAspectType.sextile,
      aspectingRetrograde: false,
      aspectedRetrograde: true,
      entryAt: DateTime(2026, 9, 21, 12),
      exactAt: DateTime(2026, 9, 21, 13, 42),
      exitAt: DateTime(2026, 9, 21, 15),
    ),
  ];

  @override
  Future<TransitFeed> loadLatest(AstrologyMode mode) async {
    loadCallCount++;
    lastRequestedMode = mode;
    if (pendingLoad != null) await pendingLoad;
    final failure = this.failure;
    if (failure != null) throw failure;
    return TransitFeed(events: events, aspects: aspects);
  }
}
