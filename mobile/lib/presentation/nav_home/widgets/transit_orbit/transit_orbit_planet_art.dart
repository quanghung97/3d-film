import 'package:flutter/material.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// One planet's artwork on the Home orbit and the tint it gives the sky.
///
/// Values come from the Figma Home frames, one per planet (`2174:27943`
/// Moon, `2139:15959` Sun, `2139:15828` Mars, `2141:16064` Mercury,
/// `2141:18498` Jupiter, `2141:16162` Venus, `2149:19484` Saturn,
/// `2151:19585` Rahu, `2153:19690` Ketu).
@immutable
final class TransitOrbitPlanetArt {
  const TransitOrbitPlanetArt({
    required this.image,
    required this.bounds,
    this.tint,
    this.tintOpacity = 0,
  });

  final AssetGenImage image;

  /// Where the artwork sits relative to the orbit's center, in design
  /// pixels. The art is not uniformly sized or concentric — glows and
  /// Saturn's rings shift each frame differently.
  final Rect bounds;

  /// Colour the frame overlays on the planet sky (`Rectangle 1255`, blend
  /// `OVERLAY`); null keeps the untinted night sky, which only the Moon does.
  final Color? tint;

  /// Fill opacity of [tint].
  final double tintOpacity;
}

extension AstrologyPlanetOrbitArtX on AstrologyPlanet {
  /// This planet's orbit artwork, or null where the design has none (the
  /// outer planets and unknown) — the orbit then draws no planet.
  TransitOrbitPlanetArt? get orbitArt {
    final art = Assets.images.transitOrbit;
    return switch (this) {
      AstrologyPlanet.moon => TransitOrbitPlanetArt(
        image: art.planetMoon,
        bounds: const Rect.fromLTWH(-149.5, -149.5, 300, 300),
      ),
      AstrologyPlanet.sun => TransitOrbitPlanetArt(
        image: art.planetSun,
        bounds: const Rect.fromLTWH(-154.5, -158.5, 315, 315),
        tint: const Color(0xFFFFCF67),
        tintOpacity: 0.4,
      ),
      AstrologyPlanet.mars => TransitOrbitPlanetArt(
        image: art.planetMars,
        bounds: const Rect.fromLTWH(-167.5, -164.5, 328, 328),
        tint: const Color(0xFFE64C02),
        tintOpacity: 0.4,
      ),
      AstrologyPlanet.mercury => TransitOrbitPlanetArt(
        image: art.planetMercury,
        bounds: const Rect.fromLTWH(-159.5, -160.5, 319, 319),
        tint: const Color(0xFF6070B0),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.jupiter => TransitOrbitPlanetArt(
        image: art.planetJupiter,
        bounds: const Rect.fromLTWH(-154.5, -164.5, 328, 328),
        tint: const Color(0xFF6B3715),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.venus => TransitOrbitPlanetArt(
        image: art.planetVenus,
        bounds: const Rect.fromLTWH(-154.5, -160.5, 323, 323),
        tint: const Color(0xFFB67222),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.saturn => TransitOrbitPlanetArt(
        image: art.planetSaturn,
        bounds: const Rect.fromLTWH(-103.5, -165.5, 330, 330),
        tint: const Color(0xFFDDC5AD),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.rahu => TransitOrbitPlanetArt(
        image: art.planetRahu,
        bounds: const Rect.fromLTWH(-161.5, -161.5, 324, 324),
        tint: const Color(0xFF2C435B),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.ketu => TransitOrbitPlanetArt(
        image: art.planetKetu,
        bounds: const Rect.fromLTWH(-160.76, -161.24, 320.97, 326.44),
        tint: const Color(0xFF4D1A04),
        tintOpacity: 0.5,
      ),
      AstrologyPlanet.uranus ||
      AstrologyPlanet.neptune ||
      AstrologyPlanet.pluto ||
      AstrologyPlanet.unknown => null,
    };
  }
}
