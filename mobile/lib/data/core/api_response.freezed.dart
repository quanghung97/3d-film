// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApiResponse<T> {

 bool get success; String get message; T? get data; ApiPaginationMeta? get meta; ApiError? get error;
/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiResponseCopyWith<T, ApiResponse<T>> get copyWith => _$ApiResponseCopyWithImpl<T, ApiResponse<T>>(this as ApiResponse<T>, _$identity);

  /// Serializes this ApiResponse to a JSON map.
  Map<String, dynamic> toJson(Object? Function(T) toJsonT);


@override
bool operator ==(Object other) {
  final _this = this as ApiResponse<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiResponse<T>&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.meta, _this.meta) || other.meta == _this.meta)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiResponse<T>;
  return Object.hash(runtimeType,_this.success,_this.message,const DeepCollectionEquality().hash(_this.data),_this.meta,_this.error);
}

@override
String toString() {
  final _this = this as ApiResponse<T>;
  return 'ApiResponse<$T>(success: ${_this.success}, message: ${_this.message}, data: ${_this.data}, meta: ${_this.meta}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ApiResponseCopyWith<T,$Res>  {
  factory $ApiResponseCopyWith(ApiResponse<T> value, $Res Function(ApiResponse<T>) _then) = _$ApiResponseCopyWithImpl;
@useResult
$Res call({
 bool success, String message, T? data, ApiPaginationMeta? meta, ApiError? error
});


$ApiPaginationMetaCopyWith<$Res>? get meta;$ApiErrorCopyWith<$Res>? get error;

}
/// @nodoc
class _$ApiResponseCopyWithImpl<T,$Res>
    implements $ApiResponseCopyWith<T, $Res> {
  _$ApiResponseCopyWithImpl(this._self, this._then);

  final ApiResponse<T> _self;
  final $Res Function(ApiResponse<T>) _then;

/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = null,Object? message = null,Object? data = freezed,Object? meta = freezed,Object? error = freezed,}) {
  return _then(ApiResponse(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as T?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ApiPaginationMeta?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiError?,
  ));
}
/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiPaginationMetaCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $ApiPaginationMetaCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApiErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [ApiResponse].
extension ApiResponsePatterns<T> on ApiResponse<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiResponse<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiResponse<T> value)  $default,){
final _that = this;
switch (_that) {
case _ApiResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiResponse<T> value)?  $default,){
final _that = this;
switch (_that) {
case _ApiResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool success,  String message,  T? data,  ApiPaginationMeta? meta,  ApiError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiResponse() when $default != null:
return $default(_that.success,_that.message,_that.data,_that.meta,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool success,  String message,  T? data,  ApiPaginationMeta? meta,  ApiError? error)  $default,) {final _that = this;
switch (_that) {
case _ApiResponse():
return $default(_that.success,_that.message,_that.data,_that.meta,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool success,  String message,  T? data,  ApiPaginationMeta? meta,  ApiError? error)?  $default,) {final _that = this;
switch (_that) {
case _ApiResponse() when $default != null:
return $default(_that.success,_that.message,_that.data,_that.meta,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class _ApiResponse<T> implements ApiResponse<T> {
  const _ApiResponse({required this.success, required this.message, this.data, this.meta, this.error});
  factory _ApiResponse.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$ApiResponseFromJson(json,fromJsonT);

@override final  bool success;
@override final  String message;
@override final  T? data;
@override final  ApiPaginationMeta? meta;
@override final  ApiError? error;

/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiResponseCopyWith<T, _ApiResponse<T>> get copyWith => __$ApiResponseCopyWithImpl<T, _ApiResponse<T>>(this, _$identity);

@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$ApiResponseToJson<T>(this, toJsonT);
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiResponse<T>&&(identical(other.success, success) || other.success == success)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.data, data)&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success,message,const DeepCollectionEquality().hash(data),meta,error);
}

@override
String toString() {
    return 'ApiResponse<$T>(success: $success, message: $message, data: $data, meta: $meta, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ApiResponseCopyWith<T,$Res> implements $ApiResponseCopyWith<T, $Res> {
  factory _$ApiResponseCopyWith(_ApiResponse<T> value, $Res Function(_ApiResponse<T>) _then) = __$ApiResponseCopyWithImpl;
@override @useResult
$Res call({
 bool success, String message, T? data, ApiPaginationMeta? meta, ApiError? error
});


@override $ApiPaginationMetaCopyWith<$Res>? get meta;@override $ApiErrorCopyWith<$Res>? get error;

}
/// @nodoc
class __$ApiResponseCopyWithImpl<T,$Res>
    implements _$ApiResponseCopyWith<T, $Res> {
  __$ApiResponseCopyWithImpl(this._self, this._then);

  final _ApiResponse<T> _self;
  final $Res Function(_ApiResponse<T>) _then;

/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = null,Object? message = null,Object? data = freezed,Object? meta = freezed,Object? error = freezed,}) {
  return _then(_ApiResponse<T>(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as T?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ApiPaginationMeta?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiError?,
  ));
}

/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiPaginationMetaCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $ApiPaginationMetaCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of ApiResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApiErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// @nodoc
mixin _$ApiPaginationMeta {

/// Maximum number of rows requested in either pagination mode.
 int get limit;/// Whether a later page exists.
 bool get hasNextPage;/// Whether an earlier page exists.
 bool get hasPrevPage;/// Offset page number; null for cursor pagination.
 int? get page;/// Total count when the backend computes it; cursor mode may omit it.
 int? get total;/// Offset page count; null for cursor pagination.
 int? get totalPages;/// First cursor token; null for offset pagination or an empty page.
 String? get startCursor;/// Last cursor token; null for offset pagination or an empty page.
 String? get endCursor;
/// Create a copy of ApiPaginationMeta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiPaginationMetaCopyWith<ApiPaginationMeta> get copyWith => _$ApiPaginationMetaCopyWithImpl<ApiPaginationMeta>(this as ApiPaginationMeta, _$identity);

  /// Serializes this ApiPaginationMeta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiPaginationMeta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiPaginationMeta&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.hasPrevPage, _this.hasPrevPage) || other.hasPrevPage == _this.hasPrevPage)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.startCursor, _this.startCursor) || other.startCursor == _this.startCursor)&&(identical(other.endCursor, _this.endCursor) || other.endCursor == _this.endCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiPaginationMeta;
  return Object.hash(runtimeType,_this.limit,_this.hasNextPage,_this.hasPrevPage,_this.page,_this.total,_this.totalPages,_this.startCursor,_this.endCursor);
}

@override
String toString() {
  final _this = this as ApiPaginationMeta;
  return 'ApiPaginationMeta(limit: ${_this.limit}, hasNextPage: ${_this.hasNextPage}, hasPrevPage: ${_this.hasPrevPage}, page: ${_this.page}, total: ${_this.total}, totalPages: ${_this.totalPages}, startCursor: ${_this.startCursor}, endCursor: ${_this.endCursor})';
}


}

/// @nodoc
abstract mixin class $ApiPaginationMetaCopyWith<$Res>  {
  factory $ApiPaginationMetaCopyWith(ApiPaginationMeta value, $Res Function(ApiPaginationMeta) _then) = _$ApiPaginationMetaCopyWithImpl;
@useResult
$Res call({
 int limit, bool hasNextPage, bool hasPrevPage, int? page, int? total, int? totalPages, String? startCursor, String? endCursor
});




}
/// @nodoc
class _$ApiPaginationMetaCopyWithImpl<$Res>
    implements $ApiPaginationMetaCopyWith<$Res> {
  _$ApiPaginationMetaCopyWithImpl(this._self, this._then);

  final ApiPaginationMeta _self;
  final $Res Function(ApiPaginationMeta) _then;

/// Create a copy of ApiPaginationMeta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? hasNextPage = null,Object? hasPrevPage = null,Object? page = freezed,Object? total = freezed,Object? totalPages = freezed,Object? startCursor = freezed,Object? endCursor = freezed,}) {
  return _then(ApiPaginationMeta(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPrevPage: null == hasPrevPage ? _self.hasPrevPage : hasPrevPage // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,totalPages: freezed == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int?,startCursor: freezed == startCursor ? _self.startCursor : startCursor // ignore: cast_nullable_to_non_nullable
as String?,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiPaginationMeta].
extension ApiPaginationMetaPatterns on ApiPaginationMeta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiPaginationMeta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiPaginationMeta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiPaginationMeta value)  $default,){
final _that = this;
switch (_that) {
case _ApiPaginationMeta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiPaginationMeta value)?  $default,){
final _that = this;
switch (_that) {
case _ApiPaginationMeta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  bool hasNextPage,  bool hasPrevPage,  int? page,  int? total,  int? totalPages,  String? startCursor,  String? endCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiPaginationMeta() when $default != null:
return $default(_that.limit,_that.hasNextPage,_that.hasPrevPage,_that.page,_that.total,_that.totalPages,_that.startCursor,_that.endCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  bool hasNextPage,  bool hasPrevPage,  int? page,  int? total,  int? totalPages,  String? startCursor,  String? endCursor)  $default,) {final _that = this;
switch (_that) {
case _ApiPaginationMeta():
return $default(_that.limit,_that.hasNextPage,_that.hasPrevPage,_that.page,_that.total,_that.totalPages,_that.startCursor,_that.endCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  bool hasNextPage,  bool hasPrevPage,  int? page,  int? total,  int? totalPages,  String? startCursor,  String? endCursor)?  $default,) {final _that = this;
switch (_that) {
case _ApiPaginationMeta() when $default != null:
return $default(_that.limit,_that.hasNextPage,_that.hasPrevPage,_that.page,_that.total,_that.totalPages,_that.startCursor,_that.endCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiPaginationMeta implements ApiPaginationMeta {
  const _ApiPaginationMeta({required this.limit, required this.hasNextPage, required this.hasPrevPage, this.page, this.total, this.totalPages, this.startCursor, this.endCursor});
  factory _ApiPaginationMeta.fromJson(Map<String, dynamic> json) => _$ApiPaginationMetaFromJson(json);

/// Maximum number of rows requested in either pagination mode.
@override final  int limit;
/// Whether a later page exists.
@override final  bool hasNextPage;
/// Whether an earlier page exists.
@override final  bool hasPrevPage;
/// Offset page number; null for cursor pagination.
@override final  int? page;
/// Total count when the backend computes it; cursor mode may omit it.
@override final  int? total;
/// Offset page count; null for cursor pagination.
@override final  int? totalPages;
/// First cursor token; null for offset pagination or an empty page.
@override final  String? startCursor;
/// Last cursor token; null for offset pagination or an empty page.
@override final  String? endCursor;

/// Create a copy of ApiPaginationMeta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiPaginationMetaCopyWith<_ApiPaginationMeta> get copyWith => __$ApiPaginationMetaCopyWithImpl<_ApiPaginationMeta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiPaginationMetaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiPaginationMeta&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.hasPrevPage, hasPrevPage) || other.hasPrevPage == hasPrevPage)&&(identical(other.page, page) || other.page == page)&&(identical(other.total, total) || other.total == total)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.startCursor, startCursor) || other.startCursor == startCursor)&&(identical(other.endCursor, endCursor) || other.endCursor == endCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,limit,hasNextPage,hasPrevPage,page,total,totalPages,startCursor,endCursor);
}

@override
String toString() {
    return 'ApiPaginationMeta(limit: $limit, hasNextPage: $hasNextPage, hasPrevPage: $hasPrevPage, page: $page, total: $total, totalPages: $totalPages, startCursor: $startCursor, endCursor: $endCursor)';
}


}

/// @nodoc
abstract mixin class _$ApiPaginationMetaCopyWith<$Res> implements $ApiPaginationMetaCopyWith<$Res> {
  factory _$ApiPaginationMetaCopyWith(_ApiPaginationMeta value, $Res Function(_ApiPaginationMeta) _then) = __$ApiPaginationMetaCopyWithImpl;
@override @useResult
$Res call({
 int limit, bool hasNextPage, bool hasPrevPage, int? page, int? total, int? totalPages, String? startCursor, String? endCursor
});




}
/// @nodoc
class __$ApiPaginationMetaCopyWithImpl<$Res>
    implements _$ApiPaginationMetaCopyWith<$Res> {
  __$ApiPaginationMetaCopyWithImpl(this._self, this._then);

  final _ApiPaginationMeta _self;
  final $Res Function(_ApiPaginationMeta) _then;

/// Create a copy of ApiPaginationMeta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? hasNextPage = null,Object? hasPrevPage = null,Object? page = freezed,Object? total = freezed,Object? totalPages = freezed,Object? startCursor = freezed,Object? endCursor = freezed,}) {
  return _then(_ApiPaginationMeta(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPrevPage: null == hasPrevPage ? _self.hasPrevPage : hasPrevPage // ignore: cast_nullable_to_non_nullable
as bool,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,totalPages: freezed == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int?,startCursor: freezed == startCursor ? _self.startCursor : startCursor // ignore: cast_nullable_to_non_nullable
as String?,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ApiError {

 String get code;/// Per-field validation messages, keyed by request field name.
 Map<String, List<String>> get fields;/// Machine-readable values the error code implies, e.g. AUTH-004 carries
/// `lockedUntil` so the locked journal screen can count down without
/// parsing the localized message. Empty when the backend sent no args.
///
/// Kept separate from [fields], which is typed as lists of strings — the
/// backend deliberately does not put scalars there (see
/// `backend/src/common/filters/index.ts`).
 Map<String, dynamic> get meta;
/// Create a copy of ApiError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiErrorCopyWith<ApiError> get copyWith => _$ApiErrorCopyWithImpl<ApiError>(this as ApiError, _$identity);

  /// Serializes this ApiError to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiError&&(identical(other.code, _this.code) || other.code == _this.code)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&const DeepCollectionEquality().equals(other.meta, _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiError;
  return Object.hash(runtimeType,_this.code,const DeepCollectionEquality().hash(_this.fields),const DeepCollectionEquality().hash(_this.meta));
}

@override
String toString() {
  final _this = this as ApiError;
  return 'ApiError(code: ${_this.code}, fields: ${_this.fields}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $ApiErrorCopyWith<$Res>  {
  factory $ApiErrorCopyWith(ApiError value, $Res Function(ApiError) _then) = _$ApiErrorCopyWithImpl;
@useResult
$Res call({
 String code, Map<String, List<String>> fields, Map<String, dynamic> meta
});




}
/// @nodoc
class _$ApiErrorCopyWithImpl<$Res>
    implements $ApiErrorCopyWith<$Res> {
  _$ApiErrorCopyWithImpl(this._self, this._then);

  final ApiError _self;
  final $Res Function(ApiError) _then;

/// Create a copy of ApiError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? fields = null,Object? meta = null,}) {
  return _then(ApiError(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiError].
extension ApiErrorPatterns on ApiError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiError() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiError value)  $default,){
final _that = this;
switch (_that) {
case _ApiError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiError value)?  $default,){
final _that = this;
switch (_that) {
case _ApiError() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  Map<String, List<String>> fields,  Map<String, dynamic> meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiError() when $default != null:
return $default(_that.code,_that.fields,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  Map<String, List<String>> fields,  Map<String, dynamic> meta)  $default,) {final _that = this;
switch (_that) {
case _ApiError():
return $default(_that.code,_that.fields,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  Map<String, List<String>> fields,  Map<String, dynamic> meta)?  $default,) {final _that = this;
switch (_that) {
case _ApiError() when $default != null:
return $default(_that.code,_that.fields,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiError implements ApiError {
  const _ApiError({required this.code,  Map<String, List<String>> fields = const <String, List<String>>{},  Map<String, dynamic> meta = const <String, dynamic>{}}): _fields = fields,_meta = meta;
  factory _ApiError.fromJson(Map<String, dynamic> json) => _$ApiErrorFromJson(json);

@override final  String code;
/// Per-field validation messages, keyed by request field name.
 final  Map<String, List<String>> _fields;
/// Per-field validation messages, keyed by request field name.
@override@JsonKey() Map<String, List<String>> get fields {
  if (_fields is EqualUnmodifiableMapView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fields);
}

/// Machine-readable values the error code implies, e.g. AUTH-004 carries
/// `lockedUntil` so the locked journal screen can count down without
/// parsing the localized message. Empty when the backend sent no args.
///
/// Kept separate from [fields], which is typed as lists of strings — the
/// backend deliberately does not put scalars there (see
/// `backend/src/common/filters/index.ts`).
 final  Map<String, dynamic> _meta;
/// Machine-readable values the error code implies, e.g. AUTH-004 carries
/// `lockedUntil` so the locked journal screen can count down without
/// parsing the localized message. Empty when the backend sent no args.
///
/// Kept separate from [fields], which is typed as lists of strings — the
/// backend deliberately does not put scalars there (see
/// `backend/src/common/filters/index.ts`).
@override@JsonKey() Map<String, dynamic> get meta {
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meta);
}


/// Create a copy of ApiError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorCopyWith<_ApiError> get copyWith => __$ApiErrorCopyWithImpl<_ApiError>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiErrorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiError&&(identical(other.code, code) || other.code == code)&&const DeepCollectionEquality().equals(other.fields, _fields)&&const DeepCollectionEquality().equals(other.meta, _meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,const DeepCollectionEquality().hash(_fields),const DeepCollectionEquality().hash(_meta));
}

@override
String toString() {
    return 'ApiError(code: $code, fields: $fields, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$ApiErrorCopyWith<$Res> implements $ApiErrorCopyWith<$Res> {
  factory _$ApiErrorCopyWith(_ApiError value, $Res Function(_ApiError) _then) = __$ApiErrorCopyWithImpl;
@override @useResult
$Res call({
 String code, Map<String, List<String>> fields, Map<String, dynamic> meta
});




}
/// @nodoc
class __$ApiErrorCopyWithImpl<$Res>
    implements _$ApiErrorCopyWith<$Res> {
  __$ApiErrorCopyWithImpl(this._self, this._then);

  final _ApiError _self;
  final $Res Function(_ApiError) _then;

/// Create a copy of ApiError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? fields = null,Object? meta = null,}) {
  return _then(_ApiError(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,meta: null == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
