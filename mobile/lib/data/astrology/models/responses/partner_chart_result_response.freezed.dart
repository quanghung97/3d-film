// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'partner_chart_result_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
PartnerChartResultResponse _$PartnerChartResultResponseFromJson(
  Map<String, dynamic> json
) {
        switch (json['mode']) {
                  case 'vedic':
          return VedicPartnerChartResultResponse.fromJson(
            json
          );
                case 'western':
          return WesternPartnerChartResultResponse.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'mode',
  'PartnerChartResultResponse',
  'Invalid union type "${json['mode']}"!'
);
        }
      
}

/// @nodoc
mixin _$PartnerChartResultResponse {

/// Whether this is an enrichment chart.
 bool? get isEnrichment;/// Birth data echoed by the chart engine.
 PartnerChartBirthInfoResponse? get birthInfo;/// Moon longitude in degrees, or null when unavailable.
 double? get moonLongitude;/// Vedic ascendant details.
 Object? get ascendant;/// Vedic houses in chart order.
 List<Object>? get houses;
/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartResultResponseCopyWith<PartnerChartResultResponse> get copyWith => _$PartnerChartResultResponseCopyWithImpl<PartnerChartResultResponse>(this as PartnerChartResultResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PartnerChartResultResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartResultResponse&&(identical(other.isEnrichment, _this.isEnrichment) || other.isEnrichment == _this.isEnrichment)&&(identical(other.birthInfo, _this.birthInfo) || other.birthInfo == _this.birthInfo)&&(identical(other.moonLongitude, _this.moonLongitude) || other.moonLongitude == _this.moonLongitude)&&const DeepCollectionEquality().equals(other.ascendant, _this.ascendant)&&const DeepCollectionEquality().equals(other.houses, _this.houses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartResultResponse;
  return Object.hash(runtimeType,_this.isEnrichment,_this.birthInfo,_this.moonLongitude,const DeepCollectionEquality().hash(_this.ascendant),const DeepCollectionEquality().hash(_this.houses));
}

@override
String toString() {
  final _this = this as PartnerChartResultResponse;
  return 'PartnerChartResultResponse(isEnrichment: ${_this.isEnrichment}, birthInfo: ${_this.birthInfo}, moonLongitude: ${_this.moonLongitude}, ascendant: ${_this.ascendant}, houses: ${_this.houses})';
}


}

/// @nodoc
abstract mixin class $PartnerChartResultResponseCopyWith<$Res>  {
  factory $PartnerChartResultResponseCopyWith(PartnerChartResultResponse value, $Res Function(PartnerChartResultResponse) _then) = _$PartnerChartResultResponseCopyWithImpl;
@useResult
$Res call({
 bool? isEnrichment, PartnerChartBirthInfoResponse? birthInfo, double? moonLongitude
});


$PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo;

}
/// @nodoc
class _$PartnerChartResultResponseCopyWithImpl<$Res>
    implements $PartnerChartResultResponseCopyWith<$Res> {
  _$PartnerChartResultResponseCopyWithImpl(this._self, this._then);

  final PartnerChartResultResponse _self;
  final $Res Function(PartnerChartResultResponse) _then;

/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isEnrichment = freezed,Object? birthInfo = freezed,Object? moonLongitude = freezed,}) {
  return _then(_self.copyWith(
isEnrichment: freezed == isEnrichment ? _self.isEnrichment : isEnrichment // ignore: cast_nullable_to_non_nullable
as bool?,birthInfo: freezed == birthInfo ? _self.birthInfo : birthInfo // ignore: cast_nullable_to_non_nullable
as PartnerChartBirthInfoResponse?,moonLongitude: freezed == moonLongitude ? _self.moonLongitude : moonLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo {
    if (_self.birthInfo == null) {
    return null;
  }

  return $PartnerChartBirthInfoResponseCopyWith<$Res>(_self.birthInfo!, (value) {
    return _then(_self.copyWith(birthInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartnerChartResultResponse].
extension PartnerChartResultResponsePatterns on PartnerChartResultResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VedicPartnerChartResultResponse value)?  vedic,TResult Function( WesternPartnerChartResultResponse value)?  western,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse() when vedic != null:
return vedic(_that);case WesternPartnerChartResultResponse() when western != null:
return western(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VedicPartnerChartResultResponse value)  vedic,required TResult Function( WesternPartnerChartResultResponse value)  western,}){
final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse():
return vedic(_that);case WesternPartnerChartResultResponse():
return western(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VedicPartnerChartResultResponse value)?  vedic,TResult? Function( WesternPartnerChartResultResponse value)?  western,}){
final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse() when vedic != null:
return vedic(_that);case WesternPartnerChartResultResponse() when western != null:
return western(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  VedicPartnerChartAscendantResponse? ascendant,  List<VedicPartnerChartHouseResponse>? houses,  PartnerChartDashaResponse? dasha,  Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga)?  vedic,TResult Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  WesternPartnerChartAscendantResponse? ascendant,  List<WesternPartnerChartHouseResponse>? houses,  PartnerChartPeriodResponse? period,  Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts)?  western,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse() when vedic != null:
return vedic(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.dasha,_that.varga);case WesternPartnerChartResultResponse() when western != null:
return western(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.period,_that.harmonicCharts);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  VedicPartnerChartAscendantResponse? ascendant,  List<VedicPartnerChartHouseResponse>? houses,  PartnerChartDashaResponse? dasha,  Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga)  vedic,required TResult Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  WesternPartnerChartAscendantResponse? ascendant,  List<WesternPartnerChartHouseResponse>? houses,  PartnerChartPeriodResponse? period,  Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts)  western,}) {final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse():
return vedic(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.dasha,_that.varga);case WesternPartnerChartResultResponse():
return western(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.period,_that.harmonicCharts);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  VedicPartnerChartAscendantResponse? ascendant,  List<VedicPartnerChartHouseResponse>? houses,  PartnerChartDashaResponse? dasha,  Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga)?  vedic,TResult? Function( bool? isEnrichment,  PartnerChartBirthInfoResponse? birthInfo,  double? moonLongitude,  WesternPartnerChartAscendantResponse? ascendant,  List<WesternPartnerChartHouseResponse>? houses,  PartnerChartPeriodResponse? period,  Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts)?  western,}) {final _that = this;
switch (_that) {
case VedicPartnerChartResultResponse() when vedic != null:
return vedic(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.dasha,_that.varga);case WesternPartnerChartResultResponse() when western != null:
return western(_that.isEnrichment,_that.birthInfo,_that.moonLongitude,_that.ascendant,_that.houses,_that.period,_that.harmonicCharts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class VedicPartnerChartResultResponse implements PartnerChartResultResponse {
  const VedicPartnerChartResultResponse({this.isEnrichment, this.birthInfo, this.moonLongitude, this.ascendant,  List<VedicPartnerChartHouseResponse>? houses, this.dasha,  Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga,  String? $type}): _houses = houses,_varga = varga,$type = $type ?? 'vedic';
  factory VedicPartnerChartResultResponse.fromJson(Map<String, dynamic> json) => _$VedicPartnerChartResultResponseFromJson(json);

/// Whether this is an enrichment chart.
@override final  bool? isEnrichment;
/// Birth data echoed by the chart engine.
@override final  PartnerChartBirthInfoResponse? birthInfo;
/// Moon longitude in degrees, or null when unavailable.
@override final  double? moonLongitude;
/// Vedic ascendant details.
@override final  VedicPartnerChartAscendantResponse? ascendant;
/// Vedic houses in chart order.
 final  List<VedicPartnerChartHouseResponse>? _houses;
/// Vedic houses in chart order.
@override List<VedicPartnerChartHouseResponse>? get houses {
  final value = _houses;
  if (value == null) return null;
  if (_houses is EqualUnmodifiableListView) return _houses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Vimshottari dasha data.
 final  PartnerChartDashaResponse? dasha;
/// Optional divisional-chart positions keyed by engine-defined names.
 final  Map<String, Map<String, PartnerChartVargaPositionResponse>>? _varga;
/// Optional divisional-chart positions keyed by engine-defined names.
 Map<String, Map<String, PartnerChartVargaPositionResponse>>? get varga {
  final value = _varga;
  if (value == null) return null;
  if (_varga is EqualUnmodifiableMapView) return _varga;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VedicPartnerChartResultResponseCopyWith<VedicPartnerChartResultResponse> get copyWith => _$VedicPartnerChartResultResponseCopyWithImpl<VedicPartnerChartResultResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VedicPartnerChartResultResponse&&(identical(other.isEnrichment, isEnrichment) || other.isEnrichment == isEnrichment)&&(identical(other.birthInfo, birthInfo) || other.birthInfo == birthInfo)&&(identical(other.moonLongitude, moonLongitude) || other.moonLongitude == moonLongitude)&&(identical(other.ascendant, ascendant) || other.ascendant == ascendant)&&const DeepCollectionEquality().equals(other.houses, _houses)&&(identical(other.dasha, dasha) || other.dasha == dasha)&&const DeepCollectionEquality().equals(other.varga, _varga));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isEnrichment,birthInfo,moonLongitude,ascendant,const DeepCollectionEquality().hash(_houses),dasha,const DeepCollectionEquality().hash(_varga));
}

@override
String toString() {
    return 'PartnerChartResultResponse.vedic(isEnrichment: $isEnrichment, birthInfo: $birthInfo, moonLongitude: $moonLongitude, ascendant: $ascendant, houses: $houses, dasha: $dasha, varga: $varga)';
}


}

/// @nodoc
abstract mixin class $VedicPartnerChartResultResponseCopyWith<$Res> implements $PartnerChartResultResponseCopyWith<$Res> {
  factory $VedicPartnerChartResultResponseCopyWith(VedicPartnerChartResultResponse value, $Res Function(VedicPartnerChartResultResponse) _then) = _$VedicPartnerChartResultResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? isEnrichment, PartnerChartBirthInfoResponse? birthInfo, double? moonLongitude, VedicPartnerChartAscendantResponse? ascendant, List<VedicPartnerChartHouseResponse>? houses, PartnerChartDashaResponse? dasha, Map<String, Map<String, PartnerChartVargaPositionResponse>>? varga
});


@override $PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo;$VedicPartnerChartAscendantResponseCopyWith<$Res>? get ascendant;$PartnerChartDashaResponseCopyWith<$Res>? get dasha;

}
/// @nodoc
class _$VedicPartnerChartResultResponseCopyWithImpl<$Res>
    implements $VedicPartnerChartResultResponseCopyWith<$Res> {
  _$VedicPartnerChartResultResponseCopyWithImpl(this._self, this._then);

  final VedicPartnerChartResultResponse _self;
  final $Res Function(VedicPartnerChartResultResponse) _then;

/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isEnrichment = freezed,Object? birthInfo = freezed,Object? moonLongitude = freezed,Object? ascendant = freezed,Object? houses = freezed,Object? dasha = freezed,Object? varga = freezed,}) {
  return _then(VedicPartnerChartResultResponse(
isEnrichment: freezed == isEnrichment ? _self.isEnrichment : isEnrichment // ignore: cast_nullable_to_non_nullable
as bool?,birthInfo: freezed == birthInfo ? _self.birthInfo : birthInfo // ignore: cast_nullable_to_non_nullable
as PartnerChartBirthInfoResponse?,moonLongitude: freezed == moonLongitude ? _self.moonLongitude : moonLongitude // ignore: cast_nullable_to_non_nullable
as double?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as VedicPartnerChartAscendantResponse?,houses: freezed == houses ? _self._houses : houses // ignore: cast_nullable_to_non_nullable
as List<VedicPartnerChartHouseResponse>?,dasha: freezed == dasha ? _self.dasha : dasha // ignore: cast_nullable_to_non_nullable
as PartnerChartDashaResponse?,varga: freezed == varga ? _self._varga : varga // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, PartnerChartVargaPositionResponse>>?,
  ));
}

/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo {
    if (_self.birthInfo == null) {
    return null;
  }

  return $PartnerChartBirthInfoResponseCopyWith<$Res>(_self.birthInfo!, (value) {
    return _then(_self.copyWith(birthInfo: value));
  });
}/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VedicPartnerChartAscendantResponseCopyWith<$Res>? get ascendant {
    if (_self.ascendant == null) {
    return null;
  }

  return $VedicPartnerChartAscendantResponseCopyWith<$Res>(_self.ascendant!, (value) {
    return _then(_self.copyWith(ascendant: value));
  });
}/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartDashaResponseCopyWith<$Res>? get dasha {
    if (_self.dasha == null) {
    return null;
  }

  return $PartnerChartDashaResponseCopyWith<$Res>(_self.dasha!, (value) {
    return _then(_self.copyWith(dasha: value));
  });
}
}

/// @nodoc
@JsonSerializable(createToJson: false)

class WesternPartnerChartResultResponse implements PartnerChartResultResponse {
  const WesternPartnerChartResultResponse({this.isEnrichment, this.birthInfo, this.moonLongitude, this.ascendant,  List<WesternPartnerChartHouseResponse>? houses, this.period,  Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts,  String? $type}): _houses = houses,_harmonicCharts = harmonicCharts,$type = $type ?? 'western';
  factory WesternPartnerChartResultResponse.fromJson(Map<String, dynamic> json) => _$WesternPartnerChartResultResponseFromJson(json);

/// Whether this is an enrichment chart.
@override final  bool? isEnrichment;
/// Birth data echoed by the chart engine.
@override final  PartnerChartBirthInfoResponse? birthInfo;
/// Moon longitude in degrees, or null when unavailable.
@override final  double? moonLongitude;
/// Western ascendant details.
@override final  WesternPartnerChartAscendantResponse? ascendant;
/// Western houses in chart order.
 final  List<WesternPartnerChartHouseResponse>? _houses;
/// Western houses in chart order.
@override List<WesternPartnerChartHouseResponse>? get houses {
  final value = _houses;
  if (value == null) return null;
  if (_houses is EqualUnmodifiableListView) return _houses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Planetary period data.
 final  PartnerChartPeriodResponse? period;
/// Optional harmonic-chart payload keyed by engine-defined names.
 final  Map<String, Map<String, Map<String, dynamic>>>? _harmonicCharts;
/// Optional harmonic-chart payload keyed by engine-defined names.
 Map<String, Map<String, Map<String, dynamic>>>? get harmonicCharts {
  final value = _harmonicCharts;
  if (value == null) return null;
  if (_harmonicCharts is EqualUnmodifiableMapView) return _harmonicCharts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WesternPartnerChartResultResponseCopyWith<WesternPartnerChartResultResponse> get copyWith => _$WesternPartnerChartResultResponseCopyWithImpl<WesternPartnerChartResultResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WesternPartnerChartResultResponse&&(identical(other.isEnrichment, isEnrichment) || other.isEnrichment == isEnrichment)&&(identical(other.birthInfo, birthInfo) || other.birthInfo == birthInfo)&&(identical(other.moonLongitude, moonLongitude) || other.moonLongitude == moonLongitude)&&(identical(other.ascendant, ascendant) || other.ascendant == ascendant)&&const DeepCollectionEquality().equals(other.houses, _houses)&&(identical(other.period, period) || other.period == period)&&const DeepCollectionEquality().equals(other.harmonicCharts, _harmonicCharts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isEnrichment,birthInfo,moonLongitude,ascendant,const DeepCollectionEquality().hash(_houses),period,const DeepCollectionEquality().hash(_harmonicCharts));
}

@override
String toString() {
    return 'PartnerChartResultResponse.western(isEnrichment: $isEnrichment, birthInfo: $birthInfo, moonLongitude: $moonLongitude, ascendant: $ascendant, houses: $houses, period: $period, harmonicCharts: $harmonicCharts)';
}


}

/// @nodoc
abstract mixin class $WesternPartnerChartResultResponseCopyWith<$Res> implements $PartnerChartResultResponseCopyWith<$Res> {
  factory $WesternPartnerChartResultResponseCopyWith(WesternPartnerChartResultResponse value, $Res Function(WesternPartnerChartResultResponse) _then) = _$WesternPartnerChartResultResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? isEnrichment, PartnerChartBirthInfoResponse? birthInfo, double? moonLongitude, WesternPartnerChartAscendantResponse? ascendant, List<WesternPartnerChartHouseResponse>? houses, PartnerChartPeriodResponse? period, Map<String, Map<String, Map<String, dynamic>>>? harmonicCharts
});


