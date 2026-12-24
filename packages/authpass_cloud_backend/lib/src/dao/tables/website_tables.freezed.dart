// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'website_tables.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WebsiteEntity {

 String get id; String get url; String get urlCanonical;
/// Create a copy of WebsiteEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WebsiteEntityCopyWith<WebsiteEntity> get copyWith => _$WebsiteEntityCopyWithImpl<WebsiteEntity>(this as WebsiteEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WebsiteEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WebsiteEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.urlCanonical, _this.urlCanonical) || other.urlCanonical == _this.urlCanonical));
}


@override
int get hashCode {
  final _this = this as WebsiteEntity;
  return Object.hash(runtimeType,_this.id,_this.url,_this.urlCanonical);
}

@override
String toString() {
  final _this = this as WebsiteEntity;
  return 'WebsiteEntity(id: ${_this.id}, url: ${_this.url}, urlCanonical: ${_this.urlCanonical})';
}


}

/// @nodoc
abstract mixin class $WebsiteEntityCopyWith<$Res>  {
  factory $WebsiteEntityCopyWith(WebsiteEntity value, $Res Function(WebsiteEntity) _then) = _$WebsiteEntityCopyWithImpl;
@useResult
$Res call({
 String id, String url, String urlCanonical
});




}
/// @nodoc
class _$WebsiteEntityCopyWithImpl<$Res>
    implements $WebsiteEntityCopyWith<$Res> {
  _$WebsiteEntityCopyWithImpl(this._self, this._then);

  final WebsiteEntity _self;
  final $Res Function(WebsiteEntity) _then;

/// Create a copy of WebsiteEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? urlCanonical = null,}) {
  return _then(WebsiteEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,urlCanonical: null == urlCanonical ? _self.urlCanonical : urlCanonical // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WebsiteEntity].
extension WebsiteEntityPatterns on WebsiteEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WebsiteEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WebsiteEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WebsiteEntity value)  $default,){
final _that = this;
switch (_that) {
case _WebsiteEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WebsiteEntity value)?  $default,){
final _that = this;
switch (_that) {
case _WebsiteEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url,  String urlCanonical)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WebsiteEntity() when $default != null:
return $default(_that.id,_that.url,_that.urlCanonical);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url,  String urlCanonical)  $default,) {final _that = this;
switch (_that) {
case _WebsiteEntity():
return $default(_that.id,_that.url,_that.urlCanonical);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url,  String urlCanonical)?  $default,) {final _that = this;
switch (_that) {
case _WebsiteEntity() when $default != null:
return $default(_that.id,_that.url,_that.urlCanonical);case _:
  return null;

}
}

}

/// @nodoc


class _WebsiteEntity implements WebsiteEntity {
  const _WebsiteEntity({required this.id, required this.url, required this.urlCanonical});
  

@override final  String id;
@override final  String url;
@override final  String urlCanonical;

/// Create a copy of WebsiteEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WebsiteEntityCopyWith<_WebsiteEntity> get copyWith => __$WebsiteEntityCopyWithImpl<_WebsiteEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WebsiteEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.urlCanonical, urlCanonical) || other.urlCanonical == urlCanonical));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,url,urlCanonical);
}

@override
String toString() {
    return 'WebsiteEntity(id: $id, url: $url, urlCanonical: $urlCanonical)';
}


}

/// @nodoc
abstract mixin class _$WebsiteEntityCopyWith<$Res> implements $WebsiteEntityCopyWith<$Res> {
  factory _$WebsiteEntityCopyWith(_WebsiteEntity value, $Res Function(_WebsiteEntity) _then) = __$WebsiteEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String url, String urlCanonical
});




}
/// @nodoc
class __$WebsiteEntityCopyWithImpl<$Res>
    implements _$WebsiteEntityCopyWith<$Res> {
  __$WebsiteEntityCopyWithImpl(this._self, this._then);

  final _WebsiteEntity _self;
  final $Res Function(_WebsiteEntity) _then;

/// Create a copy of WebsiteEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? urlCanonical = null,}) {
  return _then(_WebsiteEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,urlCanonical: null == urlCanonical ? _self.urlCanonical : urlCanonical // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
