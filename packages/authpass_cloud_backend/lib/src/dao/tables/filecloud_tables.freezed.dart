// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filecloud_tables.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleanupStats {

 int get timeMs; int get count; VersionSignificance get versionSignificance;
/// Create a copy of CleanupStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanupStatsCopyWith<CleanupStats> get copyWith => _$CleanupStatsCopyWithImpl<CleanupStats>(this as CleanupStats, _$identity);

  /// Serializes this CleanupStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CleanupStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanupStats&&(identical(other.timeMs, _this.timeMs) || other.timeMs == _this.timeMs)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.versionSignificance, _this.versionSignificance) || other.versionSignificance == _this.versionSignificance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CleanupStats;
  return Object.hash(runtimeType,_this.timeMs,_this.count,_this.versionSignificance);
}

@override
String toString() {
  final _this = this as CleanupStats;
  return 'CleanupStats(timeMs: ${_this.timeMs}, count: ${_this.count}, versionSignificance: ${_this.versionSignificance})';
}


}

/// @nodoc
abstract mixin class $CleanupStatsCopyWith<$Res>  {
  factory $CleanupStatsCopyWith(CleanupStats value, $Res Function(CleanupStats) _then) = _$CleanupStatsCopyWithImpl;
@useResult
$Res call({
 int timeMs, int count, VersionSignificance versionSignificance
});




}
/// @nodoc
class _$CleanupStatsCopyWithImpl<$Res>
    implements $CleanupStatsCopyWith<$Res> {
  _$CleanupStatsCopyWithImpl(this._self, this._then);

  final CleanupStats _self;
  final $Res Function(CleanupStats) _then;

/// Create a copy of CleanupStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timeMs = null,Object? count = null,Object? versionSignificance = null,}) {
  return _then(CleanupStats(
timeMs: null == timeMs ? _self.timeMs : timeMs // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,versionSignificance: null == versionSignificance ? _self.versionSignificance : versionSignificance // ignore: cast_nullable_to_non_nullable
as VersionSignificance,
  ));
}

}


/// Adds pattern-matching-related methods to [CleanupStats].
extension CleanupStatsPatterns on CleanupStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleanupStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleanupStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleanupStats value)  $default,){
final _that = this;
switch (_that) {
case _CleanupStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleanupStats value)?  $default,){
final _that = this;
switch (_that) {
case _CleanupStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int timeMs,  int count,  VersionSignificance versionSignificance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleanupStats() when $default != null:
return $default(_that.timeMs,_that.count,_that.versionSignificance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int timeMs,  int count,  VersionSignificance versionSignificance)  $default,) {final _that = this;
switch (_that) {
case _CleanupStats():
return $default(_that.timeMs,_that.count,_that.versionSignificance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int timeMs,  int count,  VersionSignificance versionSignificance)?  $default,) {final _that = this;
switch (_that) {
case _CleanupStats() when $default != null:
return $default(_that.timeMs,_that.count,_that.versionSignificance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleanupStats implements CleanupStats {
  const _CleanupStats({required this.timeMs, required this.count, required this.versionSignificance});
  factory _CleanupStats.fromJson(Map<String, dynamic> json) => _$CleanupStatsFromJson(json);

@override final  int timeMs;
@override final  int count;
@override final  VersionSignificance versionSignificance;

/// Create a copy of CleanupStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleanupStatsCopyWith<_CleanupStats> get copyWith => __$CleanupStatsCopyWithImpl<_CleanupStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleanupStatsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleanupStats&&(identical(other.timeMs, timeMs) || other.timeMs == timeMs)&&(identical(other.count, count) || other.count == count)&&(identical(other.versionSignificance, versionSignificance) || other.versionSignificance == versionSignificance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,timeMs,count,versionSignificance);
}

@override
String toString() {
    return 'CleanupStats(timeMs: $timeMs, count: $count, versionSignificance: $versionSignificance)';
}


}

/// @nodoc
abstract mixin class _$CleanupStatsCopyWith<$Res> implements $CleanupStatsCopyWith<$Res> {
  factory _$CleanupStatsCopyWith(_CleanupStats value, $Res Function(_CleanupStats) _then) = __$CleanupStatsCopyWithImpl;
@override @useResult
$Res call({
 int timeMs, int count, VersionSignificance versionSignificance
});




}
/// @nodoc
class __$CleanupStatsCopyWithImpl<$Res>
    implements _$CleanupStatsCopyWith<$Res> {
  __$CleanupStatsCopyWithImpl(this._self, this._then);

  final _CleanupStats _self;
  final $Res Function(_CleanupStats) _then;

/// Create a copy of CleanupStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timeMs = null,Object? count = null,Object? versionSignificance = null,}) {
  return _then(_CleanupStats(
timeMs: null == timeMs ? _self.timeMs : timeMs // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,versionSignificance: null == versionSignificance ? _self.versionSignificance : versionSignificance // ignore: cast_nullable_to_non_nullable
as VersionSignificance,
  ));
}


}

/// @nodoc
mixin _$FileContentDebug {

 DateTime get createdAt; VersionSignificance? get versionSignificance; int get contentCount;
/// Create a copy of FileContentDebug
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileContentDebugCopyWith<FileContentDebug> get copyWith => _$FileContentDebugCopyWithImpl<FileContentDebug>(this as FileContentDebug, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FileContentDebug;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileContentDebug&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.versionSignificance, _this.versionSignificance) || other.versionSignificance == _this.versionSignificance)&&(identical(other.contentCount, _this.contentCount) || other.contentCount == _this.contentCount));
}


@override
int get hashCode {
  final _this = this as FileContentDebug;
  return Object.hash(runtimeType,_this.createdAt,_this.versionSignificance,_this.contentCount);
}

@override
String toString() {
  final _this = this as FileContentDebug;
  return 'FileContentDebug(createdAt: ${_this.createdAt}, versionSignificance: ${_this.versionSignificance}, contentCount: ${_this.contentCount})';
}


}

