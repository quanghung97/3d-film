import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';

/// The native chart returned by the partner chart engine.
sealed class PartnerChartResult {
  const PartnerChartResult({
    this.isEnrichment,
    this.birthInfo,
    this.moonLongitude,
    this.lifePeriods = const [],
  });

  /// Whether the engine produced an enrichment chart rather than a full chart.
  final bool? isEnrichment;

  /// Birth data used by the engine for this chart.
  final PartnerChartBirthInfo? birthInfo;

  /// Ecliptic moon longitude in degrees, when the engine provides it.
  final double? moonLongitude;

  /// Typed major periods parsed from the opaque dasha/period records; empty
  /// when the engine supplied none that could be read.
  final List<ChartLifePeriod> lifePeriods;

  /// Calculation system used for the chart.
  AstrologyMode get mode;
}

/// Vedic branch of [PartnerChartResult].
final class VedicPartnerChartResult extends PartnerChartResult {
  const VedicPartnerChartResult({
    super.isEnrichment,
    super.birthInfo,
    super.moonLongitude,
    super.lifePeriods,
    this.ascendant,
    this.houses,
    this.dasha,
    this.varga,
  });

  @override
  AstrologyMode get mode => AstrologyMode.vedic;

  /// Vedic ascendant details.
  final VedicPartnerChartAscendant? ascendant;

  /// Vedic houses with their planets and aspects.
  final List<VedicPartnerChartHouse>? houses;

  /// Vimshottari dasha data returned by the engine.
  final PartnerChartDasha? dasha;

  /// Optional divisional-chart positions keyed by engine-defined chart names.
  final Map<String, Map<String, PartnerChartVargaPosition>>? varga;
}

/// Western branch of [PartnerChartResult].
final class WesternPartnerChartResult extends PartnerChartResult {
  const WesternPartnerChartResult({
    super.isEnrichment,
    super.birthInfo,
    super.moonLongitude,
    super.lifePeriods,
    this.ascendant,
    this.houses,
    this.period,
    this.harmonicCharts,
  });

  @override
  AstrologyMode get mode => AstrologyMode.western;

  /// Western ascendant details.
  final WesternPartnerChartAscendant? ascendant;

  /// Western houses with their planets and aspects.
  final List<WesternPartnerChartHouse>? houses;

  /// Planetary period data returned by the engine.
  final PartnerChartPeriod? period;

  /// Optional harmonic-chart payload keyed by engine-defined chart names.
  final Map<String, Map<String, Map<String, Object?>>>? harmonicCharts;
}

/// Birth details echoed by the partner chart engine.
final class PartnerChartBirthInfo {
  const PartnerChartBirthInfo({
    this.date,
    this.time,
    this.place,
    this.latitude,
    this.longitude,
    this.timezone,
    this.gender,
  });

  final String? date;
  final String? time;
  final String? place;
  final double? latitude;
  final double? longitude;
  final String? timezone;
  final SynastryProfileGender? gender;
}

/// Shared planetary position fields used by both chart systems.
abstract class PartnerChartPlanet {
  const PartnerChartPlanet({
    this.planet,
    this.sign,
    this.degree,
    this.motion,
    this.speed,
    this.status,
    this.statusCategory,
    this.isCombust,
    this.combustType,
    this.sunDistance,
  });

  final AstrologyPlanet? planet;
  final ZodiacSign? sign;
  final String? degree;
  final PartnerChartPlanetMotion? motion;
  final String? speed;
  final String? status;
  final String? statusCategory;
  final bool? isCombust;
  final String? combustType;
  final double? sunDistance;
}

/// Vedic planetary position and its Vedic-specific metadata.
final class VedicPartnerChartPlanet extends PartnerChartPlanet {
  const VedicPartnerChartPlanet({
    super.planet,
    super.sign,
    super.degree,
    super.motion,
    super.speed,
    super.status,
    super.statusCategory,
    super.isCombust,
    super.combustType,
    super.sunDistance,
    this.sanskrit,
    this.nakshatra,
    this.nakshatraLord,
    this.pada,
    this.avastha,
    this.isVargottama,
  });

  final String? sanskrit;
  final String? nakshatra;
  final AstrologyPlanet? nakshatraLord;
  final int? pada;
  final String? avastha;
  final bool? isVargottama;
}

/// Western planetary position and its Western-specific metadata.
final class WesternPartnerChartPlanet extends PartnerChartPlanet {
  const WesternPartnerChartPlanet({
    super.planet,
    super.sign,
    super.degree,
    super.motion,
    super.speed,
    super.status,
    super.statusCategory,
    super.isCombust,
    super.combustType,
    super.sunDistance,
    this.lunarMansion,
    this.mansionLord,
    this.mansionQuarter,
    this.maturityStage,
    this.isChartConsistent,
  });

