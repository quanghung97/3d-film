import 'package:json_annotation/json_annotation.dart';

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