/// @nodoc
abstract mixin class $FileContentDebugCopyWith<$Res>  {
  factory $FileContentDebugCopyWith(FileContentDebug value, $Res Function(FileContentDebug) _then) = _$FileContentDebugCopyWithImpl;
@useResult
$Res call({
 DateTime createdAt, VersionSignificance? versionSignificance, int contentCount
});




}
/// @nodoc
class _$FileContentDebugCopyWithImpl<$Res>
    implements $FileContentDebugCopyWith<$Res> {
  _$FileContentDebugCopyWithImpl(this._self, this._then);

  final FileContentDebug _self;
  final $Res Function(FileContentDebug) _then;

/// Create a copy of FileContentDebug
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdAt = null,Object? versionSignificance = freezed,Object? contentCount = null,}) {
  return _then(FileContentDebug(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,versionSignificance: freezed == versionSignificance ? _self.versionSignificance : versionSignificance // ignore: cast_nullable_to_non_nullable
as VersionSignificance?,contentCount: null == contentCount ? _self.contentCount : contentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FileContentDebug].
extension FileContentDebugPatterns on FileContentDebug {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FileContentDebug value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FileContentDebug() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FileContentDebug value)  $default,){
final _that = this;
switch (_that) {
case _FileContentDebug():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FileContentDebug value)?  $default,){
final _that = this;
switch (_that) {
case _FileContentDebug() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime createdAt,  VersionSignificance? versionSignificance,  int contentCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FileContentDebug() when $default != null:
return $default(_that.createdAt,_that.versionSignificance,_that.contentCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime createdAt,  VersionSignificance? versionSignificance,  int contentCount)  $default,) {final _that = this;
switch (_that) {
case _FileContentDebug():
return $default(_that.createdAt,_that.versionSignificance,_that.contentCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime createdAt,  VersionSignificance? versionSignificance,  int contentCount)?  $default,) {final _that = this;
switch (_that) {
case _FileContentDebug() when $default != null:
return $default(_that.createdAt,_that.versionSignificance,_that.contentCount);case _:
  return null;

}
}

}

/// @nodoc


class _FileContentDebug implements FileContentDebug {
  const _FileContentDebug({required this.createdAt, required this.versionSignificance, required this.contentCount});
  

@override final  DateTime createdAt;
@override final  VersionSignificance? versionSignificance;
@override final  int contentCount;

/// Create a copy of FileContentDebug
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FileContentDebugCopyWith<_FileContentDebug> get copyWith => __$FileContentDebugCopyWithImpl<_FileContentDebug>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FileContentDebug&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.versionSignificance, versionSignificance) || other.versionSignificance == versionSignificance)&&(identical(other.contentCount, contentCount) || other.contentCount == contentCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,createdAt,versionSignificance,contentCount);
}