@override $PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo;$WesternPartnerChartAscendantResponseCopyWith<$Res>? get ascendant;$PartnerChartPeriodResponseCopyWith<$Res>? get period;

}
/// @nodoc
class _$WesternPartnerChartResultResponseCopyWithImpl<$Res>
    implements $WesternPartnerChartResultResponseCopyWith<$Res> {
  _$WesternPartnerChartResultResponseCopyWithImpl(this._self, this._then);

  final WesternPartnerChartResultResponse _self;
  final $Res Function(WesternPartnerChartResultResponse) _then;

/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isEnrichment = freezed,Object? birthInfo = freezed,Object? moonLongitude = freezed,Object? ascendant = freezed,Object? houses = freezed,Object? period = freezed,Object? harmonicCharts = freezed,}) {
  return _then(WesternPartnerChartResultResponse(
isEnrichment: freezed == isEnrichment ? _self.isEnrichment : isEnrichment // ignore: cast_nullable_to_non_nullable
as bool?,birthInfo: freezed == birthInfo ? _self.birthInfo : birthInfo // ignore: cast_nullable_to_non_nullable
as PartnerChartBirthInfoResponse?,moonLongitude: freezed == moonLongitude ? _self.moonLongitude : moonLongitude // ignore: cast_nullable_to_non_nullable
as double?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as WesternPartnerChartAscendantResponse?,houses: freezed == houses ? _self._houses : houses // ignore: cast_nullable_to_non_nullable
as List<WesternPartnerChartHouseResponse>?,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as PartnerChartPeriodResponse?,harmonicCharts: freezed == harmonicCharts ? _self._harmonicCharts : harmonicCharts // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, Map<String, dynamic>>>?,
  ));
}

/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartBirthInfoResponseCopyWith<$Res>? get birthInfo {
    if (_self.birthInfo == null) {
    return null;
  }

  return $PartnerChartBirthInfoResponseCopyWith<$Res>(_self.birthInfo!, (value) {
    return _then(_self.copyWith(birthInfo: value));
  });
}/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WesternPartnerChartAscendantResponseCopyWith<$Res>? get ascendant {
    if (_self.ascendant == null) {
    return null;
  }

  return $WesternPartnerChartAscendantResponseCopyWith<$Res>(_self.ascendant!, (value) {
    return _then(_self.copyWith(ascendant: value));
  });
}/// Create a copy of PartnerChartResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartPeriodResponseCopyWith<$Res>? get period {
    if (_self.period == null) {
    return null;
  }

  return $PartnerChartPeriodResponseCopyWith<$Res>(_self.period!, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// @nodoc
mixin _$PartnerChartBirthInfoResponse {

/// Birth date in `YYYY-MM-DD` format.
 String? get date;/// Birth time in `HH:mm:ss` format.
 String? get time;/// Birth place label used by the engine.
 String? get place;/// Birth latitude in decimal degrees.
 double? get latitude;/// Birth longitude in decimal degrees.
 double? get longitude;/// IANA timezone at the birth place.
 String? get timezone;/// Profile gender under the backend's `male`/`female`/`other` values.
 SynastryProfileGender? get gender;/// Profile orientation when supplied by the backend.
 SynastryProfileOrientation? get sexualOrientation;
/// Create a copy of PartnerChartBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartBirthInfoResponseCopyWith<PartnerChartBirthInfoResponse> get copyWith => _$PartnerChartBirthInfoResponseCopyWithImpl<PartnerChartBirthInfoResponse>(this as PartnerChartBirthInfoResponse, _$identity);

  /// Serializes this PartnerChartBirthInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartBirthInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartBirthInfoResponse&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.sexualOrientation, _this.sexualOrientation) || other.sexualOrientation == _this.sexualOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartBirthInfoResponse;
  return Object.hash(runtimeType,_this.date,_this.time,_this.place,_this.latitude,_this.longitude,_this.timezone,_this.gender,_this.sexualOrientation);
}

@override
String toString() {
  final _this = this as PartnerChartBirthInfoResponse;
  return 'PartnerChartBirthInfoResponse(date: ${_this.date}, time: ${_this.time}, place: ${_this.place}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, timezone: ${_this.timezone}, gender: ${_this.gender}, sexualOrientation: ${_this.sexualOrientation})';
}


}

/// @nodoc
abstract mixin class $PartnerChartBirthInfoResponseCopyWith<$Res>  {
  factory $PartnerChartBirthInfoResponseCopyWith(PartnerChartBirthInfoResponse value, $Res Function(PartnerChartBirthInfoResponse) _then) = _$PartnerChartBirthInfoResponseCopyWithImpl;
@useResult
$Res call({
 String? date, String? time, String? place, double? latitude, double? longitude, String? timezone, SynastryProfileGender? gender, SynastryProfileOrientation? sexualOrientation
});




}
/// @nodoc
class _$PartnerChartBirthInfoResponseCopyWithImpl<$Res>
    implements $PartnerChartBirthInfoResponseCopyWith<$Res> {
  _$PartnerChartBirthInfoResponseCopyWithImpl(this._self, this._then);

  final PartnerChartBirthInfoResponse _self;
  final $Res Function(PartnerChartBirthInfoResponse) _then;

/// Create a copy of PartnerChartBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? time = freezed,Object? place = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? timezone = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,}) {
  return _then(PartnerChartBirthInfoResponse(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartnerChartBirthInfoResponse].
extension PartnerChartBirthInfoResponsePatterns on PartnerChartBirthInfoResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartBirthInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartBirthInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartBirthInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? date,  String? time,  String? place,  double? latitude,  double? longitude,  String? timezone,  SynastryProfileGender? gender,  SynastryProfileOrientation? sexualOrientation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse() when $default != null:
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone,_that.gender,_that.sexualOrientation);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? date,  String? time,  String? place,  double? latitude,  double? longitude,  String? timezone,  SynastryProfileGender? gender,  SynastryProfileOrientation? sexualOrientation)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse():
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone,_that.gender,_that.sexualOrientation);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? date,  String? time,  String? place,  double? latitude,  double? longitude,  String? timezone,  SynastryProfileGender? gender,  SynastryProfileOrientation? sexualOrientation)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartBirthInfoResponse() when $default != null:
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone,_that.gender,_that.sexualOrientation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartBirthInfoResponse implements PartnerChartBirthInfoResponse {
  const _PartnerChartBirthInfoResponse({this.date, this.time, this.place, this.latitude, this.longitude, this.timezone, this.gender, this.sexualOrientation});
  factory _PartnerChartBirthInfoResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartBirthInfoResponseFromJson(json);

/// Birth date in `YYYY-MM-DD` format.
@override final  String? date;
/// Birth time in `HH:mm:ss` format.
@override final  String? time;
/// Birth place label used by the engine.
@override final  String? place;
/// Birth latitude in decimal degrees.
@override final  double? latitude;
/// Birth longitude in decimal degrees.
@override final  double? longitude;
/// IANA timezone at the birth place.
@override final  String? timezone;
/// Profile gender under the backend's `male`/`female`/`other` values.
@override final  SynastryProfileGender? gender;
/// Profile orientation when supplied by the backend.
@override final  SynastryProfileOrientation? sexualOrientation;

/// Create a copy of PartnerChartBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartBirthInfoResponseCopyWith<_PartnerChartBirthInfoResponse> get copyWith => __$PartnerChartBirthInfoResponseCopyWithImpl<_PartnerChartBirthInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartBirthInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartBirthInfoResponse&&(identical(other.date, date) || other.date == date)&&(identical(other.time, time) || other.time == time)&&(identical(other.place, place) || other.place == place)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,time,place,latitude,longitude,timezone,gender,sexualOrientation);
}

@override
String toString() {
    return 'PartnerChartBirthInfoResponse(date: $date, time: $time, place: $place, latitude: $latitude, longitude: $longitude, timezone: $timezone, gender: $gender, sexualOrientation: $sexualOrientation)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartBirthInfoResponseCopyWith<$Res> implements $PartnerChartBirthInfoResponseCopyWith<$Res> {
  factory _$PartnerChartBirthInfoResponseCopyWith(_PartnerChartBirthInfoResponse value, $Res Function(_PartnerChartBirthInfoResponse) _then) = __$PartnerChartBirthInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 String? date, String? time, String? place, double? latitude, double? longitude, String? timezone, SynastryProfileGender? gender, SynastryProfileOrientation? sexualOrientation
});




}
/// @nodoc
class __$PartnerChartBirthInfoResponseCopyWithImpl<$Res>
    implements _$PartnerChartBirthInfoResponseCopyWith<$Res> {
  __$PartnerChartBirthInfoResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartBirthInfoResponse _self;
  final $Res Function(_PartnerChartBirthInfoResponse) _then;

/// Create a copy of PartnerChartBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? time = freezed,Object? place = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? timezone = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,}) {
  return _then(_PartnerChartBirthInfoResponse(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,
  ));
}


}


/// @nodoc
mixin _$PartnerChartAspectResponse {

/// Planet producing the aspect; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get planet;/// Number of houses covered by the aspect.
 int? get houseCount;/// Provider-authored aspect strength label.
 String? get strength;
/// Create a copy of PartnerChartAspectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartAspectResponseCopyWith<PartnerChartAspectResponse> get copyWith => _$PartnerChartAspectResponseCopyWithImpl<PartnerChartAspectResponse>(this as PartnerChartAspectResponse, _$identity);

  /// Serializes this PartnerChartAspectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartAspectResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartAspectResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.houseCount, _this.houseCount) || other.houseCount == _this.houseCount)&&(identical(other.strength, _this.strength) || other.strength == _this.strength));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartAspectResponse;
  return Object.hash(runtimeType,_this.planet,_this.houseCount,_this.strength);
}

@override
String toString() {
  final _this = this as PartnerChartAspectResponse;
  return 'PartnerChartAspectResponse(planet: ${_this.planet}, houseCount: ${_this.houseCount}, strength: ${_this.strength})';
}


}

/// @nodoc
abstract mixin class $PartnerChartAspectResponseCopyWith<$Res>  {
  factory $PartnerChartAspectResponseCopyWith(PartnerChartAspectResponse value, $Res Function(PartnerChartAspectResponse) _then) = _$PartnerChartAspectResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet, int? houseCount, String? strength
});




}
/// @nodoc
class _$PartnerChartAspectResponseCopyWithImpl<$Res>
    implements $PartnerChartAspectResponseCopyWith<$Res> {
  _$PartnerChartAspectResponseCopyWithImpl(this._self, this._then);

  final PartnerChartAspectResponse _self;
  final $Res Function(PartnerChartAspectResponse) _then;

/// Create a copy of PartnerChartAspectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = freezed,Object? houseCount = freezed,Object? strength = freezed,}) {
  return _then(PartnerChartAspectResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,houseCount: freezed == houseCount ? _self.houseCount : houseCount // ignore: cast_nullable_to_non_nullable
as int?,strength: freezed == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartnerChartAspectResponse].
extension PartnerChartAspectResponsePatterns on PartnerChartAspectResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartAspectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartAspectResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartAspectResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartAspectResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartAspectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartAspectResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet,  int? houseCount,  String? strength)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartAspectResponse() when $default != null:
return $default(_that.planet,_that.houseCount,_that.strength);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet,  int? houseCount,  String? strength)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartAspectResponse():
return $default(_that.planet,_that.houseCount,_that.strength);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet,  int? houseCount,  String? strength)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartAspectResponse() when $default != null:
return $default(_that.planet,_that.houseCount,_that.strength);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartAspectResponse implements PartnerChartAspectResponse {
  const _PartnerChartAspectResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.planet, this.houseCount, this.strength});
  factory _PartnerChartAspectResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartAspectResponseFromJson(json);

/// Planet producing the aspect; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? planet;
/// Number of houses covered by the aspect.
@override final  int? houseCount;
/// Provider-authored aspect strength label.
@override final  String? strength;

/// Create a copy of PartnerChartAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartAspectResponseCopyWith<_PartnerChartAspectResponse> get copyWith => __$PartnerChartAspectResponseCopyWithImpl<_PartnerChartAspectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartAspectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartAspectResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.houseCount, houseCount) || other.houseCount == houseCount)&&(identical(other.strength, strength) || other.strength == strength));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,houseCount,strength);
}

