import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/l10n/app_localizations_vi.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/material.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' as intl;

void main() {
  final referenceDate = DateTime.utc(2026, 6);
  final l10n = AppLocalizationsVi();

  setUpAll(() async {
    await initializeDateFormatting('vi');
  });

  test(
    'creates a stable Vietnamese film timeline from supported chart facts',
    () {
      final chart = Astara3dChart.fromResult(
        WesternPartnerChartResult(
          birthInfo: const PartnerChartBirthInfo(
            date: '1995-04-04',
            time: '03:05:00',
          ),
          ascendant: const WesternPartnerChartAscendant(sign: ZodiacSign.libra),
          houses: [
            const WesternPartnerChartHouse(
              house: 1,
              sign: ZodiacSign.libra,
              planets: [
                WesternPartnerChartPlanet(
                  planet: AstrologyPlanet.sun,
                  sign: ZodiacSign.gemini,
                  degree: '10° 20′',
                ),
              ],
              aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.uranus)],
            ),
          ],
          lifePeriods: [
            ChartLifePeriod(
              planet: AstrologyPlanet.venus,
              start: DateTime.utc(2020),
              end: DateTime.utc(2030),
              children: [
                ChartLifePeriod(
                  planet: AstrologyPlanet.mercury,
                  start: DateTime.utc(2026),
                  end: DateTime.utc(2027),
                ),
              ],
            ),
            ChartLifePeriod(
              planet: AstrologyPlanet.saturn,
              start: DateTime.utc(2010),
              end: DateTime.utc(2020),
            ),
            ChartLifePeriod(
              planet: AstrologyPlanet.mars,
              start: DateTime.utc(2030),
              end: DateTime.utc(2036),
            ),
          ],
        ),
        birthTimeVerified: true,
      );

      final timeline = Astara3dTimeline.create(
        chart: chart,
        l10n: l10n,
        referenceDate: referenceDate,
      );
      final repeated = Astara3dTimeline.create(
        chart: chart,
        l10n: l10n,
        referenceDate: referenceDate,
      );
      final openingCues = timeline.cues.take(5).toList();

      expect(timeline.cues, isNotEmpty);
      expect(openingCues.map((cue) => cue.id), [
        'opening-galaxy',
        'opening-solar-system',
        'opening-birth-clock',
        'opening-earth',
        'opening-zodiac',
      ]);
      expect(
        openingCues.every((cue) => cue.durationMilliseconds >= 2500),
        isTrue,
      );
      expect(
        openingCues.every(
          (cue) =>
              cue.cameraShot!.durationMilliseconds == 1800 &&
              cue.durationMilliseconds > cue.cameraShot!.durationMilliseconds,
        ),
        isTrue,
      );
      expect(
        timeline.openingDurationMilliseconds,
        openingCues.fold<int>(
          0,
          (duration, cue) => duration + cue.durationMilliseconds,
        ),
      );
      final birthClockCue = timeline.cues[2];
      expect(birthClockCue.birthMoment?.date, '1995-04-04');
      expect(birthClockCue.birthMoment?.time, '03:05:00');
      final birthDateTime = birthClockCue.birthMoment!.sourceWallClockDateTime;
      expect(
        birthClockCue.caption,
        l10n.threeDFilmBirthMomentConfirmed(
          birthDateTime.toLongDate(Locale(l10n.localeName)),
          intl.DateFormat.jms(l10n.localeName).format(birthDateTime),
        ),
      );
      expect(
        timeline.cues.map(
          (cue) => (
            cue.id,
            cue.kind,
            cue.targetId,
            cue.startMilliseconds,
            cue.durationMilliseconds,
            cue.caption,
          ),
        ),
        repeated.cues.map(
          (cue) => (
            cue.id,
            cue.kind,
            cue.targetId,
            cue.startMilliseconds,
            cue.durationMilliseconds,
            cue.caption,
          ),
        ),
      );
      final captions = timeline.cues.map((cue) => cue.caption);
      expect(
        captions,
        contains('${l10n.astrologyPlanetSun} · ${l10n.zodiacSignGemini}'),
      );
      expect(
        captions,
        contains(
          l10n.rectificationQaResultAscendantLabel(l10n.zodiacSignLibra),
        ),
      );
      expect(
        captions,
        contains('${l10n.homeTransitHouseLabel(1)} · ${l10n.zodiacSignLibra}'),
      );
      final bodyCue = timeline.cues.singleWhere(
        (cue) => cue.kind == Astara3dCueKind.body,
      );
      final aspectCue = timeline.cues.singleWhere(
        (cue) => cue.kind == Astara3dCueKind.aspect,
      );
      expect(bodyCue.durationMilliseconds, 2000);
      expect(
        aspectCue.durationMilliseconds,
        greaterThan(bodyCue.durationMilliseconds),
      );
      final venusPeriodCue = timeline.cues.singleWhere(
        (cue) =>
            cue.kind == Astara3dCueKind.lifePeriod &&
            cue.caption.contains(l10n.astrologyPlanetVenus),
      );
      expect(venusPeriodCue.caption, contains(l10n.astrologyPlanetVenus));
      expect(
        venusPeriodCue.caption,
        contains(l10n.homeTransitOrbitTimingOngoing),
      );
      expect(
        venusPeriodCue.caption,
        contains(DateTime.utc(2020).toLongDate(Locale(l10n.localeName))),
      );
      expect(
        venusPeriodCue.caption,
        contains(
          DateTime.utc(2029, 12, 31).toLongDate(Locale(l10n.localeName)),
        ),
      );
      expect(venusPeriodCue.caption, contains(l10n.astrologyPlanetMercury));
      expect(
        venusPeriodCue.caption,
        contains(DateTime.utc(2026).toLongDate(Locale(l10n.localeName))),
      );
      expect(
        venusPeriodCue.caption,
        contains(
          DateTime.utc(2026, 12, 31).toLongDate(Locale(l10n.localeName)),
        ),
      );
      final saturnPeriodCue = timeline.cues.singleWhere(
        (cue) =>
            cue.kind == Astara3dCueKind.lifePeriod &&
            cue.caption.contains(l10n.astrologyPlanetSaturn),
      );
      expect(saturnPeriodCue.caption, contains(l10n.astrologyPlanetSaturn));
      expect(
        saturnPeriodCue.caption,
        contains(l10n.homeTransitOrbitTimingPast),
      );
      expect(
        saturnPeriodCue.caption,
        contains(DateTime.utc(2010).toLongDate(Locale(l10n.localeName))),
      );
      expect(
        saturnPeriodCue.caption,
        contains(
          DateTime.utc(2019, 12, 31).toLongDate(Locale(l10n.localeName)),
        ),
      );
      expect(
        timeline.cues.map((cue) => cue.caption),
        isNot(contains('2030-01-01')),
      );
      expect(timeline.durationMilliseconds, greaterThan(0));
      expect(
        timeline.cues.last.startMilliseconds +
            timeline.cues.last.durationMilliseconds,
        timeline.durationMilliseconds,
      );
    },
  );

  test(
    'omits ascendant, houses and life periods for an unverified birth time',
    () {
      final chart = Astara3dChart.fromResult(
        VedicPartnerChartResult(
          birthInfo: const PartnerChartBirthInfo(
            date: '1995-04-04',
            time: '06:40:00',
          ),
          ascendant: const VedicPartnerChartAscendant(sign: ZodiacSign.leo),
          houses: [
            const VedicPartnerChartHouse(
              house: 1,
              sign: ZodiacSign.leo,
              planets: [
                VedicPartnerChartPlanet(
                  planet: AstrologyPlanet.moon,
                  sign: ZodiacSign.cancer,
                ),
              ],
            ),
          ],
          lifePeriods: [
            ChartLifePeriod(
              planet: AstrologyPlanet.moon,
              start: DateTime.utc(2020),
              end: DateTime.utc(2030),
            ),
          ],
        ),
        birthTimeVerified: false,
      );

      final timeline = Astara3dTimeline.create(
        chart: chart,
        l10n: l10n,
        referenceDate: referenceDate,
      );

      expect(
        timeline.cues.map((cue) => cue.kind),
        isNot(contains(Astara3dCueKind.house)),
      );
      expect(
        timeline.cues.map((cue) => cue.kind),
        isNot(contains(Astara3dCueKind.ascendant)),
      );
      expect(
        timeline.cues.map((cue) => cue.kind),
        isNot(contains(Astara3dCueKind.lifePeriod)),
      );
      expect(
        timeline.cues.map((cue) => cue.caption),
        contains('${l10n.astrologyPlanetMoon} · ${l10n.vedicZodiacSignKarka}'),
      );
      expect(timeline.cues[2].birthMoment, isNull);
      expect(timeline.cues[2].caption, l10n.threeDFilmBirthMomentUnknown);
    },
  );

  test('life period cues focus their chart ruler or return to overview', () {
    final chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: true,
      bodies: const [
        Astara3dBody(
          planet: AstrologyPlanet.venus,
          sign: ZodiacSign.taurus,
          degree: '12',
        ),
      ],
      lifePeriods: [
        ChartLifePeriod(
          planet: AstrologyPlanet.venus,
          start: DateTime.utc(2020),
          end: DateTime.utc(2030),
        ),
        ChartLifePeriod(
          planet: AstrologyPlanet.saturn,
          start: DateTime.utc(2010),
          end: DateTime.utc(2020),
        ),
      ],
    );

    final timeline = Astara3dTimeline.create(
      chart: chart,
      l10n: l10n,
      referenceDate: referenceDate,
    );
    final periodCues = timeline.cues
        .where((cue) => cue.kind == Astara3dCueKind.lifePeriod)
        .toList();
    final venusCue = periodCues.singleWhere(
      (cue) => cue.targetId == 'planet-venus',
    );
    final saturnCue = periodCues.singleWhere((cue) => cue.targetId == null);

    expect(periodCues, hasLength(2));
    expect(venusCue.targetId, 'planet-venus');
    expect(saturnCue.targetId, isNull);
  });

  test('omits the clock for malformed or impossible source birth data', () {
    final chart = Astara3dChart.fromResult(
      const WesternPartnerChartResult(
        birthInfo: PartnerChartBirthInfo(date: '2026-02-30', time: '25:61:00'),
      ),
      birthTimeVerified: true,
    );

    final timeline = Astara3dTimeline.create(
      chart: chart,
      l10n: l10n,
      referenceDate: referenceDate,
    );

    expect(timeline.cues[2].birthMoment, isNull);
    expect(timeline.cues[2].caption, l10n.threeDFilmBirthMomentUnknown);
  });

  test('uses mode-appropriate names for the lunar nodes', () {
    Astara3dChart chartFor(AstrologyMode mode) => Astara3dChart.fromResult(
      mode == AstrologyMode.vedic
          ? const VedicPartnerChartResult(
              houses: [
                VedicPartnerChartHouse(
                  house: 1,
                  planets: [
                    VedicPartnerChartPlanet(
                      planet: AstrologyPlanet.rahu,
                      sign: ZodiacSign.aries,
                    ),
                  ],
                ),
              ],
            )
          : const WesternPartnerChartResult(
              houses: [
                WesternPartnerChartHouse(
                  house: 1,
                  planets: [
                    WesternPartnerChartPlanet(
                      planet: AstrologyPlanet.rahu,
                      sign: ZodiacSign.aries,
                    ),
                  ],
                ),
              ],
            ),
      birthTimeVerified: false,
    );

    final vedic = Astara3dTimeline.create(
      chart: chartFor(AstrologyMode.vedic),
      l10n: l10n,
      referenceDate: referenceDate,
    );
    final western = Astara3dTimeline.create(
      chart: chartFor(AstrologyMode.western),
      l10n: l10n,
      referenceDate: referenceDate,
    );

    expect(
      vedic.cues.map((cue) => cue.caption),
      contains('${l10n.astrologyPlanetRahu} · ${l10n.vedicZodiacSignMesha}'),
    );
    expect(
      western.cues.map((cue) => cue.caption),
      contains(
        '${l10n.transitDetailWesternNorthNode} · ${l10n.zodiacSignAries}',
      ),
    );
  });

  test(
    'keeps the opening and generic arc when the chart has no supported facts',
    () {
      final chart = Astara3dChart.fromResult(
        const WesternPartnerChartResult(),
        birthTimeVerified: false,
      );

      final timeline = Astara3dTimeline.create(
        chart: chart,
        l10n: l10n,
        referenceDate: referenceDate,
      );

      expect(
        timeline.cues.take(5).map((cue) => cue.kind),
        everyElement(Astara3dCueKind.opening),
      );
      expect(timeline.cues.skip(5).map((cue) => cue.kind), [
        Astara3dCueKind.overview,
        Astara3dCueKind.closing,
      ]);
    },
  );
}
