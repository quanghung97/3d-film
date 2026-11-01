import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  TransitEvent event({
    TransitEventType type = TransitEventType.nakshatraChange,
    String? title,
  }) => TransitEvent(
    id: 'evt-1',
    planet: AstrologyPlanet.moon,
    type: type,
    sign: ZodiacSign.taurus,
    nakshatra: 'Rohini',
    occursAt: DateTime(2026, 3, 12, 9, 41),
    title: title,
  );

  test('uses the feed headline when it sends one', () {
    expect(
      event(
        title: 'A changing rhythm around marriage',
      ).headline(l10n, AstrologyMode.vedic),
      'A changing rhythm around marriage',
    );
  });

  test('otherwise names the planet and the nakshatra it entered', () {
    expect(
      event().headline(l10n, AstrologyMode.vedic),
      'Moon in Rohini (Growth & Fertility)',
    );
  });

  test('names the sign for a sign change, and always in Western', () {
    expect(
      event(
        type: TransitEventType.signChange,
      ).headline(l10n, AstrologyMode.vedic),
      'Moon in ${ZodiacSign.taurus.displayName(l10n, mode: AstrologyMode.vedic)}',
    );
    expect(
      event().headline(l10n, AstrologyMode.western),
      'Moon in ${ZodiacSign.taurus.displayName(l10n, mode: AstrologyMode.western)}',
    );
  });
}
