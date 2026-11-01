import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final vi = lookupAppLocalizations(const Locale('vi'));
  const englishLabels = [
    'Ashwini (Healing & Renewal)',
    'Bharani (Bearing & Transformation)',
    'Krittika (Cutting & Purification)',
    'Rohini (Growth & Fertility)',
    'Mrigashira (Seeking & Discovery)',
    'Ardra (Storm & Transformation)',
    'Punarvasu (Renewal & Return)',
    'Pushya (Nourishment & Growth)',
    'Ashlesha (Embrace & Binding)',
    'Magha (Royalty & Ancestry)',
    'Purva Phalguni (Pleasure & Creativity)',
    'Uttara Phalguni (Partnership & Commitment)',
    'Hasta (Skill & Craftsmanship)',
    'Chitra (Beauty & Brilliance)',
    'Swati (Independence & Freedom)',
    'Vishakha (Ambition & Achievement)',
    'Anuradha (Friendship & Devotion)',
    'Jyeshtha (Leadership & Authority)',
    'Mula (Roots & Origins)',
    'Purva Ashadha (Determination & Victory)',
    'Uttara Ashadha (Endurance & Triumph)',
    'Shravana (Listening & Learning)',
    'Dhanishta (Wealth & Rhythm)',
    'Shatabhisha (Healing & Mystery)',
    'Purva Bhadrapada (Intensity & Transformation)',
    'Uttara Bhadrapada (Depth & Wisdom)',
    'Revati (Prosperity & Protection)',
  ];

  test('all 27 display labels use the approved English symbolic meanings', () {
    expect(englishLabels, hasLength(27));
    for (final label in englishLabels) {
      final name = label.split(' (').first;
      expect(name.nakshatraDisplayName(en), label);
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('preserves Sanskrit names and localizes meanings for $locale', () {
      final l10n = lookupAppLocalizations(locale);
      for (final english in englishLabels) {
        final name = english.split(' (').first;
        final display = name.nakshatraDisplayName(l10n);
        expect(display, startsWith('$name ('));
        expect(display, endsWith(')'));
        if (locale.languageCode != 'en') expect(display, isNot(english));
      }
    });
  }

  test('relocalizes decorated labels and known legacy Western aliases', () {
    expect(
      'The Healer'.nakshatraDisplayName(en),
      'Shatabhisha (Healing & Mystery)',
    );
    expect(
      'Ashwini (Healing & Renewal)'.nakshatraDisplayName(vi),
      'Ashwini (Chữa lành & Đổi mới)',
    );
    expect('  ASHWINI  '.nakshatraDisplayName(en), englishLabels.first);
  });

  test('retains unknown and absent source labels without guessing', () {
    for (final value in ['', '—', 'Al-Zubana', 'Unrecognized (Meaning)']) {
      expect(value.nakshatraDisplayName(en), value);
    }
  });
}