@override
String toString() {
    return 'FileContentDebug(createdAt: $createdAt, versionSignificance: $versionSignificance, contentCount: $contentCount)';
}


}

/// @nodoc
abstract mixin class _$FileContentDebugCopyWith<$Res> implements $FileContentDebugCopyWith<$Res> {
  factory _$FileContentDebugCopyWith(_FileContentDebug value, $Res Function(_FileContentDebug) _then) = __$FileContentDebugCopyWithImpl;
@override @useResult
$Res call({
 DateTime createdAt, VersionSignificance? versionSignificance, int contentCount
});




}
/// @nodoc
class __$FileContentDebugCopyWithImpl<$Res>
    implements _$FileContentDebugCopyWith<$Res> {
  __$FileContentDebugCopyWithImpl(this._self, this._then);

  final _FileContentDebug _self;
  final $Res Function(_FileContentDebug) _then;

/// Create a copy of FileContentDebug
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdAt = null,Object? versionSignificance = freezed,Object? contentCount = null,}) {
  return _then(_FileContentDebug(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,versionSignificance: freezed == versionSignificance ? _self.versionSignificance : versionSignificance // ignore: cast_nullable_to_non_nullable
as VersionSignificance?,contentCount: null == contentCount ? _self.contentCount : contentCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CleanupStatsLog {

 int get timeMs; int get cleanupCount; List<CleanupStats> get cleanupStats;
/// Create a copy of CleanupStatsLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanupStatsLogCopyWith<CleanupStatsLog> get copyWith => _$CleanupStatsLogCopyWithImpl<CleanupStatsLog>(this as CleanupStatsLog, _$identity);

  /// Serializes this CleanupStatsLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CleanupStatsLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanupStatsLog&&(identical(other.timeMs, _this.timeMs) || other.timeMs == _this.timeMs)&&(identical(other.cleanupCount, _this.cleanupCount) || other.cleanupCount == _this.cleanupCount)&&const DeepCollectionEquality().equals(other.cleanupStats, _this.cleanupStats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CleanupStatsLog;
  return Object.hash(runtimeType,_this.timeMs,_this.cleanupCount,const DeepCollectionEquality().hash(_this.cleanupStats));
}

@override
String toString() {
  final _this = this as CleanupStatsLog;
  return 'CleanupStatsLog(timeMs: ${_this.timeMs}, cleanupCount: ${_this.cleanupCount}, cleanupStats: ${_this.cleanupStats})';
}


}

/// @nodoc
abstract mixin class $CleanupStatsLogCopyWith<$Res>  {
  factory $CleanupStatsLogCopyWith(CleanupStatsLog value, $Res Function(CleanupStatsLog) _then) = _$CleanupStatsLogCopyWithImpl;
@useResult
$Res call({
 int timeMs, int cleanupCount, List<CleanupStats> cleanupStats
});




}
/// @nodoc
class _$CleanupStatsLogCopyWithImpl<$Res>
    implements $CleanupStatsLogCopyWith<$Res> {
  _$CleanupStatsLogCopyWithImpl(this._self, this._then);

  final CleanupStatsLog _self;
  final $Res Function(CleanupStatsLog) _then;

/// Create a copy of CleanupStatsLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timeMs = null,Object? cleanupCount = null,Object? cleanupStats = null,}) {
  return _then(CleanupStatsLog(
timeMs: null == timeMs ? _self.timeMs : timeMs // ignore: cast_nullable_to_non_nullable
as int,cleanupCount: null == cleanupCount ? _self.cleanupCount : cleanupCount // ignore: cast_nullable_to_non_nullable
as int,cleanupStats: null == cleanupStats ? _self.cleanupStats : cleanupStats // ignore: cast_nullable_to_non_nullable
as List<CleanupStats>,
  ));
}

}


/// Adds pattern-matching-related methods to [CleanupStatsLog].
extension CleanupStatsLogPatterns on CleanupStatsLog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleanupStatsLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleanupStatsLog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleanupStatsLog value)  $default,){
final _that = this;
switch (_that) {
case _CleanupStatsLog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleanupStatsLog value)?  $default,){
final _that = this;
switch (_that) {
case _CleanupStatsLog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int timeMs,  int cleanupCount,  List<CleanupStats> cleanupStats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleanupStatsLog() when $default != null:
return $default(_that.timeMs,_that.cleanupCount,_that.cleanupStats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int timeMs,  int cleanupCount,  List<CleanupStats> cleanupStats)  $default,) {final _that = this;
switch (_that) {
case _CleanupStatsLog():
return $default(_that.timeMs,_that.cleanupCount,_that.cleanupStats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int timeMs,  int cleanupCount,  List<CleanupStats> cleanupStats)?  $default,) {final _that = this;
switch (_that) {
case _CleanupStatsLog() when $default != null:
return $default(_that.timeMs,_that.cleanupCount,_that.cleanupStats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleanupStatsLog extends CleanupStatsLog {
  const _CleanupStatsLog({required this.timeMs, required this.cleanupCount, required  List<CleanupStats> cleanupStats}): _cleanupStats = cleanupStats,super._();
  factory _CleanupStatsLog.fromJson(Map<String, dynamic> json) => _$CleanupStatsLogFromJson(json);

@override final  int timeMs;
@override final  int cleanupCount;
 final  List<CleanupStats> _cleanupStats;
@override List<CleanupStats> get cleanupStats {
  if (_cleanupStats is EqualUnmodifiableListView) return _cleanupStats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cleanupStats);
}


/// Create a copy of CleanupStatsLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleanupStatsLogCopyWith<_CleanupStatsLog> get copyWith => __$CleanupStatsLogCopyWithImpl<_CleanupStatsLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleanupStatsLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleanupStatsLog&&(identical(other.timeMs, timeMs) || other.timeMs == timeMs)&&(identical(other.cleanupCount, cleanupCount) || other.cleanupCount == cleanupCount)&&const DeepCollectionEquality().equals(other.cleanupStats, _cleanupStats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,timeMs,cleanupCount,const DeepCollectionEquality().hash(_cleanupStats));
}

@override
String toString() {
    return 'CleanupStatsLog(timeMs: $timeMs, cleanupCount: $cleanupCount, cleanupStats: $cleanupStats)';
}


}

/// @nodoc
abstract mixin class _$CleanupStatsLogCopyWith<$Res> implements $CleanupStatsLogCopyWith<$Res> {
  factory _$CleanupStatsLogCopyWith(_CleanupStatsLog value, $Res Function(_CleanupStatsLog) _then) = __$CleanupStatsLogCopyWithImpl;
@override @useResult
$Res call({
 int timeMs, int cleanupCount, List<CleanupStats> cleanupStats
});




}
/// @nodoc
class __$CleanupStatsLogCopyWithImpl<$Res>
    implements _$CleanupStatsLogCopyWith<$Res> {
  __$CleanupStatsLogCopyWithImpl(this._self, this._then);

  final _CleanupStatsLog _self;
  final $Res Function(_CleanupStatsLog) _then;

/// Create a copy of CleanupStatsLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timeMs = null,Object? cleanupCount = null,Object? cleanupStats = null,}) {
  return _then(_CleanupStatsLog(
timeMs: null == timeMs ? _self.timeMs : timeMs // ignore: cast_nullable_to_non_nullable
as int,cleanupCount: null == cleanupCount ? _self.cleanupCount : cleanupCount // ignore: cast_nullable_to_non_nullable
as int,cleanupStats: null == cleanupStats ? _self._cleanupStats : cleanupStats // ignore: cast_nullable_to_non_nullable
as List<CleanupStats>,
  ));
}


}

// dart format on
