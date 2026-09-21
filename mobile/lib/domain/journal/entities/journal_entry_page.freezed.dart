// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_entry_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JournalEntryPage {

/// Entries in server response order (newest first).
 List<JournalEntry> get entries;/// 1-based page number requested.
 int get page;/// Maximum number of entries requested per page.
 int get limit;/// Total matching entry count, when the backend computes it.
 int? get total;/// Total page count, when the backend computes it.
 int? get totalPages;/// Whether a later page exists.
 bool get hasNextPage;/// Whether an earlier page exists.
 bool get hasPrevPage;
/// Create a copy of JournalEntryPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEntryPageCopyWith<JournalEntryPage> get copyWith => _$JournalEntryPageCopyWithImpl<JournalEntryPage>(this as JournalEntryPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalEntryPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEntryPage&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.hasPrevPage, _this.hasPrevPage) || other.hasPrevPage == _this.hasPrevPage));
}


@override
int get hashCode {
  final _this = this as JournalEntryPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.page,_this.limit,_this.total,_this.totalPages,_this.hasNextPage,_this.hasPrevPage);
}

@override
String toString() {
  final _this = this as JournalEntryPage;
  return 'JournalEntryPage(entries: ${_this.entries}, page: ${_this.page}, limit: ${_this.limit}, total: ${_this.total}, totalPages: ${_this.totalPages}, hasNextPage: ${_this.hasNextPage}, hasPrevPage: ${_this.hasPrevPage})';
}


}

/// @nodoc
abstract mixin class $JournalEntryPageCopyWith<$Res>  {
  factory $JournalEntryPageCopyWith(JournalEntryPage value, $Res Function(JournalEntryPage) _then) = _$JournalEntryPageCopyWithImpl;
@useResult
$Res call({
 List<JournalEntry> entries, int page, int limit, int? total, int? totalPages, bool hasNextPage, bool hasPrevPage
});




}
/// @nodoc
class _$JournalEntryPageCopyWithImpl<$Res>
    implements $JournalEntryPageCopyWith<$Res> {
  _$JournalEntryPageCopyWithImpl(this._self, this._then);

  final JournalEntryPage _self;
  final $Res Function(JournalEntryPage) _then;

/// Create a copy of JournalEntryPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? page = null,Object? limit = null,Object? total = freezed,Object? totalPages = freezed,Object? hasNextPage = null,Object? hasPrevPage = null,}) {
  return _then(JournalEntryPage(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,totalPages: freezed == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPrevPage: null == hasPrevPage ? _self.hasPrevPage : hasPrevPage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalEntryPage].
extension JournalEntryPagePatterns on JournalEntryPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalEntryPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalEntryPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalEntryPage value)  $default,){
final _that = this;
switch (_that) {
case _JournalEntryPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalEntryPage value)?  $default,){
final _that = this;
switch (_that) {
case _JournalEntryPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<JournalEntry> entries,  int page,  int limit,  int? total,  int? totalPages,  bool hasNextPage,  bool hasPrevPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalEntryPage() when $default != null:
return $default(_that.entries,_that.page,_that.limit,_that.total,_that.totalPages,_that.hasNextPage,_that.hasPrevPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<JournalEntry> entries,  int page,  int limit,  int? total,  int? totalPages,  bool hasNextPage,  bool hasPrevPage)  $default,) {final _that = this;
switch (_that) {
case _JournalEntryPage():
return $default(_that.entries,_that.page,_that.limit,_that.total,_that.totalPages,_that.hasNextPage,_that.hasPrevPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<JournalEntry> entries,  int page,  int limit,  int? total,  int? totalPages,  bool hasNextPage,  bool hasPrevPage)?  $default,) {final _that = this;
switch (_that) {
case _JournalEntryPage() when $default != null:
return $default(_that.entries,_that.page,_that.limit,_that.total,_that.totalPages,_that.hasNextPage,_that.hasPrevPage);case _:
  return null;

}
}

}

/// @nodoc


class _JournalEntryPage implements JournalEntryPage {
  const _JournalEntryPage({required  List<JournalEntry> entries, required this.page, required this.limit, required this.total, required this.totalPages, required this.hasNextPage, required this.hasPrevPage}): _entries = entries;
  

/// Entries in server response order (newest first).
 final  List<JournalEntry> _entries;
/// Entries in server response order (newest first).
@override List<JournalEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// 1-based page number requested.
@override final  int page;
/// Maximum number of entries requested per page.
@override final  int limit;
/// Total matching entry count, when the backend computes it.
@override final  int? total;
/// Total page count, when the backend computes it.
@override final  int? totalPages;
/// Whether a later page exists.
@override final  bool hasNextPage;
/// Whether an earlier page exists.
@override final  bool hasPrevPage;

/// Create a copy of JournalEntryPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalEntryPageCopyWith<_JournalEntryPage> get copyWith => __$JournalEntryPageCopyWithImpl<_JournalEntryPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalEntryPage&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.total, total) || other.total == total)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.hasPrevPage, hasPrevPage) || other.hasPrevPage == hasPrevPage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),page,limit,total,totalPages,hasNextPage,hasPrevPage);
}

@override
String toString() {
    return 'JournalEntryPage(entries: $entries, page: $page, limit: $limit, total: $total, totalPages: $totalPages, hasNextPage: $hasNextPage, hasPrevPage: $hasPrevPage)';
}


}

/// @nodoc
abstract mixin class _$JournalEntryPageCopyWith<$Res> implements $JournalEntryPageCopyWith<$Res> {
  factory _$JournalEntryPageCopyWith(_JournalEntryPage value, $Res Function(_JournalEntryPage) _then) = __$JournalEntryPageCopyWithImpl;
@override @useResult
$Res call({
 List<JournalEntry> entries, int page, int limit, int? total, int? totalPages, bool hasNextPage, bool hasPrevPage
});




}
/// @nodoc
class __$JournalEntryPageCopyWithImpl<$Res>
    implements _$JournalEntryPageCopyWith<$Res> {
  __$JournalEntryPageCopyWithImpl(this._self, this._then);

  final _JournalEntryPage _self;
  final $Res Function(_JournalEntryPage) _then;

/// Create a copy of JournalEntryPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? page = null,Object? limit = null,Object? total = freezed,Object? totalPages = freezed,Object? hasNextPage = null,Object? hasPrevPage = null,}) {
  return _then(_JournalEntryPage(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,totalPages: freezed == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPrevPage: null == hasPrevPage ? _self.hasPrevPage : hasPrevPage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