@override
String toString() {
    return 'PartnerChartAspectResponse(planet: $planet, houseCount: $houseCount, strength: $strength)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartAspectResponseCopyWith<$Res> implements $PartnerChartAspectResponseCopyWith<$Res> {
  factory _$PartnerChartAspectResponseCopyWith(_PartnerChartAspectResponse value, $Res Function(_PartnerChartAspectResponse) _then) = __$PartnerChartAspectResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet, int? houseCount, String? strength
});




}
/// @nodoc
class __$PartnerChartAspectResponseCopyWithImpl<$Res>
    implements _$PartnerChartAspectResponseCopyWith<$Res> {
  __$PartnerChartAspectResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartAspectResponse _self;
  final $Res Function(_PartnerChartAspectResponse) _then;

/// Create a copy of PartnerChartAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = freezed,Object? houseCount = freezed,Object? strength = freezed,}) {
  return _then(_PartnerChartAspectResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,houseCount: freezed == houseCount ? _self.houseCount : houseCount // ignore: cast_nullable_to_non_nullable
as int?,strength: freezed == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$VedicPartnerChartPlanetResponse {

/// Planet name; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get planet;/// Zodiac sign occupied by the planet; unknown additive values map to
/// `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// Provider-formatted position in degrees.
 String? get degree;/// Retrograde (`R`) or direct (`D`) motion marker.
 PartnerChartPlanetMotion? get motion;/// Provider-formatted orbital speed.
 String? get speed;/// Provider-authored status label.
 String? get status;/// Provider-authored status category.
 String? get statusCategory;/// Whether the planet is combust.
 bool? get isCombust;/// Combustion subtype, or null when not combust.
 String? get combustType;/// Distance from the Sun in provider-defined units.
 double? get sunDistance;/// Sanskrit planet name.
 String? get sanskrit;/// Vedic lunar mansion name.
 String? get nakshatra;/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get nakshatraLord;/// Lunar-mansion quarter, normally 1–4.
 int? get pada;/// Provider-authored planetary state label.
 String? get avastha;/// Whether the planet is vargottama, when reported.
 bool? get isVargottama;
/// Create a copy of VedicPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VedicPartnerChartPlanetResponseCopyWith<VedicPartnerChartPlanetResponse> get copyWith => _$VedicPartnerChartPlanetResponseCopyWithImpl<VedicPartnerChartPlanetResponse>(this as VedicPartnerChartPlanetResponse, _$identity);

  /// Serializes this VedicPartnerChartPlanetResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VedicPartnerChartPlanetResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VedicPartnerChartPlanetResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.degree, _this.degree) || other.degree == _this.degree)&&(identical(other.motion, _this.motion) || other.motion == _this.motion)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusCategory, _this.statusCategory) || other.statusCategory == _this.statusCategory)&&(identical(other.isCombust, _this.isCombust) || other.isCombust == _this.isCombust)&&(identical(other.combustType, _this.combustType) || other.combustType == _this.combustType)&&(identical(other.sunDistance, _this.sunDistance) || other.sunDistance == _this.sunDistance)&&(identical(other.sanskrit, _this.sanskrit) || other.sanskrit == _this.sanskrit)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.nakshatraLord, _this.nakshatraLord) || other.nakshatraLord == _this.nakshatraLord)&&(identical(other.pada, _this.pada) || other.pada == _this.pada)&&(identical(other.avastha, _this.avastha) || other.avastha == _this.avastha)&&(identical(other.isVargottama, _this.isVargottama) || other.isVargottama == _this.isVargottama));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VedicPartnerChartPlanetResponse;
  return Object.hash(runtimeType,_this.planet,_this.sign,_this.degree,_this.motion,_this.speed,_this.status,_this.statusCategory,_this.isCombust,_this.combustType,_this.sunDistance,_this.sanskrit,_this.nakshatra,_this.nakshatraLord,_this.pada,_this.avastha,_this.isVargottama);
}

@override
String toString() {
  final _this = this as VedicPartnerChartPlanetResponse;
  return 'VedicPartnerChartPlanetResponse(planet: ${_this.planet}, sign: ${_this.sign}, degree: ${_this.degree}, motion: ${_this.motion}, speed: ${_this.speed}, status: ${_this.status}, statusCategory: ${_this.statusCategory}, isCombust: ${_this.isCombust}, combustType: ${_this.combustType}, sunDistance: ${_this.sunDistance}, sanskrit: ${_this.sanskrit}, nakshatra: ${_this.nakshatra}, nakshatraLord: ${_this.nakshatraLord}, pada: ${_this.pada}, avastha: ${_this.avastha}, isVargottama: ${_this.isVargottama})';
}


}

/// @nodoc
abstract mixin class $VedicPartnerChartPlanetResponseCopyWith<$Res>  {
  factory $VedicPartnerChartPlanetResponseCopyWith(VedicPartnerChartPlanetResponse value, $Res Function(VedicPartnerChartPlanetResponse) _then) = _$VedicPartnerChartPlanetResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? degree, PartnerChartPlanetMotion? motion, String? speed, String? status, String? statusCategory, bool? isCombust, String? combustType, double? sunDistance, String? sanskrit, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada, String? avastha, bool? isVargottama
});




}
/// @nodoc
class _$VedicPartnerChartPlanetResponseCopyWithImpl<$Res>
    implements $VedicPartnerChartPlanetResponseCopyWith<$Res> {
  _$VedicPartnerChartPlanetResponseCopyWithImpl(this._self, this._then);

  final VedicPartnerChartPlanetResponse _self;
  final $Res Function(VedicPartnerChartPlanetResponse) _then;

/// Create a copy of VedicPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? motion = freezed,Object? speed = freezed,Object? status = freezed,Object? statusCategory = freezed,Object? isCombust = freezed,Object? combustType = freezed,Object? sunDistance = freezed,Object? sanskrit = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,Object? avastha = freezed,Object? isVargottama = freezed,}) {
  return _then(VedicPartnerChartPlanetResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,motion: freezed == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetMotion?,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,statusCategory: freezed == statusCategory ? _self.statusCategory : statusCategory // ignore: cast_nullable_to_non_nullable
as String?,isCombust: freezed == isCombust ? _self.isCombust : isCombust // ignore: cast_nullable_to_non_nullable
as bool?,combustType: freezed == combustType ? _self.combustType : combustType // ignore: cast_nullable_to_non_nullable
as String?,sunDistance: freezed == sunDistance ? _self.sunDistance : sunDistance // ignore: cast_nullable_to_non_nullable
as double?,sanskrit: freezed == sanskrit ? _self.sanskrit : sanskrit // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,avastha: freezed == avastha ? _self.avastha : avastha // ignore: cast_nullable_to_non_nullable
as String?,isVargottama: freezed == isVargottama ? _self.isVargottama : isVargottama // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [VedicPartnerChartPlanetResponse].
extension VedicPartnerChartPlanetResponsePatterns on VedicPartnerChartPlanetResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VedicPartnerChartPlanetResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VedicPartnerChartPlanetResponse value)  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VedicPartnerChartPlanetResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? sanskrit,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? avastha,  bool? isVargottama)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.sanskrit,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.avastha,_that.isVargottama);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? sanskrit,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? avastha,  bool? isVargottama)  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse():
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.sanskrit,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.avastha,_that.isVargottama);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? sanskrit,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? avastha,  bool? isVargottama)?  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartPlanetResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.sanskrit,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.avastha,_that.isVargottama);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VedicPartnerChartPlanetResponse implements VedicPartnerChartPlanetResponse {
  const _VedicPartnerChartPlanetResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, this.degree, this.motion, this.speed, this.status, this.statusCategory, this.isCombust, this.combustType, this.sunDistance, this.sanskrit, this.nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.nakshatraLord, this.pada, this.avastha, this.isVargottama});
  factory _VedicPartnerChartPlanetResponse.fromJson(Map<String, dynamic> json) => _$VedicPartnerChartPlanetResponseFromJson(json);

/// Planet name; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? planet;
/// Zodiac sign occupied by the planet; unknown additive values map to
/// `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// Provider-formatted position in degrees.
@override final  String? degree;
/// Retrograde (`R`) or direct (`D`) motion marker.
@override final  PartnerChartPlanetMotion? motion;
/// Provider-formatted orbital speed.
@override final  String? speed;
/// Provider-authored status label.
@override final  String? status;
/// Provider-authored status category.
@override final  String? statusCategory;
/// Whether the planet is combust.
@override final  bool? isCombust;
/// Combustion subtype, or null when not combust.
@override final  String? combustType;
/// Distance from the Sun in provider-defined units.
@override final  double? sunDistance;
/// Sanskrit planet name.
@override final  String? sanskrit;
/// Vedic lunar mansion name.
@override final  String? nakshatra;
/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? nakshatraLord;
/// Lunar-mansion quarter, normally 1–4.
@override final  int? pada;
/// Provider-authored planetary state label.
@override final  String? avastha;
/// Whether the planet is vargottama, when reported.
@override final  bool? isVargottama;

/// Create a copy of VedicPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VedicPartnerChartPlanetResponseCopyWith<_VedicPartnerChartPlanetResponse> get copyWith => __$VedicPartnerChartPlanetResponseCopyWithImpl<_VedicPartnerChartPlanetResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VedicPartnerChartPlanetResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VedicPartnerChartPlanetResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.motion, motion) || other.motion == motion)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusCategory, statusCategory) || other.statusCategory == statusCategory)&&(identical(other.isCombust, isCombust) || other.isCombust == isCombust)&&(identical(other.combustType, combustType) || other.combustType == combustType)&&(identical(other.sunDistance, sunDistance) || other.sunDistance == sunDistance)&&(identical(other.sanskrit, sanskrit) || other.sanskrit == sanskrit)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.nakshatraLord, nakshatraLord) || other.nakshatraLord == nakshatraLord)&&(identical(other.pada, pada) || other.pada == pada)&&(identical(other.avastha, avastha) || other.avastha == avastha)&&(identical(other.isVargottama, isVargottama) || other.isVargottama == isVargottama));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,sign,degree,motion,speed,status,statusCategory,isCombust,combustType,sunDistance,sanskrit,nakshatra,nakshatraLord,pada,avastha,isVargottama);
}

@override
String toString() {
    return 'VedicPartnerChartPlanetResponse(planet: $planet, sign: $sign, degree: $degree, motion: $motion, speed: $speed, status: $status, statusCategory: $statusCategory, isCombust: $isCombust, combustType: $combustType, sunDistance: $sunDistance, sanskrit: $sanskrit, nakshatra: $nakshatra, nakshatraLord: $nakshatraLord, pada: $pada, avastha: $avastha, isVargottama: $isVargottama)';
}


}

/// @nodoc
abstract mixin class _$VedicPartnerChartPlanetResponseCopyWith<$Res> implements $VedicPartnerChartPlanetResponseCopyWith<$Res> {
  factory _$VedicPartnerChartPlanetResponseCopyWith(_VedicPartnerChartPlanetResponse value, $Res Function(_VedicPartnerChartPlanetResponse) _then) = __$VedicPartnerChartPlanetResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? degree, PartnerChartPlanetMotion? motion, String? speed, String? status, String? statusCategory, bool? isCombust, String? combustType, double? sunDistance, String? sanskrit, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada, String? avastha, bool? isVargottama
});




}
/// @nodoc
class __$VedicPartnerChartPlanetResponseCopyWithImpl<$Res>
    implements _$VedicPartnerChartPlanetResponseCopyWith<$Res> {
  __$VedicPartnerChartPlanetResponseCopyWithImpl(this._self, this._then);

  final _VedicPartnerChartPlanetResponse _self;
  final $Res Function(_VedicPartnerChartPlanetResponse) _then;

/// Create a copy of VedicPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? motion = freezed,Object? speed = freezed,Object? status = freezed,Object? statusCategory = freezed,Object? isCombust = freezed,Object? combustType = freezed,Object? sunDistance = freezed,Object? sanskrit = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,Object? avastha = freezed,Object? isVargottama = freezed,}) {
  return _then(_VedicPartnerChartPlanetResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,motion: freezed == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetMotion?,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,statusCategory: freezed == statusCategory ? _self.statusCategory : statusCategory // ignore: cast_nullable_to_non_nullable
as String?,isCombust: freezed == isCombust ? _self.isCombust : isCombust // ignore: cast_nullable_to_non_nullable
as bool?,combustType: freezed == combustType ? _self.combustType : combustType // ignore: cast_nullable_to_non_nullable
as String?,sunDistance: freezed == sunDistance ? _self.sunDistance : sunDistance // ignore: cast_nullable_to_non_nullable
as double?,sanskrit: freezed == sanskrit ? _self.sanskrit : sanskrit // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,avastha: freezed == avastha ? _self.avastha : avastha // ignore: cast_nullable_to_non_nullable
as String?,isVargottama: freezed == isVargottama ? _self.isVargottama : isVargottama // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$WesternPartnerChartPlanetResponse {

/// Planet name; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get planet;/// Zodiac sign occupied by the planet; unknown additive values map to
/// `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// Provider-formatted position in degrees.
 String? get degree;/// Retrograde (`R`) or direct (`D`) motion marker.
 PartnerChartPlanetMotion? get motion;/// Provider-formatted orbital speed.
 String? get speed;/// Provider-authored status label.
 String? get status;/// Provider-authored status category.
 String? get statusCategory;/// Whether the planet is combust.
 bool? get isCombust;/// Combustion subtype, or null when not combust.
 String? get combustType;/// Distance from the Sun in provider-defined units.
 double? get sunDistance;/// Western lunar mansion name.
 String? get lunarMansion;/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get mansionLord;/// Lunar-mansion quarter, normally 1–4.
 int? get mansionQuarter;/// Provider-authored maturity state label.
 String? get maturityStage;/// Whether the engine considers this chart internally consistent.
 bool? get isChartConsistent;
/// Create a copy of WesternPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WesternPartnerChartPlanetResponseCopyWith<WesternPartnerChartPlanetResponse> get copyWith => _$WesternPartnerChartPlanetResponseCopyWithImpl<WesternPartnerChartPlanetResponse>(this as WesternPartnerChartPlanetResponse, _$identity);

  /// Serializes this WesternPartnerChartPlanetResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WesternPartnerChartPlanetResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WesternPartnerChartPlanetResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.degree, _this.degree) || other.degree == _this.degree)&&(identical(other.motion, _this.motion) || other.motion == _this.motion)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusCategory, _this.statusCategory) || other.statusCategory == _this.statusCategory)&&(identical(other.isCombust, _this.isCombust) || other.isCombust == _this.isCombust)&&(identical(other.combustType, _this.combustType) || other.combustType == _this.combustType)&&(identical(other.sunDistance, _this.sunDistance) || other.sunDistance == _this.sunDistance)&&(identical(other.lunarMansion, _this.lunarMansion) || other.lunarMansion == _this.lunarMansion)&&(identical(other.mansionLord, _this.mansionLord) || other.mansionLord == _this.mansionLord)&&(identical(other.mansionQuarter, _this.mansionQuarter) || other.mansionQuarter == _this.mansionQuarter)&&(identical(other.maturityStage, _this.maturityStage) || other.maturityStage == _this.maturityStage)&&(identical(other.isChartConsistent, _this.isChartConsistent) || other.isChartConsistent == _this.isChartConsistent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WesternPartnerChartPlanetResponse;
  return Object.hash(runtimeType,_this.planet,_this.sign,_this.degree,_this.motion,_this.speed,_this.status,_this.statusCategory,_this.isCombust,_this.combustType,_this.sunDistance,_this.lunarMansion,_this.mansionLord,_this.mansionQuarter,_this.maturityStage,_this.isChartConsistent);
}

@override
String toString() {
  final _this = this as WesternPartnerChartPlanetResponse;
  return 'WesternPartnerChartPlanetResponse(planet: ${_this.planet}, sign: ${_this.sign}, degree: ${_this.degree}, motion: ${_this.motion}, speed: ${_this.speed}, status: ${_this.status}, statusCategory: ${_this.statusCategory}, isCombust: ${_this.isCombust}, combustType: ${_this.combustType}, sunDistance: ${_this.sunDistance}, lunarMansion: ${_this.lunarMansion}, mansionLord: ${_this.mansionLord}, mansionQuarter: ${_this.mansionQuarter}, maturityStage: ${_this.maturityStage}, isChartConsistent: ${_this.isChartConsistent})';
}


}

