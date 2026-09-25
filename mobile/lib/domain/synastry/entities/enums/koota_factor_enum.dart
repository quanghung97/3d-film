import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/l10n/app_localizations.dart';

enum KootaFactorEnum {
  @JsonValue('Varna')
  varna,

  @JsonValue('Vashya')
  vashya,

  @JsonValue('Tara')
  tara,

  @JsonValue('Yoni')
  yoni,

  @JsonValue('Graha Maitri')
  grahaMaitri,

  @JsonValue('Gana')
  gana,

  @JsonValue('Bhakoot')
  bhakoot,

  @JsonValue('Nadi')
  nadi,

  /// A factor this build does not recognise.
  unknown,
}

extension KootaFactorEnumX on KootaFactorEnum {
  String displayName({
    required AppLocalizations l10n,
    required AstrologyMode mode,
  }) {
    return switch (mode) {
      AstrologyMode.vedic => vedicName(l10n),
      AstrologyMode.western => westernName(l10n),
    };
  }

  String westernName(AppLocalizations l10n) => switch (this) {
    KootaFactorEnum.varna => l10n.synastryKootaSocialArchetype,

    KootaFactorEnum.vashya => l10n.synastryKootaMutualAttractionType,

    KootaFactorEnum.tara => l10n.synastryKootaLunarFortuneCycle,

    KootaFactorEnum.yoni => l10n.synastryKootaInstinctiveCompatibilityType,

    KootaFactorEnum.grahaMaitri => l10n.synastryKootaMentalRapport,

    KootaFactorEnum.gana => l10n.synastryKootaTemperamentGroup,

    KootaFactorEnum.bhakoot => l10n.synastryKootaMoonSignHarmony,

    KootaFactorEnum.nadi => l10n.synastryKootaElementalChannel,

    KootaFactorEnum.unknown => l10n.synastryKootaUnknown,
  };

  String vedicName(AppLocalizations l10n) => switch (this) {
    KootaFactorEnum.varna => 'Varna',
    KootaFactorEnum.vashya => 'Vashya',
    KootaFactorEnum.tara => 'Tara',
    KootaFactorEnum.yoni => 'Yoni',
    KootaFactorEnum.grahaMaitri => 'Graha Maitri',
    KootaFactorEnum.gana => 'Gana',
    KootaFactorEnum.bhakoot => 'Bhakoot',
    KootaFactorEnum.nadi => 'Nadi',
    KootaFactorEnum.unknown => l10n.synastryKootaUnknown,
  };
}
