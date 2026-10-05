import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

part 'transit_why.freezed.dart';

enum TransitDashaTier {
  @JsonValue('maha')
  maha('maha'),
  @JsonValue('antar')
  antar('antar'),
  @JsonValue('praty')
  praty('praty'),
  unknown('unknown');

  const TransitDashaTier(this.wireValue);
  final String wireValue;
}

enum TransitMatchRelation {
  @JsonValue('direct')
  direct('direct'),
  @JsonValue('indirect')
  indirect('indirect'),
  unknown('unknown');

  const TransitMatchRelation(this.wireValue);
  final String wireValue;
}

/// The personal chart connections behind an upcoming transit card.
@freezed
abstract class TransitWhy with _$TransitWhy {
  const factory TransitWhy({
    required AstrologyMode mode,
    @Default(<TransitWhyFact>[]) List<TransitWhyFact> transit,
    @Default(<TransitDashaPeriod>[]) List<TransitDashaPeriod> dashaPeriods,
    @Default(<TransitWhyMatch>[]) List<TransitWhyMatch> matches,
    TransitWhyMatch? primaryMatch,
    @Default(<TransitHouseTheme>[]) List<TransitHouseTheme> houseThemes,
  }) = _TransitWhy;
}

@freezed
abstract class TransitWhyFact with _$TransitWhyFact {
  const factory TransitWhyFact({
    required AstrologyPlanet planet,
    required ZodiacSign sign,
    required int house,
    required String source,
  }) = _TransitWhyFact;
}

@freezed
abstract class TransitDashaPeriod with _$TransitDashaPeriod {
  const factory TransitDashaPeriod({
    required TransitDashaTier tier,
    required AstrologyPlanet lord,
    @Default(<int>[]) List<int> governedHouses,
    int? occupiedHouse,
    @Default(<int>[]) List<int> activatedHouses,
  }) = _TransitDashaPeriod;
}

@freezed
abstract class TransitWhyMatch with _$TransitWhyMatch {
  const factory TransitWhyMatch({
    required TransitDashaTier tier,
    required AstrologyPlanet lord,
    required TransitMatchRelation relation,
    required AstrologyPlanet planet,
    required ZodiacSign sign,
    required int house,
    @Default(<int>[]) List<int> governedHouses,
    int? occupiedHouse,
  }) = _TransitWhyMatch;
}

@freezed
abstract class TransitHouseTheme with _$TransitHouseTheme {
  const factory TransitHouseTheme({required int house, required String theme}) =
      _TransitHouseTheme;
}