/// @nodoc
abstract mixin class $WesternPartnerChartPlanetResponseCopyWith<$Res>  {
  factory $WesternPartnerChartPlanetResponseCopyWith(WesternPartnerChartPlanetResponse value, $Res Function(WesternPartnerChartPlanetResponse) _then) = _$WesternPartnerChartPlanetResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? degree, PartnerChartPlanetMotion? motion, String? speed, String? status, String? statusCategory, bool? isCombust, String? combustType, double? sunDistance, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter, String? maturityStage, bool? isChartConsistent
});




}
/// @nodoc
class _$WesternPartnerChartPlanetResponseCopyWithImpl<$Res>
    implements $WesternPartnerChartPlanetResponseCopyWith<$Res> {
  _$WesternPartnerChartPlanetResponseCopyWithImpl(this._self, this._then);

  final WesternPartnerChartPlanetResponse _self;
  final $Res Function(WesternPartnerChartPlanetResponse) _then;

/// Create a copy of WesternPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? motion = freezed,Object? speed = freezed,Object? status = freezed,Object? statusCategory = freezed,Object? isCombust = freezed,Object? combustType = freezed,Object? sunDistance = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,Object? maturityStage = freezed,Object? isChartConsistent = freezed,}) {
  return _then(WesternPartnerChartPlanetResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,motion: freezed == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetMotion?,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,statusCategory: freezed == statusCategory ? _self.statusCategory : statusCategory // ignore: cast_nullable_to_non_nullable
as String?,isCombust: freezed == isCombust ? _self.isCombust : isCombust // ignore: cast_nullable_to_non_nullable
as bool?,combustType: freezed == combustType ? _self.combustType : combustType // ignore: cast_nullable_to_non_nullable
as String?,sunDistance: freezed == sunDistance ? _self.sunDistance : sunDistance // ignore: cast_nullable_to_non_nullable
as double?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,maturityStage: freezed == maturityStage ? _self.maturityStage : maturityStage // ignore: cast_nullable_to_non_nullable
as String?,isChartConsistent: freezed == isChartConsistent ? _self.isChartConsistent : isChartConsistent // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [WesternPartnerChartPlanetResponse].
extension WesternPartnerChartPlanetResponsePatterns on WesternPartnerChartPlanetResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WesternPartnerChartPlanetResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WesternPartnerChartPlanetResponse value)  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WesternPartnerChartPlanetResponse value)?  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? maturityStage,  bool? isChartConsistent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.maturityStage,_that.isChartConsistent);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? maturityStage,  bool? isChartConsistent)  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse():
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.maturityStage,_that.isChartConsistent);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? degree,  PartnerChartPlanetMotion? motion,  String? speed,  String? status,  String? statusCategory,  bool? isCombust,  String? combustType,  double? sunDistance,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? maturityStage,  bool? isChartConsistent)?  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartPlanetResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.motion,_that.speed,_that.status,_that.statusCategory,_that.isCombust,_that.combustType,_that.sunDistance,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.maturityStage,_that.isChartConsistent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WesternPartnerChartPlanetResponse implements WesternPartnerChartPlanetResponse {
  const _WesternPartnerChartPlanetResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, this.degree, this.motion, this.speed, this.status, this.statusCategory, this.isCombust, this.combustType, this.sunDistance, this.lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.mansionLord, this.mansionQuarter, this.maturityStage, this.isChartConsistent});
  factory _WesternPartnerChartPlanetResponse.fromJson(Map<String, dynamic> json) => _$WesternPartnerChartPlanetResponseFromJson(json);

/// Planet name; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? planet;
/// Zodiac sign occupied by the planet; unknown additive values map to
/// `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// Provider-formatted position in degrees.
@override final  String? degree;
/// Retrograde (`R`) or direct (`D`) motion marker.
@override final  PartnerChartPlanetMotion? motion;
/// Provider-formatted orbital speed.
@override final  String? speed;
/// Provider-authored status label.
@override final  String? status;
/// Provider-authored status category.
@override final  String? statusCategory;
/// Whether the planet is combust.
@override final  bool? isCombust;
/// Combustion subtype, or null when not combust.
@override final  String? combustType;
/// Distance from the Sun in provider-defined units.
@override final  double? sunDistance;
/// Western lunar mansion name.
@override final  String? lunarMansion;
/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? mansionLord;
/// Lunar-mansion quarter, normally 1–4.
@override final  int? mansionQuarter;
/// Provider-authored maturity state label.
@override final  String? maturityStage;
/// Whether the engine considers this chart internally consistent.
@override final  bool? isChartConsistent;

/// Create a copy of WesternPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WesternPartnerChartPlanetResponseCopyWith<_WesternPartnerChartPlanetResponse> get copyWith => __$WesternPartnerChartPlanetResponseCopyWithImpl<_WesternPartnerChartPlanetResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WesternPartnerChartPlanetResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WesternPartnerChartPlanetResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.motion, motion) || other.motion == motion)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusCategory, statusCategory) || other.statusCategory == statusCategory)&&(identical(other.isCombust, isCombust) || other.isCombust == isCombust)&&(identical(other.combustType, combustType) || other.combustType == combustType)&&(identical(other.sunDistance, sunDistance) || other.sunDistance == sunDistance)&&(identical(other.lunarMansion, lunarMansion) || other.lunarMansion == lunarMansion)&&(identical(other.mansionLord, mansionLord) || other.mansionLord == mansionLord)&&(identical(other.mansionQuarter, mansionQuarter) || other.mansionQuarter == mansionQuarter)&&(identical(other.maturityStage, maturityStage) || other.maturityStage == maturityStage)&&(identical(other.isChartConsistent, isChartConsistent) || other.isChartConsistent == isChartConsistent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,sign,degree,motion,speed,status,statusCategory,isCombust,combustType,sunDistance,lunarMansion,mansionLord,mansionQuarter,maturityStage,isChartConsistent);
}

@override
String toString() {
    return 'WesternPartnerChartPlanetResponse(planet: $planet, sign: $sign, degree: $degree, motion: $motion, speed: $speed, status: $status, statusCategory: $statusCategory, isCombust: $isCombust, combustType: $combustType, sunDistance: $sunDistance, lunarMansion: $lunarMansion, mansionLord: $mansionLord, mansionQuarter: $mansionQuarter, maturityStage: $maturityStage, isChartConsistent: $isChartConsistent)';
}


}

/// @nodoc
abstract mixin class _$WesternPartnerChartPlanetResponseCopyWith<$Res> implements $WesternPartnerChartPlanetResponseCopyWith<$Res> {
  factory _$WesternPartnerChartPlanetResponseCopyWith(_WesternPartnerChartPlanetResponse value, $Res Function(_WesternPartnerChartPlanetResponse) _then) = __$WesternPartnerChartPlanetResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? degree, PartnerChartPlanetMotion? motion, String? speed, String? status, String? statusCategory, bool? isCombust, String? combustType, double? sunDistance, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter, String? maturityStage, bool? isChartConsistent
});




}
/// @nodoc
class __$WesternPartnerChartPlanetResponseCopyWithImpl<$Res>
    implements _$WesternPartnerChartPlanetResponseCopyWith<$Res> {
  __$WesternPartnerChartPlanetResponseCopyWithImpl(this._self, this._then);

  final _WesternPartnerChartPlanetResponse _self;
  final $Res Function(_WesternPartnerChartPlanetResponse) _then;

/// Create a copy of WesternPartnerChartPlanetResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? motion = freezed,Object? speed = freezed,Object? status = freezed,Object? statusCategory = freezed,Object? isCombust = freezed,Object? combustType = freezed,Object? sunDistance = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,Object? maturityStage = freezed,Object? isChartConsistent = freezed,}) {
  return _then(_WesternPartnerChartPlanetResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,motion: freezed == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetMotion?,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,statusCategory: freezed == statusCategory ? _self.statusCategory : statusCategory // ignore: cast_nullable_to_non_nullable
as String?,isCombust: freezed == isCombust ? _self.isCombust : isCombust // ignore: cast_nullable_to_non_nullable
as bool?,combustType: freezed == combustType ? _self.combustType : combustType // ignore: cast_nullable_to_non_nullable
as String?,sunDistance: freezed == sunDistance ? _self.sunDistance : sunDistance // ignore: cast_nullable_to_non_nullable
as double?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,maturityStage: freezed == maturityStage ? _self.maturityStage : maturityStage // ignore: cast_nullable_to_non_nullable
as String?,isChartConsistent: freezed == isChartConsistent ? _self.isChartConsistent : isChartConsistent // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$VedicPartnerChartAscendantResponse {

/// Ascendant degree in provider format.
 String? get degree;/// Ascendant zodiac sign; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// Ascendant lunar mansion.
 String? get nakshatra;/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get nakshatraLord;/// Lunar-mansion quarter, normally 1–4.
 int? get pada;
/// Create a copy of VedicPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VedicPartnerChartAscendantResponseCopyWith<VedicPartnerChartAscendantResponse> get copyWith => _$VedicPartnerChartAscendantResponseCopyWithImpl<VedicPartnerChartAscendantResponse>(this as VedicPartnerChartAscendantResponse, _$identity);

  /// Serializes this VedicPartnerChartAscendantResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VedicPartnerChartAscendantResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VedicPartnerChartAscendantResponse&&(identical(other.degree, _this.degree) || other.degree == _this.degree)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.nakshatraLord, _this.nakshatraLord) || other.nakshatraLord == _this.nakshatraLord)&&(identical(other.pada, _this.pada) || other.pada == _this.pada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VedicPartnerChartAscendantResponse;
  return Object.hash(runtimeType,_this.degree,_this.sign,_this.nakshatra,_this.nakshatraLord,_this.pada);
}

@override
String toString() {
  final _this = this as VedicPartnerChartAscendantResponse;
  return 'VedicPartnerChartAscendantResponse(degree: ${_this.degree}, sign: ${_this.sign}, nakshatra: ${_this.nakshatra}, nakshatraLord: ${_this.nakshatraLord}, pada: ${_this.pada})';
}


}

/// @nodoc
abstract mixin class $VedicPartnerChartAscendantResponseCopyWith<$Res>  {
  factory $VedicPartnerChartAscendantResponseCopyWith(VedicPartnerChartAscendantResponse value, $Res Function(VedicPartnerChartAscendantResponse) _then) = _$VedicPartnerChartAscendantResponseCopyWithImpl;
@useResult
$Res call({
 String? degree,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada
});




}
/// @nodoc
class _$VedicPartnerChartAscendantResponseCopyWithImpl<$Res>
    implements $VedicPartnerChartAscendantResponseCopyWith<$Res> {
  _$VedicPartnerChartAscendantResponseCopyWithImpl(this._self, this._then);

  final VedicPartnerChartAscendantResponse _self;
  final $Res Function(VedicPartnerChartAscendantResponse) _then;

/// Create a copy of VedicPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? degree = freezed,Object? sign = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,}) {
  return _then(VedicPartnerChartAscendantResponse(
degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VedicPartnerChartAscendantResponse].
extension VedicPartnerChartAscendantResponsePatterns on VedicPartnerChartAscendantResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VedicPartnerChartAscendantResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VedicPartnerChartAscendantResponse value)  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VedicPartnerChartAscendantResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse() when $default != null:
return $default(_that.degree,_that.sign,_that.nakshatra,_that.nakshatraLord,_that.pada);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada)  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse():
return $default(_that.degree,_that.sign,_that.nakshatra,_that.nakshatraLord,_that.pada);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada)?  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartAscendantResponse() when $default != null:
return $default(_that.degree,_that.sign,_that.nakshatra,_that.nakshatraLord,_that.pada);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VedicPartnerChartAscendantResponse implements VedicPartnerChartAscendantResponse {
  const _VedicPartnerChartAscendantResponse({this.degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, this.nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.nakshatraLord, this.pada});
  factory _VedicPartnerChartAscendantResponse.fromJson(Map<String, dynamic> json) => _$VedicPartnerChartAscendantResponseFromJson(json);

/// Ascendant degree in provider format.
@override final  String? degree;
/// Ascendant zodiac sign; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// Ascendant lunar mansion.
@override final  String? nakshatra;
/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? nakshatraLord;
/// Lunar-mansion quarter, normally 1–4.
@override final  int? pada;

/// Create a copy of VedicPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VedicPartnerChartAscendantResponseCopyWith<_VedicPartnerChartAscendantResponse> get copyWith => __$VedicPartnerChartAscendantResponseCopyWithImpl<_VedicPartnerChartAscendantResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VedicPartnerChartAscendantResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VedicPartnerChartAscendantResponse&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.nakshatraLord, nakshatraLord) || other.nakshatraLord == nakshatraLord)&&(identical(other.pada, pada) || other.pada == pada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,degree,sign,nakshatra,nakshatraLord,pada);
}

@override
String toString() {
    return 'VedicPartnerChartAscendantResponse(degree: $degree, sign: $sign, nakshatra: $nakshatra, nakshatraLord: $nakshatraLord, pada: $pada)';
}


}

