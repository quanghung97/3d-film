// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanEntity {

 String get id; String get title; String get priceDisplay; String? get trialDescription;
/// Create a copy of PlanEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanEntityCopyWith<PlanEntity> get copyWith => _$PlanEntityCopyWithImpl<PlanEntity>(this as PlanEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlanEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.priceDisplay, _this.priceDisplay) || other.priceDisplay == _this.priceDisplay)&&(identical(other.trialDescription, _this.trialDescription) || other.trialDescription == _this.trialDescription));
}


@override
int get hashCode {
  final _this = this as PlanEntity;
  return Object.hash(runtimeType,_this.id,_this.title,_this.priceDisplay,_this.trialDescription);
}

@override
String toString() {
  final _this = this as PlanEntity;
  return 'PlanEntity(id: ${_this.id}, title: ${_this.title}, priceDisplay: ${_this.priceDisplay}, trialDescription: ${_this.trialDescription})';
}


}

/// @nodoc
abstract mixin class $PlanEntityCopyWith<$Res>  {
  factory $PlanEntityCopyWith(PlanEntity value, $Res Function(PlanEntity) _then) = _$PlanEntityCopyWithImpl;
@useResult
$Res call({
 String id, String title, String priceDisplay, String? trialDescription
});




}
/// @nodoc
class _$PlanEntityCopyWithImpl<$Res>
    implements $PlanEntityCopyWith<$Res> {
  _$PlanEntityCopyWithImpl(this._self, this._then);

  final PlanEntity _self;
  final $Res Function(PlanEntity) _then;

/// Create a copy of PlanEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? priceDisplay = null,Object? trialDescription = freezed,}) {
  return _then(PlanEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,priceDisplay: null == priceDisplay ? _self.priceDisplay : priceDisplay // ignore: cast_nullable_to_non_nullable
as String,trialDescription: freezed == trialDescription ? _self.trialDescription : trialDescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanEntity].
extension PlanEntityPatterns on PlanEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanEntity value)  $default,){
final _that = this;
switch (_that) {
case _PlanEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanEntity value)?  $default,){
final _that = this;
switch (_that) {
case _PlanEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String priceDisplay,  String? trialDescription)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanEntity() when $default != null:
return $default(_that.id,_that.title,_that.priceDisplay,_that.trialDescription);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String priceDisplay,  String? trialDescription)  $default,) {final _that = this;
switch (_that) {
case _PlanEntity():
return $default(_that.id,_that.title,_that.priceDisplay,_that.trialDescription);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String priceDisplay,  String? trialDescription)?  $default,) {final _that = this;
switch (_that) {
case _PlanEntity() when $default != null:
return $default(_that.id,_that.title,_that.priceDisplay,_that.trialDescription);case _:
  return null;

}
}

}

/// @nodoc


class _PlanEntity implements PlanEntity {
  const _PlanEntity({required this.id, required this.title, required this.priceDisplay, this.trialDescription});
  

@override final  String id;
@override final  String title;
@override final  String priceDisplay;
@override final  String? trialDescription;

/// Create a copy of PlanEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanEntityCopyWith<_PlanEntity> get copyWith => __$PlanEntityCopyWithImpl<_PlanEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.priceDisplay, priceDisplay) || other.priceDisplay == priceDisplay)&&(identical(other.trialDescription, trialDescription) || other.trialDescription == trialDescription));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,priceDisplay,trialDescription);
}

@override
String toString() {
    return 'PlanEntity(id: $id, title: $title, priceDisplay: $priceDisplay, trialDescription: $trialDescription)';
}


}

/// @nodoc
abstract mixin class _$PlanEntityCopyWith<$Res> implements $PlanEntityCopyWith<$Res> {
  factory _$PlanEntityCopyWith(_PlanEntity value, $Res Function(_PlanEntity) _then) = __$PlanEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String priceDisplay, String? trialDescription
});




}
/// @nodoc
class __$PlanEntityCopyWithImpl<$Res>
    implements _$PlanEntityCopyWith<$Res> {
  __$PlanEntityCopyWithImpl(this._self, this._then);

  final _PlanEntity _self;
  final $Res Function(_PlanEntity) _then;

/// Create a copy of PlanEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? priceDisplay = null,Object? trialDescription = freezed,}) {
  return _then(_PlanEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,priceDisplay: null == priceDisplay ? _self.priceDisplay : priceDisplay // ignore: cast_nullable_to_non_nullable
as String,trialDescription: freezed == trialDescription ? _self.trialDescription : trialDescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
