import 'package:flutter/material.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The gold-ring avatar disc used for both the chart-pair cells (140x136)
/// and the small F-03 partner rows (~44pt): a filled circle, the gold ring
/// texture, and the sun-sign glyph on top. [sign] is null for an empty cell
/// (no partner selected, or no own-chart data yet).
class SynastryAvatar extends StatelessWidget {
  const SynastryAvatar({
    required this.width,
    double? height,
    this.sign,
    super.key,
  }) : height = height ?? width;

  final double width;
  final double height;
  final ZodiacSign? sign;

  @override
  Widget build(BuildContext context) {
    // Figma's avatar disc (`ELLIPSE` 117x117 inside the 140x136 cell) has no
    // bound semantic token, so `#22232F` is a documented literal.
    final discDiameter = width * 117 / 140;
    final glyphAsset = sign == null ? null : _zodiacAsset(sign!);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: discDiameter,
            height: discDiameter,
            decoration: const BoxDecoration(
              color: Color(0xFF22232F),
              shape: BoxShape.circle,
            ),
          ),
          Assets.images.synastry.imageSynastryAvatarRing.image(
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
          if (glyphAsset != null)
            glyphAsset.svg(width: width * 0.5, height: height * 0.5),
        ],
      ),
    );
  }
}

/// Maps a resolved sun sign to its Figma-authored glyph (D6: Aries/Libra are
/// the Figma originals, the other ten are in-repo authored equivalents —
/// see the implementation report's zodiac glyph debt note).
SvgGenImage? _zodiacAsset(ZodiacSign sign) => switch (sign) {
  ZodiacSign.aries => Assets.icons.zodiac.aries,
  ZodiacSign.taurus => Assets.icons.zodiac.taurus,
  ZodiacSign.gemini => Assets.icons.zodiac.gemini,
  ZodiacSign.cancer => Assets.icons.zodiac.cancer,
  ZodiacSign.leo => Assets.icons.zodiac.leo,
  ZodiacSign.virgo => Assets.icons.zodiac.virgo,
  ZodiacSign.libra => Assets.icons.zodiac.libra,
  ZodiacSign.scorpio => Assets.icons.zodiac.scorpio,
  ZodiacSign.sagittarius => Assets.icons.zodiac.sagittarius,
  ZodiacSign.capricorn => Assets.icons.zodiac.capricorn,
  ZodiacSign.aquarius => Assets.icons.zodiac.aquarius,
  ZodiacSign.pisces => Assets.icons.zodiac.pisces,

  ZodiacSign.unknown || ZodiacSign.purvaBhadrapadaNakshatra => null,
};