/// @nodoc
abstract mixin class _$VedicPartnerChartAscendantResponseCopyWith<$Res> implements $VedicPartnerChartAscendantResponseCopyWith<$Res> {
  factory _$VedicPartnerChartAscendantResponseCopyWith(_VedicPartnerChartAscendantResponse value, $Res Function(_VedicPartnerChartAscendantResponse) _then) = __$VedicPartnerChartAscendantResponseCopyWithImpl;
@override @useResult
$Res call({
 String? degree,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada
});




}
/// @nodoc
class __$VedicPartnerChartAscendantResponseCopyWithImpl<$Res>
    implements _$VedicPartnerChartAscendantResponseCopyWith<$Res> {
  __$VedicPartnerChartAscendantResponseCopyWithImpl(this._self, this._then);

  final _VedicPartnerChartAscendantResponse _self;
  final $Res Function(_VedicPartnerChartAscendantResponse) _then;

/// Create a copy of VedicPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? degree = freezed,Object? sign = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,}) {
  return _then(_VedicPartnerChartAscendantResponse(
degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$WesternPartnerChartAscendantResponse {

/// Ascendant degree in provider format.
 String? get degree;/// Ascendant zodiac sign; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// Ascendant lunar mansion.
 String? get lunarMansion;/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get mansionLord;/// Lunar-mansion quarter, normally 1–4.
 int? get mansionQuarter;
/// Create a copy of WesternPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WesternPartnerChartAscendantResponseCopyWith<WesternPartnerChartAscendantResponse> get copyWith => _$WesternPartnerChartAscendantResponseCopyWithImpl<WesternPartnerChartAscendantResponse>(this as WesternPartnerChartAscendantResponse, _$identity);

  /// Serializes this WesternPartnerChartAscendantResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WesternPartnerChartAscendantResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WesternPartnerChartAscendantResponse&&(identical(other.degree, _this.degree) || other.degree == _this.degree)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.lunarMansion, _this.lunarMansion) || other.lunarMansion == _this.lunarMansion)&&(identical(other.mansionLord, _this.mansionLord) || other.mansionLord == _this.mansionLord)&&(identical(other.mansionQuarter, _this.mansionQuarter) || other.mansionQuarter == _this.mansionQuarter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WesternPartnerChartAscendantResponse;
  return Object.hash(runtimeType,_this.degree,_this.sign,_this.lunarMansion,_this.mansionLord,_this.mansionQuarter);
}

@override
String toString() {
  final _this = this as WesternPartnerChartAscendantResponse;
  return 'WesternPartnerChartAscendantResponse(degree: ${_this.degree}, sign: ${_this.sign}, lunarMansion: ${_this.lunarMansion}, mansionLord: ${_this.mansionLord}, mansionQuarter: ${_this.mansionQuarter})';
}


}

/// @nodoc
abstract mixin class $WesternPartnerChartAscendantResponseCopyWith<$Res>  {
  factory $WesternPartnerChartAscendantResponseCopyWith(WesternPartnerChartAscendantResponse value, $Res Function(WesternPartnerChartAscendantResponse) _then) = _$WesternPartnerChartAscendantResponseCopyWithImpl;
@useResult
$Res call({
 String? degree,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter
});




}
/// @nodoc
class _$WesternPartnerChartAscendantResponseCopyWithImpl<$Res>
    implements $WesternPartnerChartAscendantResponseCopyWith<$Res> {
  _$WesternPartnerChartAscendantResponseCopyWithImpl(this._self, this._then);

  final WesternPartnerChartAscendantResponse _self;
  final $Res Function(WesternPartnerChartAscendantResponse) _then;

/// Create a copy of WesternPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? degree = freezed,Object? sign = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,}) {
  return _then(WesternPartnerChartAscendantResponse(
degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WesternPartnerChartAscendantResponse].
extension WesternPartnerChartAscendantResponsePatterns on WesternPartnerChartAscendantResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WesternPartnerChartAscendantResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WesternPartnerChartAscendantResponse value)  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WesternPartnerChartAscendantResponse value)?  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse() when $default != null:
return $default(_that.degree,_that.sign,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter)  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse():
return $default(_that.degree,_that.sign,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter)?  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartAscendantResponse() when $default != null:
return $default(_that.degree,_that.sign,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WesternPartnerChartAscendantResponse implements WesternPartnerChartAscendantResponse {
  const _WesternPartnerChartAscendantResponse({this.degree, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, this.lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.mansionLord, this.mansionQuarter});
  factory _WesternPartnerChartAscendantResponse.fromJson(Map<String, dynamic> json) => _$WesternPartnerChartAscendantResponseFromJson(json);

/// Ascendant degree in provider format.
@override final  String? degree;
/// Ascendant zodiac sign; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// Ascendant lunar mansion.
@override final  String? lunarMansion;
/// Lunar-mansion ruler; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? mansionLord;
/// Lunar-mansion quarter, normally 1–4.
@override final  int? mansionQuarter;

/// Create a copy of WesternPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WesternPartnerChartAscendantResponseCopyWith<_WesternPartnerChartAscendantResponse> get copyWith => __$WesternPartnerChartAscendantResponseCopyWithImpl<_WesternPartnerChartAscendantResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WesternPartnerChartAscendantResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WesternPartnerChartAscendantResponse&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.lunarMansion, lunarMansion) || other.lunarMansion == lunarMansion)&&(identical(other.mansionLord, mansionLord) || other.mansionLord == mansionLord)&&(identical(other.mansionQuarter, mansionQuarter) || other.mansionQuarter == mansionQuarter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,degree,sign,lunarMansion,mansionLord,mansionQuarter);
}

@override
String toString() {
    return 'WesternPartnerChartAscendantResponse(degree: $degree, sign: $sign, lunarMansion: $lunarMansion, mansionLord: $mansionLord, mansionQuarter: $mansionQuarter)';
}


}

/// @nodoc
abstract mixin class _$WesternPartnerChartAscendantResponseCopyWith<$Res> implements $WesternPartnerChartAscendantResponseCopyWith<$Res> {
  factory _$WesternPartnerChartAscendantResponseCopyWith(_WesternPartnerChartAscendantResponse value, $Res Function(_WesternPartnerChartAscendantResponse) _then) = __$WesternPartnerChartAscendantResponseCopyWithImpl;
@override @useResult
$Res call({
 String? degree,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter
});




}
/// @nodoc
class __$WesternPartnerChartAscendantResponseCopyWithImpl<$Res>
    implements _$WesternPartnerChartAscendantResponseCopyWith<$Res> {
  __$WesternPartnerChartAscendantResponseCopyWithImpl(this._self, this._then);

  final _WesternPartnerChartAscendantResponse _self;
  final $Res Function(_WesternPartnerChartAscendantResponse) _then;

/// Create a copy of WesternPartnerChartAscendantResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? degree = freezed,Object? sign = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,}) {
  return _then(_WesternPartnerChartAscendantResponse(
degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$VedicPartnerChartHouseResponse {

/// House number, normally 1–12.
 int? get house;/// Sanskrit house name.
 String? get sanskrit;/// Provider-authored house meaning.
 String? get meaning;/// Zodiac sign on the house; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// House lord; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get houseLord;/// Planets placed in this house.
 List<VedicPartnerChartPlanetResponse>? get planets;/// Aspects affecting this house.
 List<PartnerChartAspectResponse>? get aspectedBy;/// Provider's optional house-level ascendant label.
 String? get ascendant;/// Optional house-level ascendant sign.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get ascendantSign;/// Optional house-level ascendant lunar mansion.
 String? get ascendantNakshatra;/// Optional house-level mansion ruler; unknown values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get ascendantNakshatraLord;/// Optional house-level lunar-mansion quarter.
 int? get ascendantPada;
/// Create a copy of VedicPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VedicPartnerChartHouseResponseCopyWith<VedicPartnerChartHouseResponse> get copyWith => _$VedicPartnerChartHouseResponseCopyWithImpl<VedicPartnerChartHouseResponse>(this as VedicPartnerChartHouseResponse, _$identity);

  /// Serializes this VedicPartnerChartHouseResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VedicPartnerChartHouseResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VedicPartnerChartHouseResponse&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.sanskrit, _this.sanskrit) || other.sanskrit == _this.sanskrit)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.houseLord, _this.houseLord) || other.houseLord == _this.houseLord)&&const DeepCollectionEquality().equals(other.planets, _this.planets)&&const DeepCollectionEquality().equals(other.aspectedBy, _this.aspectedBy)&&(identical(other.ascendant, _this.ascendant) || other.ascendant == _this.ascendant)&&(identical(other.ascendantSign, _this.ascendantSign) || other.ascendantSign == _this.ascendantSign)&&(identical(other.ascendantNakshatra, _this.ascendantNakshatra) || other.ascendantNakshatra == _this.ascendantNakshatra)&&(identical(other.ascendantNakshatraLord, _this.ascendantNakshatraLord) || other.ascendantNakshatraLord == _this.ascendantNakshatraLord)&&(identical(other.ascendantPada, _this.ascendantPada) || other.ascendantPada == _this.ascendantPada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VedicPartnerChartHouseResponse;
  return Object.hash(runtimeType,_this.house,_this.sanskrit,_this.meaning,_this.sign,_this.houseLord,const DeepCollectionEquality().hash(_this.planets),const DeepCollectionEquality().hash(_this.aspectedBy),_this.ascendant,_this.ascendantSign,_this.ascendantNakshatra,_this.ascendantNakshatraLord,_this.ascendantPada);
}

@override
String toString() {
  final _this = this as VedicPartnerChartHouseResponse;
  return 'VedicPartnerChartHouseResponse(house: ${_this.house}, sanskrit: ${_this.sanskrit}, meaning: ${_this.meaning}, sign: ${_this.sign}, houseLord: ${_this.houseLord}, planets: ${_this.planets}, aspectedBy: ${_this.aspectedBy}, ascendant: ${_this.ascendant}, ascendantSign: ${_this.ascendantSign}, ascendantNakshatra: ${_this.ascendantNakshatra}, ascendantNakshatraLord: ${_this.ascendantNakshatraLord}, ascendantPada: ${_this.ascendantPada})';
}


}

/// @nodoc
abstract mixin class $VedicPartnerChartHouseResponseCopyWith<$Res>  {
  factory $VedicPartnerChartHouseResponseCopyWith(VedicPartnerChartHouseResponse value, $Res Function(VedicPartnerChartHouseResponse) _then) = _$VedicPartnerChartHouseResponseCopyWithImpl;
@useResult
$Res call({
 int? house, String? sanskrit, String? meaning,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? houseLord, List<VedicPartnerChartPlanetResponse>? planets, List<PartnerChartAspectResponse>? aspectedBy, String? ascendant,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign, String? ascendantNakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? ascendantNakshatraLord, int? ascendantPada
});




}
/// @nodoc
class _$VedicPartnerChartHouseResponseCopyWithImpl<$Res>
    implements $VedicPartnerChartHouseResponseCopyWith<$Res> {
  _$VedicPartnerChartHouseResponseCopyWithImpl(this._self, this._then);

  final VedicPartnerChartHouseResponse _self;
  final $Res Function(VedicPartnerChartHouseResponse) _then;

/// Create a copy of VedicPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? house = freezed,Object? sanskrit = freezed,Object? meaning = freezed,Object? sign = freezed,Object? houseLord = freezed,Object? planets = freezed,Object? aspectedBy = freezed,Object? ascendant = freezed,Object? ascendantSign = freezed,Object? ascendantNakshatra = freezed,Object? ascendantNakshatraLord = freezed,Object? ascendantPada = freezed,}) {
  return _then(VedicPartnerChartHouseResponse(
house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,sanskrit: freezed == sanskrit ? _self.sanskrit : sanskrit // ignore: cast_nullable_to_non_nullable
as String?,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,houseLord: freezed == houseLord ? _self.houseLord : houseLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,planets: freezed == planets ? _self.planets : planets // ignore: cast_nullable_to_non_nullable
as List<VedicPartnerChartPlanetResponse>?,aspectedBy: freezed == aspectedBy ? _self.aspectedBy : aspectedBy // ignore: cast_nullable_to_non_nullable
as List<PartnerChartAspectResponse>?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as String?,ascendantSign: freezed == ascendantSign ? _self.ascendantSign : ascendantSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantNakshatraLord: freezed == ascendantNakshatraLord ? _self.ascendantNakshatraLord : ascendantNakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VedicPartnerChartHouseResponse].
extension VedicPartnerChartHouseResponsePatterns on VedicPartnerChartHouseResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VedicPartnerChartHouseResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VedicPartnerChartHouseResponse value)  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VedicPartnerChartHouseResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? house,  String? sanskrit,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<VedicPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantNakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantNakshatraLord,  int? ascendantPada)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse() when $default != null:
return $default(_that.house,_that.sanskrit,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantNakshatra,_that.ascendantNakshatraLord,_that.ascendantPada);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? house,  String? sanskrit,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<VedicPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantNakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantNakshatraLord,  int? ascendantPada)  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse():
return $default(_that.house,_that.sanskrit,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantNakshatra,_that.ascendantNakshatraLord,_that.ascendantPada);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? house,  String? sanskrit,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<VedicPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantNakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantNakshatraLord,  int? ascendantPada)?  $default,) {final _that = this;
switch (_that) {
case _VedicPartnerChartHouseResponse() when $default != null:
return $default(_that.house,_that.sanskrit,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantNakshatra,_that.ascendantNakshatraLord,_that.ascendantPada);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VedicPartnerChartHouseResponse implements VedicPartnerChartHouseResponse {
  const _VedicPartnerChartHouseResponse({this.house, this.sanskrit, this.meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.houseLord,  List<VedicPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy, this.ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.ascendantSign, this.ascendantNakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.ascendantNakshatraLord, this.ascendantPada}): _planets = planets,_aspectedBy = aspectedBy;
  factory _VedicPartnerChartHouseResponse.fromJson(Map<String, dynamic> json) => _$VedicPartnerChartHouseResponseFromJson(json);

/// House number, normally 1–12.
@override final  int? house;
/// Sanskrit house name.
@override final  String? sanskrit;
/// Provider-authored house meaning.
@override final  String? meaning;
/// Zodiac sign on the house; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// House lord; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? houseLord;
/// Planets placed in this house.
 final  List<VedicPartnerChartPlanetResponse>? _planets;
/// Planets placed in this house.
@override List<VedicPartnerChartPlanetResponse>? get planets {
  final value = _planets;
  if (value == null) return null;
  if (_planets is EqualUnmodifiableListView) return _planets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Aspects affecting this house.
 final  List<PartnerChartAspectResponse>? _aspectedBy;
/// Aspects affecting this house.
@override List<PartnerChartAspectResponse>? get aspectedBy {
  final value = _aspectedBy;
  if (value == null) return null;
  if (_aspectedBy is EqualUnmodifiableListView) return _aspectedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Provider's optional house-level ascendant label.
@override final  String? ascendant;
/// Optional house-level ascendant sign.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? ascendantSign;
/// Optional house-level ascendant lunar mansion.
@override final  String? ascendantNakshatra;
/// Optional house-level mansion ruler; unknown values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? ascendantNakshatraLord;
/// Optional house-level lunar-mansion quarter.
@override final  int? ascendantPada;

/// Create a copy of VedicPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VedicPartnerChartHouseResponseCopyWith<_VedicPartnerChartHouseResponse> get copyWith => __$VedicPartnerChartHouseResponseCopyWithImpl<_VedicPartnerChartHouseResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VedicPartnerChartHouseResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VedicPartnerChartHouseResponse&&(identical(other.house, house) || other.house == house)&&(identical(other.sanskrit, sanskrit) || other.sanskrit == sanskrit)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.houseLord, houseLord) || other.houseLord == houseLord)&&const DeepCollectionEquality().equals(other.planets, _planets)&&const DeepCollectionEquality().equals(other.aspectedBy, _aspectedBy)&&(identical(other.ascendant, ascendant) || other.ascendant == ascendant)&&(identical(other.ascendantSign, ascendantSign) || other.ascendantSign == ascendantSign)&&(identical(other.ascendantNakshatra, ascendantNakshatra) || other.ascendantNakshatra == ascendantNakshatra)&&(identical(other.ascendantNakshatraLord, ascendantNakshatraLord) || other.ascendantNakshatraLord == ascendantNakshatraLord)&&(identical(other.ascendantPada, ascendantPada) || other.ascendantPada == ascendantPada));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,house,sanskrit,meaning,sign,houseLord,const DeepCollectionEquality().hash(_planets),const DeepCollectionEquality().hash(_aspectedBy),ascendant,ascendantSign,ascendantNakshatra,ascendantNakshatraLord,ascendantPada);
}

@override
String toString() {
    return 'VedicPartnerChartHouseResponse(house: $house, sanskrit: $sanskrit, meaning: $meaning, sign: $sign, houseLord: $houseLord, planets: $planets, aspectedBy: $aspectedBy, ascendant: $ascendant, ascendantSign: $ascendantSign, ascendantNakshatra: $ascendantNakshatra, ascendantNakshatraLord: $ascendantNakshatraLord, ascendantPada: $ascendantPada)';
}


}

/// @nodoc
abstract mixin class _$VedicPartnerChartHouseResponseCopyWith<$Res> implements $VedicPartnerChartHouseResponseCopyWith<$Res> {
  factory _$VedicPartnerChartHouseResponseCopyWith(_VedicPartnerChartHouseResponse value, $Res Function(_VedicPartnerChartHouseResponse) _then) = __$VedicPartnerChartHouseResponseCopyWithImpl;
@override @useResult
$Res call({
 int? house, String? sanskrit, String? meaning,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? houseLord, List<VedicPartnerChartPlanetResponse>? planets, List<PartnerChartAspectResponse>? aspectedBy, String? ascendant,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign, String? ascendantNakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? ascendantNakshatraLord, int? ascendantPada
});




}
/// @nodoc
class __$VedicPartnerChartHouseResponseCopyWithImpl<$Res>
    implements _$VedicPartnerChartHouseResponseCopyWith<$Res> {
  __$VedicPartnerChartHouseResponseCopyWithImpl(this._self, this._then);

  final _VedicPartnerChartHouseResponse _self;
  final $Res Function(_VedicPartnerChartHouseResponse) _then;

/// Create a copy of VedicPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? house = freezed,Object? sanskrit = freezed,Object? meaning = freezed,Object? sign = freezed,Object? houseLord = freezed,Object? planets = freezed,Object? aspectedBy = freezed,Object? ascendant = freezed,Object? ascendantSign = freezed,Object? ascendantNakshatra = freezed,Object? ascendantNakshatraLord = freezed,Object? ascendantPada = freezed,}) {
  return _then(_VedicPartnerChartHouseResponse(
house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,sanskrit: freezed == sanskrit ? _self.sanskrit : sanskrit // ignore: cast_nullable_to_non_nullable
as String?,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,houseLord: freezed == houseLord ? _self.houseLord : houseLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,planets: freezed == planets ? _self._planets : planets // ignore: cast_nullable_to_non_nullable
as List<VedicPartnerChartPlanetResponse>?,aspectedBy: freezed == aspectedBy ? _self._aspectedBy : aspectedBy // ignore: cast_nullable_to_non_nullable
as List<PartnerChartAspectResponse>?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as String?,ascendantSign: freezed == ascendantSign ? _self.ascendantSign : ascendantSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantNakshatraLord: freezed == ascendantNakshatraLord ? _self.ascendantNakshatraLord : ascendantNakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$WesternPartnerChartHouseResponse {

/// House number, normally 1–12.
 int? get house;/// Provider-authored house meaning.
 String? get meaning;/// Zodiac sign on the house; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// House lord; unknown additive values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get houseLord;/// Planets placed in this house.
 List<WesternPartnerChartPlanetResponse>? get planets;/// Aspects affecting this house.
 List<PartnerChartAspectResponse>? get aspectedBy;/// Provider's optional house-level ascendant label.
 String? get ascendant;/// Optional house-level ascendant sign.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get ascendantSign;/// Optional house-level ascendant lunar mansion.
 String? get ascendantMansion;/// Optional house-level mansion ruler; unknown values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get ascendantMansionLord;/// Optional house-level lunar-mansion quarter.
 int? get ascendantQuarter;
/// Create a copy of WesternPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WesternPartnerChartHouseResponseCopyWith<WesternPartnerChartHouseResponse> get copyWith => _$WesternPartnerChartHouseResponseCopyWithImpl<WesternPartnerChartHouseResponse>(this as WesternPartnerChartHouseResponse, _$identity);

  /// Serializes this WesternPartnerChartHouseResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WesternPartnerChartHouseResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WesternPartnerChartHouseResponse&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.houseLord, _this.houseLord) || other.houseLord == _this.houseLord)&&const DeepCollectionEquality().equals(other.planets, _this.planets)&&const DeepCollectionEquality().equals(other.aspectedBy, _this.aspectedBy)&&(identical(other.ascendant, _this.ascendant) || other.ascendant == _this.ascendant)&&(identical(other.ascendantSign, _this.ascendantSign) || other.ascendantSign == _this.ascendantSign)&&(identical(other.ascendantMansion, _this.ascendantMansion) || other.ascendantMansion == _this.ascendantMansion)&&(identical(other.ascendantMansionLord, _this.ascendantMansionLord) || other.ascendantMansionLord == _this.ascendantMansionLord)&&(identical(other.ascendantQuarter, _this.ascendantQuarter) || other.ascendantQuarter == _this.ascendantQuarter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WesternPartnerChartHouseResponse;
  return Object.hash(runtimeType,_this.house,_this.meaning,_this.sign,_this.houseLord,const DeepCollectionEquality().hash(_this.planets),const DeepCollectionEquality().hash(_this.aspectedBy),_this.ascendant,_this.ascendantSign,_this.ascendantMansion,_this.ascendantMansionLord,_this.ascendantQuarter);
}

@override
String toString() {
  final _this = this as WesternPartnerChartHouseResponse;
  return 'WesternPartnerChartHouseResponse(house: ${_this.house}, meaning: ${_this.meaning}, sign: ${_this.sign}, houseLord: ${_this.houseLord}, planets: ${_this.planets}, aspectedBy: ${_this.aspectedBy}, ascendant: ${_this.ascendant}, ascendantSign: ${_this.ascendantSign}, ascendantMansion: ${_this.ascendantMansion}, ascendantMansionLord: ${_this.ascendantMansionLord}, ascendantQuarter: ${_this.ascendantQuarter})';
}


}

/// @nodoc
abstract mixin class $WesternPartnerChartHouseResponseCopyWith<$Res>  {
  factory $WesternPartnerChartHouseResponseCopyWith(WesternPartnerChartHouseResponse value, $Res Function(WesternPartnerChartHouseResponse) _then) = _$WesternPartnerChartHouseResponseCopyWithImpl;
@useResult
$Res call({
 int? house, String? meaning,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? houseLord, List<WesternPartnerChartPlanetResponse>? planets, List<PartnerChartAspectResponse>? aspectedBy, String? ascendant,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign, String? ascendantMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? ascendantMansionLord, int? ascendantQuarter
});




}
/// @nodoc
class _$WesternPartnerChartHouseResponseCopyWithImpl<$Res>
    implements $WesternPartnerChartHouseResponseCopyWith<$Res> {
  _$WesternPartnerChartHouseResponseCopyWithImpl(this._self, this._then);

  final WesternPartnerChartHouseResponse _self;
  final $Res Function(WesternPartnerChartHouseResponse) _then;

/// Create a copy of WesternPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? house = freezed,Object? meaning = freezed,Object? sign = freezed,Object? houseLord = freezed,Object? planets = freezed,Object? aspectedBy = freezed,Object? ascendant = freezed,Object? ascendantSign = freezed,Object? ascendantMansion = freezed,Object? ascendantMansionLord = freezed,Object? ascendantQuarter = freezed,}) {
  return _then(WesternPartnerChartHouseResponse(
house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,houseLord: freezed == houseLord ? _self.houseLord : houseLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,planets: freezed == planets ? _self.planets : planets // ignore: cast_nullable_to_non_nullable
as List<WesternPartnerChartPlanetResponse>?,aspectedBy: freezed == aspectedBy ? _self.aspectedBy : aspectedBy // ignore: cast_nullable_to_non_nullable
as List<PartnerChartAspectResponse>?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as String?,ascendantSign: freezed == ascendantSign ? _self.ascendantSign : ascendantSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,ascendantMansion: freezed == ascendantMansion ? _self.ascendantMansion : ascendantMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantMansionLord: freezed == ascendantMansionLord ? _self.ascendantMansionLord : ascendantMansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WesternPartnerChartHouseResponse].
extension WesternPartnerChartHouseResponsePatterns on WesternPartnerChartHouseResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WesternPartnerChartHouseResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WesternPartnerChartHouseResponse value)  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WesternPartnerChartHouseResponse value)?  $default,){
final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? house,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<WesternPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantMansionLord,  int? ascendantQuarter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse() when $default != null:
return $default(_that.house,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantMansion,_that.ascendantMansionLord,_that.ascendantQuarter);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? house,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<WesternPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantMansionLord,  int? ascendantQuarter)  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse():
return $default(_that.house,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantMansion,_that.ascendantMansionLord,_that.ascendantQuarter);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? house,  String? meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? houseLord,  List<WesternPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy,  String? ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? ascendantSign,  String? ascendantMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? ascendantMansionLord,  int? ascendantQuarter)?  $default,) {final _that = this;
switch (_that) {
case _WesternPartnerChartHouseResponse() when $default != null:
return $default(_that.house,_that.meaning,_that.sign,_that.houseLord,_that.planets,_that.aspectedBy,_that.ascendant,_that.ascendantSign,_that.ascendantMansion,_that.ascendantMansionLord,_that.ascendantQuarter);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WesternPartnerChartHouseResponse implements WesternPartnerChartHouseResponse {
  const _WesternPartnerChartHouseResponse({this.house, this.meaning, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.houseLord,  List<WesternPartnerChartPlanetResponse>? planets,  List<PartnerChartAspectResponse>? aspectedBy, this.ascendant, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.ascendantSign, this.ascendantMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.ascendantMansionLord, this.ascendantQuarter}): _planets = planets,_aspectedBy = aspectedBy;
  factory _WesternPartnerChartHouseResponse.fromJson(Map<String, dynamic> json) => _$WesternPartnerChartHouseResponseFromJson(json);

/// House number, normally 1–12.
@override final  int? house;
/// Provider-authored house meaning.
@override final  String? meaning;
/// Zodiac sign on the house; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// House lord; unknown additive values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? houseLord;
/// Planets placed in this house.
 final  List<WesternPartnerChartPlanetResponse>? _planets;
/// Planets placed in this house.
@override List<WesternPartnerChartPlanetResponse>? get planets {
  final value = _planets;
  if (value == null) return null;
  if (_planets is EqualUnmodifiableListView) return _planets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Aspects affecting this house.
 final  List<PartnerChartAspectResponse>? _aspectedBy;
/// Aspects affecting this house.
@override List<PartnerChartAspectResponse>? get aspectedBy {
  final value = _aspectedBy;
  if (value == null) return null;
  if (_aspectedBy is EqualUnmodifiableListView) return _aspectedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Provider's optional house-level ascendant label.
@override final  String? ascendant;
/// Optional house-level ascendant sign.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? ascendantSign;
/// Optional house-level ascendant lunar mansion.
@override final  String? ascendantMansion;
/// Optional house-level mansion ruler; unknown values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? ascendantMansionLord;
/// Optional house-level lunar-mansion quarter.
@override final  int? ascendantQuarter;

/// Create a copy of WesternPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WesternPartnerChartHouseResponseCopyWith<_WesternPartnerChartHouseResponse> get copyWith => __$WesternPartnerChartHouseResponseCopyWithImpl<_WesternPartnerChartHouseResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WesternPartnerChartHouseResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WesternPartnerChartHouseResponse&&(identical(other.house, house) || other.house == house)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.houseLord, houseLord) || other.houseLord == houseLord)&&const DeepCollectionEquality().equals(other.planets, _planets)&&const DeepCollectionEquality().equals(other.aspectedBy, _aspectedBy)&&(identical(other.ascendant, ascendant) || other.ascendant == ascendant)&&(identical(other.ascendantSign, ascendantSign) || other.ascendantSign == ascendantSign)&&(identical(other.ascendantMansion, ascendantMansion) || other.ascendantMansion == ascendantMansion)&&(identical(other.ascendantMansionLord, ascendantMansionLord) || other.ascendantMansionLord == ascendantMansionLord)&&(identical(other.ascendantQuarter, ascendantQuarter) || other.ascendantQuarter == ascendantQuarter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,house,meaning,sign,houseLord,const DeepCollectionEquality().hash(_planets),const DeepCollectionEquality().hash(_aspectedBy),ascendant,ascendantSign,ascendantMansion,ascendantMansionLord,ascendantQuarter);
}

@override
String toString() {
    return 'WesternPartnerChartHouseResponse(house: $house, meaning: $meaning, sign: $sign, houseLord: $houseLord, planets: $planets, aspectedBy: $aspectedBy, ascendant: $ascendant, ascendantSign: $ascendantSign, ascendantMansion: $ascendantMansion, ascendantMansionLord: $ascendantMansionLord, ascendantQuarter: $ascendantQuarter)';
}


}

/// @nodoc
abstract mixin class _$WesternPartnerChartHouseResponseCopyWith<$Res> implements $WesternPartnerChartHouseResponseCopyWith<$Res> {
  factory _$WesternPartnerChartHouseResponseCopyWith(_WesternPartnerChartHouseResponse value, $Res Function(_WesternPartnerChartHouseResponse) _then) = __$WesternPartnerChartHouseResponseCopyWithImpl;
@override @useResult
$Res call({
 int? house, String? meaning,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? houseLord, List<WesternPartnerChartPlanetResponse>? planets, List<PartnerChartAspectResponse>? aspectedBy, String? ascendant,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? ascendantSign, String? ascendantMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? ascendantMansionLord, int? ascendantQuarter
});




}
/// @nodoc
class __$WesternPartnerChartHouseResponseCopyWithImpl<$Res>
    implements _$WesternPartnerChartHouseResponseCopyWith<$Res> {
  __$WesternPartnerChartHouseResponseCopyWithImpl(this._self, this._then);

  final _WesternPartnerChartHouseResponse _self;
  final $Res Function(_WesternPartnerChartHouseResponse) _then;

/// Create a copy of WesternPartnerChartHouseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? house = freezed,Object? meaning = freezed,Object? sign = freezed,Object? houseLord = freezed,Object? planets = freezed,Object? aspectedBy = freezed,Object? ascendant = freezed,Object? ascendantSign = freezed,Object? ascendantMansion = freezed,Object? ascendantMansionLord = freezed,Object? ascendantQuarter = freezed,}) {
  return _then(_WesternPartnerChartHouseResponse(
house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,houseLord: freezed == houseLord ? _self.houseLord : houseLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,planets: freezed == planets ? _self._planets : planets // ignore: cast_nullable_to_non_nullable
as List<WesternPartnerChartPlanetResponse>?,aspectedBy: freezed == aspectedBy ? _self._aspectedBy : aspectedBy // ignore: cast_nullable_to_non_nullable
as List<PartnerChartAspectResponse>?,ascendant: freezed == ascendant ? _self.ascendant : ascendant // ignore: cast_nullable_to_non_nullable
as String?,ascendantSign: freezed == ascendantSign ? _self.ascendantSign : ascendantSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,ascendantMansion: freezed == ascendantMansion ? _self.ascendantMansion : ascendantMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantMansionLord: freezed == ascendantMansionLord ? _self.ascendantMansionLord : ascendantMansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PartnerChartVargaPositionResponse {

/// Zodiac sign in the divisional chart; unknown values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get sign;/// Zero-based or provider-defined sign index.
 int? get signIndex;/// Optional house offset from the ascendant.
 int? get houseFromLagna;
/// Create a copy of PartnerChartVargaPositionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartVargaPositionResponseCopyWith<PartnerChartVargaPositionResponse> get copyWith => _$PartnerChartVargaPositionResponseCopyWithImpl<PartnerChartVargaPositionResponse>(this as PartnerChartVargaPositionResponse, _$identity);

  /// Serializes this PartnerChartVargaPositionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartVargaPositionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartVargaPositionResponse&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.signIndex, _this.signIndex) || other.signIndex == _this.signIndex)&&(identical(other.houseFromLagna, _this.houseFromLagna) || other.houseFromLagna == _this.houseFromLagna));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartVargaPositionResponse;
  return Object.hash(runtimeType,_this.sign,_this.signIndex,_this.houseFromLagna);
}

@override
String toString() {
  final _this = this as PartnerChartVargaPositionResponse;
  return 'PartnerChartVargaPositionResponse(sign: ${_this.sign}, signIndex: ${_this.signIndex}, houseFromLagna: ${_this.houseFromLagna})';
}


}

/// @nodoc
abstract mixin class $PartnerChartVargaPositionResponseCopyWith<$Res>  {
  factory $PartnerChartVargaPositionResponseCopyWith(PartnerChartVargaPositionResponse value, $Res Function(PartnerChartVargaPositionResponse) _then) = _$PartnerChartVargaPositionResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, int? signIndex, int? houseFromLagna
});




}
/// @nodoc
class _$PartnerChartVargaPositionResponseCopyWithImpl<$Res>
    implements $PartnerChartVargaPositionResponseCopyWith<$Res> {
  _$PartnerChartVargaPositionResponseCopyWithImpl(this._self, this._then);

  final PartnerChartVargaPositionResponse _self;
  final $Res Function(PartnerChartVargaPositionResponse) _then;

/// Create a copy of PartnerChartVargaPositionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sign = freezed,Object? signIndex = freezed,Object? houseFromLagna = freezed,}) {
  return _then(PartnerChartVargaPositionResponse(
sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,signIndex: freezed == signIndex ? _self.signIndex : signIndex // ignore: cast_nullable_to_non_nullable
as int?,houseFromLagna: freezed == houseFromLagna ? _self.houseFromLagna : houseFromLagna // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartnerChartVargaPositionResponse].
extension PartnerChartVargaPositionResponsePatterns on PartnerChartVargaPositionResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartVargaPositionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartVargaPositionResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartVargaPositionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  int? signIndex,  int? houseFromLagna)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse() when $default != null:
return $default(_that.sign,_that.signIndex,_that.houseFromLagna);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  int? signIndex,  int? houseFromLagna)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse():
return $default(_that.sign,_that.signIndex,_that.houseFromLagna);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? sign,  int? signIndex,  int? houseFromLagna)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartVargaPositionResponse() when $default != null:
return $default(_that.sign,_that.signIndex,_that.houseFromLagna);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartVargaPositionResponse implements PartnerChartVargaPositionResponse {
  const _PartnerChartVargaPositionResponse({@JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign, this.signIndex, this.houseFromLagna});
  factory _PartnerChartVargaPositionResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartVargaPositionResponseFromJson(json);

/// Zodiac sign in the divisional chart; unknown values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? sign;
/// Zero-based or provider-defined sign index.
@override final  int? signIndex;
/// Optional house offset from the ascendant.
@override final  int? houseFromLagna;

/// Create a copy of PartnerChartVargaPositionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartVargaPositionResponseCopyWith<_PartnerChartVargaPositionResponse> get copyWith => __$PartnerChartVargaPositionResponseCopyWithImpl<_PartnerChartVargaPositionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartVargaPositionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartVargaPositionResponse&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.signIndex, signIndex) || other.signIndex == signIndex)&&(identical(other.houseFromLagna, houseFromLagna) || other.houseFromLagna == houseFromLagna));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sign,signIndex,houseFromLagna);
}

@override
String toString() {
    return 'PartnerChartVargaPositionResponse(sign: $sign, signIndex: $signIndex, houseFromLagna: $houseFromLagna)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartVargaPositionResponseCopyWith<$Res> implements $PartnerChartVargaPositionResponseCopyWith<$Res> {
  factory _$PartnerChartVargaPositionResponseCopyWith(_PartnerChartVargaPositionResponse value, $Res Function(_PartnerChartVargaPositionResponse) _then) = __$PartnerChartVargaPositionResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? sign, int? signIndex, int? houseFromLagna
});




}
/// @nodoc
class __$PartnerChartVargaPositionResponseCopyWithImpl<$Res>
    implements _$PartnerChartVargaPositionResponseCopyWith<$Res> {
  __$PartnerChartVargaPositionResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartVargaPositionResponse _self;
  final $Res Function(_PartnerChartVargaPositionResponse) _then;

/// Create a copy of PartnerChartVargaPositionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sign = freezed,Object? signIndex = freezed,Object? houseFromLagna = freezed,}) {
  return _then(_PartnerChartVargaPositionResponse(
sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,signIndex: freezed == signIndex ? _self.signIndex : signIndex // ignore: cast_nullable_to_non_nullable
as int?,houseFromLagna: freezed == houseFromLagna ? _self.houseFromLagna : houseFromLagna // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PartnerChartDashaResponse {

/// Vimshottari dasha data.
 PartnerChartVimshottariDashaResponse? get vimshottariDasha;
/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartDashaResponseCopyWith<PartnerChartDashaResponse> get copyWith => _$PartnerChartDashaResponseCopyWithImpl<PartnerChartDashaResponse>(this as PartnerChartDashaResponse, _$identity);

  /// Serializes this PartnerChartDashaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartDashaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartDashaResponse&&(identical(other.vimshottariDasha, _this.vimshottariDasha) || other.vimshottariDasha == _this.vimshottariDasha));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartDashaResponse;
  return Object.hash(runtimeType,_this.vimshottariDasha);
}

@override
String toString() {
  final _this = this as PartnerChartDashaResponse;
  return 'PartnerChartDashaResponse(vimshottariDasha: ${_this.vimshottariDasha})';
}


}

/// @nodoc
abstract mixin class $PartnerChartDashaResponseCopyWith<$Res>  {
  factory $PartnerChartDashaResponseCopyWith(PartnerChartDashaResponse value, $Res Function(PartnerChartDashaResponse) _then) = _$PartnerChartDashaResponseCopyWithImpl;
@useResult
$Res call({
 PartnerChartVimshottariDashaResponse? vimshottariDasha
});


$PartnerChartVimshottariDashaResponseCopyWith<$Res>? get vimshottariDasha;

}
/// @nodoc
class _$PartnerChartDashaResponseCopyWithImpl<$Res>
    implements $PartnerChartDashaResponseCopyWith<$Res> {
  _$PartnerChartDashaResponseCopyWithImpl(this._self, this._then);

  final PartnerChartDashaResponse _self;
  final $Res Function(PartnerChartDashaResponse) _then;

/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vimshottariDasha = freezed,}) {
  return _then(PartnerChartDashaResponse(
vimshottariDasha: freezed == vimshottariDasha ? _self.vimshottariDasha : vimshottariDasha // ignore: cast_nullable_to_non_nullable
as PartnerChartVimshottariDashaResponse?,
  ));
}
/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartVimshottariDashaResponseCopyWith<$Res>? get vimshottariDasha {
    if (_self.vimshottariDasha == null) {
    return null;
  }

  return $PartnerChartVimshottariDashaResponseCopyWith<$Res>(_self.vimshottariDasha!, (value) {
    return _then(_self.copyWith(vimshottariDasha: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartnerChartDashaResponse].
extension PartnerChartDashaResponsePatterns on PartnerChartDashaResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartDashaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartDashaResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartDashaResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartDashaResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartDashaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartDashaResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PartnerChartVimshottariDashaResponse? vimshottariDasha)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartDashaResponse() when $default != null:
return $default(_that.vimshottariDasha);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PartnerChartVimshottariDashaResponse? vimshottariDasha)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartDashaResponse():
return $default(_that.vimshottariDasha);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PartnerChartVimshottariDashaResponse? vimshottariDasha)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartDashaResponse() when $default != null:
return $default(_that.vimshottariDasha);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartDashaResponse implements PartnerChartDashaResponse {
  const _PartnerChartDashaResponse({this.vimshottariDasha});
  factory _PartnerChartDashaResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartDashaResponseFromJson(json);

/// Vimshottari dasha data.
@override final  PartnerChartVimshottariDashaResponse? vimshottariDasha;

/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartDashaResponseCopyWith<_PartnerChartDashaResponse> get copyWith => __$PartnerChartDashaResponseCopyWithImpl<_PartnerChartDashaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartDashaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartDashaResponse&&(identical(other.vimshottariDasha, vimshottariDasha) || other.vimshottariDasha == vimshottariDasha));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vimshottariDasha);
}

@override
String toString() {
    return 'PartnerChartDashaResponse(vimshottariDasha: $vimshottariDasha)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartDashaResponseCopyWith<$Res> implements $PartnerChartDashaResponseCopyWith<$Res> {
  factory _$PartnerChartDashaResponseCopyWith(_PartnerChartDashaResponse value, $Res Function(_PartnerChartDashaResponse) _then) = __$PartnerChartDashaResponseCopyWithImpl;
@override @useResult
$Res call({
 PartnerChartVimshottariDashaResponse? vimshottariDasha
});


@override $PartnerChartVimshottariDashaResponseCopyWith<$Res>? get vimshottariDasha;

}
/// @nodoc
class __$PartnerChartDashaResponseCopyWithImpl<$Res>
    implements _$PartnerChartDashaResponseCopyWith<$Res> {
  __$PartnerChartDashaResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartDashaResponse _self;
  final $Res Function(_PartnerChartDashaResponse) _then;

/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vimshottariDasha = freezed,}) {
  return _then(_PartnerChartDashaResponse(
vimshottariDasha: freezed == vimshottariDasha ? _self.vimshottariDasha : vimshottariDasha // ignore: cast_nullable_to_non_nullable
as PartnerChartVimshottariDashaResponse?,
  ));
}

/// Create a copy of PartnerChartDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartVimshottariDashaResponseCopyWith<$Res>? get vimshottariDasha {
    if (_self.vimshottariDasha == null) {
    return null;
  }

  return $PartnerChartVimshottariDashaResponseCopyWith<$Res>(_self.vimshottariDasha!, (value) {
    return _then(_self.copyWith(vimshottariDasha: value));
  });
}
}


