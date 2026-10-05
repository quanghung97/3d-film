import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/display/transit_why_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final vi = lookupAppLocalizations(const Locale('vi'));
  const period = TransitDashaPeriod(
    tier: TransitDashaTier.maha,
    lord: AstrologyPlanet.saturn,
    governedHouses: [10, 11],
    occupiedHouse: 12,
  );

  test('derives unique periods from matches when dashaPeriods is absent', () {
    const direct = TransitWhyMatch(
      tier: TransitDashaTier.maha,
      lord: AstrologyPlanet.saturn,
      relation: TransitMatchRelation.direct,
      planet: AstrologyPlanet.saturn,
      sign: ZodiacSign.pisces,
      house: 12,
      governedHouses: [10, 11],
      occupiedHouse: 12,
    );
    final why = TransitWhy(
      mode: AstrologyMode.western,
      matches: [
        direct,
        direct.copyWith(planet: AstrologyPlanet.sun),
        direct.copyWith(
          tier: TransitDashaTier.antar,
          lord: AstrologyPlanet.mercury,
          governedHouses: [3, 6],
        ),
      ],
    );

    expect(why.periodsForDisplay, hasLength(2));
    expect(why.periodsForDisplay.first, period);
    expect(
      why.periodsForDisplay.last.description(en, why.mode),
      'Sub-period: Mercury · governs houses 3, 6 · natal placement: house 12',
    );
  });

  test(
    'keeps all supplied periods, including a minor period without a match',
    () {
      const minor = TransitDashaPeriod(
        tier: TransitDashaTier.praty,
        lord: AstrologyPlanet.rahu,
        occupiedHouse: 5,
      );
      const why = TransitWhy(
        mode: AstrologyMode.western,
        dashaPeriods: [period, minor],
      );
      expect(why.periodsForDisplay, [period, minor]);
    },
  );

  test('renders the Western period and its natal houses', () {
    expect(
      period.description(en, AstrologyMode.western),
      'Period: Saturn · governs houses 10, 11 · natal placement: house 12',
    );
  });

  test('renders all period depths and mode-specific node names', () {
    const minor = TransitDashaPeriod(
      tier: TransitDashaTier.praty,
      lord: AstrologyPlanet.rahu,
      occupiedHouse: 5,
    );
    expect(
      minor.description(en, AstrologyMode.western),
      'Minor period: North Node · natal placement: house 5',
    );
    expect(
      period.description(en, AstrologyMode.vedic),
      startsWith('Mahadasha: Saturn'),
    );
    expect(
      period
          .copyWith(tier: TransitDashaTier.antar)
          .description(en, AstrologyMode.western),
      startsWith('Sub-period: Saturn'),
    );
  });

  test('omits absent natal placement and empty governed houses', () {
    expect(
      period
          .copyWith(governedHouses: [], occupiedHouse: null)
          .description(en, AstrologyMode.western),
      'Period: Saturn',
    );
  });

  test('renders a direct link and every linked planet independently', () {
    const match = TransitWhyMatch(
      tier: TransitDashaTier.maha,
      lord: AstrologyPlanet.saturn,
      relation: TransitMatchRelation.direct,
      planet: AstrologyPlanet.saturn,
      sign: ZodiacSign.pisces,
      house: 12,
    );
    expect(
      match.description(en, AstrologyMode.western),
      'Direct link through Saturn (period) as Saturn moves through Pisces, '
      'house 12.',
    );
    expect(
      match
          .copyWith(
            tier: TransitDashaTier.antar,
            lord: AstrologyPlanet.mercury,
            relation: TransitMatchRelation.indirect,
            planet: AstrologyPlanet.sun,
            sign: ZodiacSign.virgo,
            house: 6,
          )
          .description(en, AstrologyMode.western),
      'Indirect link through Mercury (sub-period) as Sun moves through Virgo, '
      'house 6.',
    );
  });

  test('formats headings and supporting copy in Vietnamese', () {
    expect(
      vi.homeTransitChartHeader(AstrologyMode.western.wireValue),
      'Liên kết lá số · Lá số phương Tây',
    );
    expect(period.description(vi, AstrologyMode.western), contains('nhà 12'));
  });
}