  final String? lunarMansion;
  final AstrologyPlanet? mansionLord;
  final int? mansionQuarter;
  final String? maturityStage;
  final bool? isChartConsistent;
}

/// One planetary aspect affecting a chart house.
final class PartnerChartAspect {
  const PartnerChartAspect({this.planet, this.houseCount, this.strength});

  final AstrologyPlanet? planet;
  final int? houseCount;
  final String? strength;
}

/// Vedic ascendant details.
final class VedicPartnerChartAscendant {
  const VedicPartnerChartAscendant({
    this.degree,
    this.sign,
    this.nakshatra,
    this.nakshatraLord,
    this.pada,
  });

  final String? degree;
  final ZodiacSign? sign;
  final String? nakshatra;
  final AstrologyPlanet? nakshatraLord;
  final int? pada;
}

/// Western ascendant details.
final class WesternPartnerChartAscendant {
  const WesternPartnerChartAscendant({
    this.degree,
    this.sign,
    this.lunarMansion,
    this.mansionLord,
    this.mansionQuarter,
  });

  final String? degree;
  final ZodiacSign? sign;
  final String? lunarMansion;
  final AstrologyPlanet? mansionLord;
  final int? mansionQuarter;
}

/// One Vedic house and its occupants.
final class VedicPartnerChartHouse {
  const VedicPartnerChartHouse({
    this.house,
    this.sanskrit,
    this.meaning,
    this.sign,
    this.houseLord,
    this.planets,
    this.aspectedBy,
    this.ascendant,
    this.ascendantSign,
    this.ascendantNakshatra,
    this.ascendantNakshatraLord,
    this.ascendantPada,
  });

  final int? house;
  final String? sanskrit;
  final String? meaning;
  final ZodiacSign? sign;
  final AstrologyPlanet? houseLord;
  final List<VedicPartnerChartPlanet>? planets;
  final List<PartnerChartAspect>? aspectedBy;
  final String? ascendant;
  final ZodiacSign? ascendantSign;
  final String? ascendantNakshatra;
  final AstrologyPlanet? ascendantNakshatraLord;
  final int? ascendantPada;
}

/// One Western house and its occupants.
final class WesternPartnerChartHouse {
  const WesternPartnerChartHouse({
    this.house,
    this.meaning,
    this.sign,
    this.houseLord,
    this.planets,
    this.aspectedBy,
    this.ascendant,
    this.ascendantSign,
    this.ascendantMansion,
    this.ascendantMansionLord,
    this.ascendantQuarter,
  });

  final int? house;
  final String? meaning;
  final ZodiacSign? sign;
  final AstrologyPlanet? houseLord;
  final List<WesternPartnerChartPlanet>? planets;
  final List<PartnerChartAspect>? aspectedBy;
  final String? ascendant;
  final ZodiacSign? ascendantSign;
  final String? ascendantMansion;
  final AstrologyPlanet? ascendantMansionLord;
  final int? ascendantQuarter;
}

/// Vedic divisional-chart position.
final class PartnerChartVargaPosition {
  const PartnerChartVargaPosition({
    this.sign,
    this.signIndex,
    this.houseFromLagna,
  });

  final ZodiacSign? sign;
  final int? signIndex;
  final int? houseFromLagna;
}

/// Vimshottari dasha container.
final class PartnerChartDasha {
  const PartnerChartDasha({this.vimshottariDasha});

  final PartnerChartVimshottariDasha? vimshottariDasha;
}

/// Dasha records whose provider-defined fields are intentionally opaque.
final class PartnerChartVimshottariDasha {
  const PartnerChartVimshottariDasha({this.currentDasha, this.mahadashas});

  final Map<String, Object?>? currentDasha;
  final List<Map<String, Object?>>? mahadashas;
}

/// Western planetary-period container.
final class PartnerChartPeriod {
  const PartnerChartPeriod({this.planetaryPeriods});

  final PartnerChartPlanetaryPeriods? planetaryPeriods;
}

/// Planetary-period records whose provider-defined fields are intentionally opaque.
final class PartnerChartPlanetaryPeriods {
  const PartnerChartPlanetaryPeriods({this.currentPeriod, this.majorPeriods});

  final Map<String, Object?>? currentPeriod;
  final List<Map<String, Object?>>? majorPeriods;
}