/// @nodoc
mixin _$PartnerChartVimshottariDashaResponse {

/// Current dasha record, or null when the engine has no current value.
 Map<String, dynamic>? get currentDasha;/// Ordered major-dasha records.
 List<Map<String, dynamic>>? get mahadashas;
/// Create a copy of PartnerChartVimshottariDashaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartVimshottariDashaResponseCopyWith<PartnerChartVimshottariDashaResponse> get copyWith => _$PartnerChartVimshottariDashaResponseCopyWithImpl<PartnerChartVimshottariDashaResponse>(this as PartnerChartVimshottariDashaResponse, _$identity);

  /// Serializes this PartnerChartVimshottariDashaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartVimshottariDashaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartVimshottariDashaResponse&&const DeepCollectionEquality().equals(other.currentDasha, _this.currentDasha)&&const DeepCollectionEquality().equals(other.mahadashas, _this.mahadashas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartVimshottariDashaResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.currentDasha),const DeepCollectionEquality().hash(_this.mahadashas));
}

@override
String toString() {
  final _this = this as PartnerChartVimshottariDashaResponse;
  return 'PartnerChartVimshottariDashaResponse(currentDasha: ${_this.currentDasha}, mahadashas: ${_this.mahadashas})';
}


}

/// @nodoc
abstract mixin class $PartnerChartVimshottariDashaResponseCopyWith<$Res>  {
  factory $PartnerChartVimshottariDashaResponseCopyWith(PartnerChartVimshottariDashaResponse value, $Res Function(PartnerChartVimshottariDashaResponse) _then) = _$PartnerChartVimshottariDashaResponseCopyWithImpl;
@useResult
$Res call({
 Map<String, dynamic>? currentDasha, List<Map<String, dynamic>>? mahadashas
});




}
/// @nodoc
class _$PartnerChartVimshottariDashaResponseCopyWithImpl<$Res>
    implements $PartnerChartVimshottariDashaResponseCopyWith<$Res> {
  _$PartnerChartVimshottariDashaResponseCopyWithImpl(this._self, this._then);

  final PartnerChartVimshottariDashaResponse _self;
  final $Res Function(PartnerChartVimshottariDashaResponse) _then;

/// Create a copy of PartnerChartVimshottariDashaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentDasha = freezed,Object? mahadashas = freezed,}) {
  return _then(PartnerChartVimshottariDashaResponse(
currentDasha: freezed == currentDasha ? _self.currentDasha : currentDasha // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,mahadashas: freezed == mahadashas ? _self.mahadashas : mahadashas // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartnerChartVimshottariDashaResponse].
extension PartnerChartVimshottariDashaResponsePatterns on PartnerChartVimshottariDashaResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartVimshottariDashaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartVimshottariDashaResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartVimshottariDashaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, dynamic>? currentDasha,  List<Map<String, dynamic>>? mahadashas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse() when $default != null:
return $default(_that.currentDasha,_that.mahadashas);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, dynamic>? currentDasha,  List<Map<String, dynamic>>? mahadashas)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse():
return $default(_that.currentDasha,_that.mahadashas);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, dynamic>? currentDasha,  List<Map<String, dynamic>>? mahadashas)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartVimshottariDashaResponse() when $default != null:
return $default(_that.currentDasha,_that.mahadashas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartVimshottariDashaResponse implements PartnerChartVimshottariDashaResponse {
  const _PartnerChartVimshottariDashaResponse({ Map<String, dynamic>? currentDasha,  List<Map<String, dynamic>>? mahadashas}): _currentDasha = currentDasha,_mahadashas = mahadashas;
  factory _PartnerChartVimshottariDashaResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartVimshottariDashaResponseFromJson(json);

/// Current dasha record, or null when the engine has no current value.
 final  Map<String, dynamic>? _currentDasha;
/// Current dasha record, or null when the engine has no current value.
@override Map<String, dynamic>? get currentDasha {
  final value = _currentDasha;
  if (value == null) return null;
  if (_currentDasha is EqualUnmodifiableMapView) return _currentDasha;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Ordered major-dasha records.
 final  List<Map<String, dynamic>>? _mahadashas;
/// Ordered major-dasha records.
@override List<Map<String, dynamic>>? get mahadashas {
  final value = _mahadashas;
  if (value == null) return null;
  if (_mahadashas is EqualUnmodifiableListView) return _mahadashas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PartnerChartVimshottariDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartVimshottariDashaResponseCopyWith<_PartnerChartVimshottariDashaResponse> get copyWith => __$PartnerChartVimshottariDashaResponseCopyWithImpl<_PartnerChartVimshottariDashaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartVimshottariDashaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartVimshottariDashaResponse&&const DeepCollectionEquality().equals(other.currentDasha, _currentDasha)&&const DeepCollectionEquality().equals(other.mahadashas, _mahadashas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_currentDasha),const DeepCollectionEquality().hash(_mahadashas));
}

@override
String toString() {
    return 'PartnerChartVimshottariDashaResponse(currentDasha: $currentDasha, mahadashas: $mahadashas)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartVimshottariDashaResponseCopyWith<$Res> implements $PartnerChartVimshottariDashaResponseCopyWith<$Res> {
  factory _$PartnerChartVimshottariDashaResponseCopyWith(_PartnerChartVimshottariDashaResponse value, $Res Function(_PartnerChartVimshottariDashaResponse) _then) = __$PartnerChartVimshottariDashaResponseCopyWithImpl;
@override @useResult
$Res call({
 Map<String, dynamic>? currentDasha, List<Map<String, dynamic>>? mahadashas
});




}
/// @nodoc
class __$PartnerChartVimshottariDashaResponseCopyWithImpl<$Res>
    implements _$PartnerChartVimshottariDashaResponseCopyWith<$Res> {
  __$PartnerChartVimshottariDashaResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartVimshottariDashaResponse _self;
  final $Res Function(_PartnerChartVimshottariDashaResponse) _then;

/// Create a copy of PartnerChartVimshottariDashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentDasha = freezed,Object? mahadashas = freezed,}) {
  return _then(_PartnerChartVimshottariDashaResponse(
currentDasha: freezed == currentDasha ? _self._currentDasha : currentDasha // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,mahadashas: freezed == mahadashas ? _self._mahadashas : mahadashas // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}


}


/// @nodoc
mixin _$PartnerChartPeriodResponse {

/// Planetary period data.
 PartnerChartPlanetaryPeriodsResponse? get planetaryPeriods;
/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartPeriodResponseCopyWith<PartnerChartPeriodResponse> get copyWith => _$PartnerChartPeriodResponseCopyWithImpl<PartnerChartPeriodResponse>(this as PartnerChartPeriodResponse, _$identity);

  /// Serializes this PartnerChartPeriodResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartPeriodResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartPeriodResponse&&(identical(other.planetaryPeriods, _this.planetaryPeriods) || other.planetaryPeriods == _this.planetaryPeriods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartPeriodResponse;
  return Object.hash(runtimeType,_this.planetaryPeriods);
}

@override
String toString() {
  final _this = this as PartnerChartPeriodResponse;
  return 'PartnerChartPeriodResponse(planetaryPeriods: ${_this.planetaryPeriods})';
}


}

/// @nodoc
abstract mixin class $PartnerChartPeriodResponseCopyWith<$Res>  {
  factory $PartnerChartPeriodResponseCopyWith(PartnerChartPeriodResponse value, $Res Function(PartnerChartPeriodResponse) _then) = _$PartnerChartPeriodResponseCopyWithImpl;
@useResult
$Res call({
 PartnerChartPlanetaryPeriodsResponse? planetaryPeriods
});


$PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>? get planetaryPeriods;

}
/// @nodoc
class _$PartnerChartPeriodResponseCopyWithImpl<$Res>
    implements $PartnerChartPeriodResponseCopyWith<$Res> {
  _$PartnerChartPeriodResponseCopyWithImpl(this._self, this._then);

  final PartnerChartPeriodResponse _self;
  final $Res Function(PartnerChartPeriodResponse) _then;

/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planetaryPeriods = freezed,}) {
  return _then(PartnerChartPeriodResponse(
planetaryPeriods: freezed == planetaryPeriods ? _self.planetaryPeriods : planetaryPeriods // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetaryPeriodsResponse?,
  ));
}
/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>? get planetaryPeriods {
    if (_self.planetaryPeriods == null) {
    return null;
  }

  return $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>(_self.planetaryPeriods!, (value) {
    return _then(_self.copyWith(planetaryPeriods: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartnerChartPeriodResponse].
extension PartnerChartPeriodResponsePatterns on PartnerChartPeriodResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartPeriodResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartPeriodResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartPeriodResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PartnerChartPlanetaryPeriodsResponse? planetaryPeriods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse() when $default != null:
return $default(_that.planetaryPeriods);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PartnerChartPlanetaryPeriodsResponse? planetaryPeriods)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse():
return $default(_that.planetaryPeriods);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PartnerChartPlanetaryPeriodsResponse? planetaryPeriods)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartPeriodResponse() when $default != null:
return $default(_that.planetaryPeriods);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartPeriodResponse implements PartnerChartPeriodResponse {
  const _PartnerChartPeriodResponse({this.planetaryPeriods});
  factory _PartnerChartPeriodResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartPeriodResponseFromJson(json);

/// Planetary period data.
@override final  PartnerChartPlanetaryPeriodsResponse? planetaryPeriods;

/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartPeriodResponseCopyWith<_PartnerChartPeriodResponse> get copyWith => __$PartnerChartPeriodResponseCopyWithImpl<_PartnerChartPeriodResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartPeriodResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartPeriodResponse&&(identical(other.planetaryPeriods, planetaryPeriods) || other.planetaryPeriods == planetaryPeriods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planetaryPeriods);
}

@override
String toString() {
    return 'PartnerChartPeriodResponse(planetaryPeriods: $planetaryPeriods)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartPeriodResponseCopyWith<$Res> implements $PartnerChartPeriodResponseCopyWith<$Res> {
  factory _$PartnerChartPeriodResponseCopyWith(_PartnerChartPeriodResponse value, $Res Function(_PartnerChartPeriodResponse) _then) = __$PartnerChartPeriodResponseCopyWithImpl;
@override @useResult
$Res call({
 PartnerChartPlanetaryPeriodsResponse? planetaryPeriods
});


@override $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>? get planetaryPeriods;

}
/// @nodoc
class __$PartnerChartPeriodResponseCopyWithImpl<$Res>
    implements _$PartnerChartPeriodResponseCopyWith<$Res> {
  __$PartnerChartPeriodResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartPeriodResponse _self;
  final $Res Function(_PartnerChartPeriodResponse) _then;

/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planetaryPeriods = freezed,}) {
  return _then(_PartnerChartPeriodResponse(
planetaryPeriods: freezed == planetaryPeriods ? _self.planetaryPeriods : planetaryPeriods // ignore: cast_nullable_to_non_nullable
as PartnerChartPlanetaryPeriodsResponse?,
  ));
}

/// Create a copy of PartnerChartPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>? get planetaryPeriods {
    if (_self.planetaryPeriods == null) {
    return null;
  }

  return $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>(_self.planetaryPeriods!, (value) {
    return _then(_self.copyWith(planetaryPeriods: value));
  });
}
}


/// @nodoc
mixin _$PartnerChartPlanetaryPeriodsResponse {

/// Current planetary period, or null when unavailable.
 Map<String, dynamic>? get currentPeriod;/// Ordered major-period records.
 List<Map<String, dynamic>>? get majorPeriods;
/// Create a copy of PartnerChartPlanetaryPeriodsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerChartPlanetaryPeriodsResponseCopyWith<PartnerChartPlanetaryPeriodsResponse> get copyWith => _$PartnerChartPlanetaryPeriodsResponseCopyWithImpl<PartnerChartPlanetaryPeriodsResponse>(this as PartnerChartPlanetaryPeriodsResponse, _$identity);

  /// Serializes this PartnerChartPlanetaryPeriodsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PartnerChartPlanetaryPeriodsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerChartPlanetaryPeriodsResponse&&const DeepCollectionEquality().equals(other.currentPeriod, _this.currentPeriod)&&const DeepCollectionEquality().equals(other.majorPeriods, _this.majorPeriods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PartnerChartPlanetaryPeriodsResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.currentPeriod),const DeepCollectionEquality().hash(_this.majorPeriods));
}

@override
String toString() {
  final _this = this as PartnerChartPlanetaryPeriodsResponse;
  return 'PartnerChartPlanetaryPeriodsResponse(currentPeriod: ${_this.currentPeriod}, majorPeriods: ${_this.majorPeriods})';
}


}

/// @nodoc
abstract mixin class $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res>  {
  factory $PartnerChartPlanetaryPeriodsResponseCopyWith(PartnerChartPlanetaryPeriodsResponse value, $Res Function(PartnerChartPlanetaryPeriodsResponse) _then) = _$PartnerChartPlanetaryPeriodsResponseCopyWithImpl;
@useResult
$Res call({
 Map<String, dynamic>? currentPeriod, List<Map<String, dynamic>>? majorPeriods
});




}
/// @nodoc
class _$PartnerChartPlanetaryPeriodsResponseCopyWithImpl<$Res>
    implements $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res> {
  _$PartnerChartPlanetaryPeriodsResponseCopyWithImpl(this._self, this._then);

  final PartnerChartPlanetaryPeriodsResponse _self;
  final $Res Function(PartnerChartPlanetaryPeriodsResponse) _then;

/// Create a copy of PartnerChartPlanetaryPeriodsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPeriod = freezed,Object? majorPeriods = freezed,}) {
  return _then(PartnerChartPlanetaryPeriodsResponse(
currentPeriod: freezed == currentPeriod ? _self.currentPeriod : currentPeriod // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,majorPeriods: freezed == majorPeriods ? _self.majorPeriods : majorPeriods // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PartnerChartPlanetaryPeriodsResponse].
extension PartnerChartPlanetaryPeriodsResponsePatterns on PartnerChartPlanetaryPeriodsResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerChartPlanetaryPeriodsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerChartPlanetaryPeriodsResponse value)  $default,){
final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerChartPlanetaryPeriodsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, dynamic>? currentPeriod,  List<Map<String, dynamic>>? majorPeriods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse() when $default != null:
return $default(_that.currentPeriod,_that.majorPeriods);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, dynamic>? currentPeriod,  List<Map<String, dynamic>>? majorPeriods)  $default,) {final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse():
return $default(_that.currentPeriod,_that.majorPeriods);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, dynamic>? currentPeriod,  List<Map<String, dynamic>>? majorPeriods)?  $default,) {final _that = this;
switch (_that) {
case _PartnerChartPlanetaryPeriodsResponse() when $default != null:
return $default(_that.currentPeriod,_that.majorPeriods);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PartnerChartPlanetaryPeriodsResponse implements PartnerChartPlanetaryPeriodsResponse {
  const _PartnerChartPlanetaryPeriodsResponse({ Map<String, dynamic>? currentPeriod,  List<Map<String, dynamic>>? majorPeriods}): _currentPeriod = currentPeriod,_majorPeriods = majorPeriods;
  factory _PartnerChartPlanetaryPeriodsResponse.fromJson(Map<String, dynamic> json) => _$PartnerChartPlanetaryPeriodsResponseFromJson(json);

/// Current planetary period, or null when unavailable.
 final  Map<String, dynamic>? _currentPeriod;
/// Current planetary period, or null when unavailable.
@override Map<String, dynamic>? get currentPeriod {
  final value = _currentPeriod;
  if (value == null) return null;
  if (_currentPeriod is EqualUnmodifiableMapView) return _currentPeriod;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Ordered major-period records.
 final  List<Map<String, dynamic>>? _majorPeriods;
/// Ordered major-period records.
@override List<Map<String, dynamic>>? get majorPeriods {
  final value = _majorPeriods;
  if (value == null) return null;
  if (_majorPeriods is EqualUnmodifiableListView) return _majorPeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PartnerChartPlanetaryPeriodsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerChartPlanetaryPeriodsResponseCopyWith<_PartnerChartPlanetaryPeriodsResponse> get copyWith => __$PartnerChartPlanetaryPeriodsResponseCopyWithImpl<_PartnerChartPlanetaryPeriodsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerChartPlanetaryPeriodsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerChartPlanetaryPeriodsResponse&&const DeepCollectionEquality().equals(other.currentPeriod, _currentPeriod)&&const DeepCollectionEquality().equals(other.majorPeriods, _majorPeriods));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_currentPeriod),const DeepCollectionEquality().hash(_majorPeriods));
}

@override
String toString() {
    return 'PartnerChartPlanetaryPeriodsResponse(currentPeriod: $currentPeriod, majorPeriods: $majorPeriods)';
}


}

