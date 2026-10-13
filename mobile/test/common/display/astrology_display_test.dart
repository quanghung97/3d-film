import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/gen/assets.gen.dart';

void main() {
  test('zodiac extension maps all twelve signs to existing artwork', () {
    final expected = {
      ZodiacSign.aries: Assets.icons.zodiac.aries,
      ZodiacSign.taurus: Assets.icons.zodiac.taurus,
      ZodiacSign.gemini: Assets.icons.zodiac.gemini,
      ZodiacSign.cancer: Assets.icons.zodiac.cancer,
      ZodiacSign.leo: Assets.icons.zodiac.leo,
      ZodiacSign.virgo: Assets.icons.zodiac.virgo,
      ZodiacSign.libra: Assets.icons.zodiac.libra,
      ZodiacSign.scorpio: Assets.icons.zodiac.scorpio,
      ZodiacSign.sagittarius: Assets.icons.zodiac.sagittarius,
      ZodiacSign.capricorn: Assets.icons.zodiac.capricorn,
      ZodiacSign.aquarius: Assets.icons.zodiac.aquarius,
      ZodiacSign.pisces: Assets.icons.zodiac.pisces,
    };
    for (final entry in expected.entries) {
      expect(entry.key.iconAsset?.path, entry.value.path);
    }
    expect(ZodiacSign.unknown.iconAsset, isNull);
    expect(ZodiacSign.purvaBhadrapadaNakshatra.iconAsset, isNull);
  });
}
