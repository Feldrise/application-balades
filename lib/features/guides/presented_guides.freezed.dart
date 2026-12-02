// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'presented_guides.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PresentedGuide {

/// The first and last names, as the site presents them.
 String get name;/// The portrait, an asset of the app.
 String get photo;/// The presentation of the guide, in one or two sentences.
 String get pitch;/// The specialities of the guide, shortest first.
 List<String> get topics;
/// Create a copy of PresentedGuide
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PresentedGuideCopyWith<PresentedGuide> get copyWith => _$PresentedGuideCopyWithImpl<PresentedGuide>(this as PresentedGuide, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PresentedGuide&&(identical(other.name, name) || other.name == name)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.pitch, pitch) || other.pitch == pitch)&&const DeepCollectionEquality().equals(other.topics, topics));
}


@override
int get hashCode => Object.hash(runtimeType,name,photo,pitch,const DeepCollectionEquality().hash(topics));

@override
String toString() {
  return 'PresentedGuide(name: $name, photo: $photo, pitch: $pitch, topics: $topics)';
}


}

/// @nodoc
abstract mixin class $PresentedGuideCopyWith<$Res>  {
  factory $PresentedGuideCopyWith(PresentedGuide value, $Res Function(PresentedGuide) _then) = _$PresentedGuideCopyWithImpl;
@useResult
$Res call({
 String name, String photo, String pitch, List<String> topics
});




}
/// @nodoc
class _$PresentedGuideCopyWithImpl<$Res>
    implements $PresentedGuideCopyWith<$Res> {
  _$PresentedGuideCopyWithImpl(this._self, this._then);

  final PresentedGuide _self;
  final $Res Function(PresentedGuide) _then;

/// Create a copy of PresentedGuide
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? photo = null,Object? pitch = null,Object? topics = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String,pitch: null == pitch ? _self.pitch : pitch // ignore: cast_nullable_to_non_nullable
as String,topics: null == topics ? _self.topics : topics // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PresentedGuide].
extension PresentedGuidePatterns on PresentedGuide {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PresentedGuide value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PresentedGuide() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PresentedGuide value)  $default,){
final _that = this;
switch (_that) {
case _PresentedGuide():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PresentedGuide value)?  $default,){
final _that = this;
switch (_that) {
case _PresentedGuide() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String photo,  String pitch,  List<String> topics)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PresentedGuide() when $default != null:
return $default(_that.name,_that.photo,_that.pitch,_that.topics);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String photo,  String pitch,  List<String> topics)  $default,) {final _that = this;
switch (_that) {
case _PresentedGuide():
return $default(_that.name,_that.photo,_that.pitch,_that.topics);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String photo,  String pitch,  List<String> topics)?  $default,) {final _that = this;
switch (_that) {
case _PresentedGuide() when $default != null:
return $default(_that.name,_that.photo,_that.pitch,_that.topics);case _:
  return null;

}
}

}

/// @nodoc


class _PresentedGuide implements PresentedGuide {
  const _PresentedGuide({required this.name, required this.photo, required this.pitch, required final  List<String> topics}): _topics = topics;
  

/// The first and last names, as the site presents them.
@override final  String name;
/// The portrait, an asset of the app.
@override final  String photo;
/// The presentation of the guide, in one or two sentences.
@override final  String pitch;
/// The specialities of the guide, shortest first.
 final  List<String> _topics;
/// The specialities of the guide, shortest first.
@override List<String> get topics {
  if (_topics is EqualUnmodifiableListView) return _topics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topics);
}


/// Create a copy of PresentedGuide
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PresentedGuideCopyWith<_PresentedGuide> get copyWith => __$PresentedGuideCopyWithImpl<_PresentedGuide>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PresentedGuide&&(identical(other.name, name) || other.name == name)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.pitch, pitch) || other.pitch == pitch)&&const DeepCollectionEquality().equals(other._topics, _topics));
}


@override
int get hashCode => Object.hash(runtimeType,name,photo,pitch,const DeepCollectionEquality().hash(_topics));

@override
String toString() {
  return 'PresentedGuide(name: $name, photo: $photo, pitch: $pitch, topics: $topics)';
}


}

/// @nodoc
abstract mixin class _$PresentedGuideCopyWith<$Res> implements $PresentedGuideCopyWith<$Res> {
  factory _$PresentedGuideCopyWith(_PresentedGuide value, $Res Function(_PresentedGuide) _then) = __$PresentedGuideCopyWithImpl;
@override @useResult
$Res call({
 String name, String photo, String pitch, List<String> topics
});




}
/// @nodoc
class __$PresentedGuideCopyWithImpl<$Res>
    implements _$PresentedGuideCopyWith<$Res> {
  __$PresentedGuideCopyWithImpl(this._self, this._then);

  final _PresentedGuide _self;
  final $Res Function(_PresentedGuide) _then;

/// Create a copy of PresentedGuide
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? photo = null,Object? pitch = null,Object? topics = null,}) {
  return _then(_PresentedGuide(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: null == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String,pitch: null == pitch ? _self.pitch : pitch // ignore: cast_nullable_to_non_nullable
as String,topics: null == topics ? _self._topics : topics // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