/// @nodoc
abstract mixin class _$PartnerChartPlanetaryPeriodsResponseCopyWith<$Res> implements $PartnerChartPlanetaryPeriodsResponseCopyWith<$Res> {
  factory _$PartnerChartPlanetaryPeriodsResponseCopyWith(_PartnerChartPlanetaryPeriodsResponse value, $Res Function(_PartnerChartPlanetaryPeriodsResponse) _then) = __$PartnerChartPlanetaryPeriodsResponseCopyWithImpl;
@override @useResult
$Res call({
 Map<String, dynamic>? currentPeriod, List<Map<String, dynamic>>? majorPeriods
});




}
/// @nodoc
class __$PartnerChartPlanetaryPeriodsResponseCopyWithImpl<$Res>
    implements _$PartnerChartPlanetaryPeriodsResponseCopyWith<$Res> {
  __$PartnerChartPlanetaryPeriodsResponseCopyWithImpl(this._self, this._then);

  final _PartnerChartPlanetaryPeriodsResponse _self;
  final $Res Function(_PartnerChartPlanetaryPeriodsResponse) _then;

/// Create a copy of PartnerChartPlanetaryPeriodsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPeriod = freezed,Object? majorPeriods = freezed,}) {
  return _then(_PartnerChartPlanetaryPeriodsResponse(
currentPeriod: freezed == currentPeriod ? _self._currentPeriod : currentPeriod // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,majorPeriods: freezed == majorPeriods ? _self._majorPeriods : majorPeriods // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}


}

// dart format on
