// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'confirm_reservation_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Confirmation {

/// The participants who no longer come, by id.
 Set<int> get away; bool get isSubmitting;/// Set once confirmed: the page leaves for the payment, not for the detail.
 ReservationWithPayment? get confirmed; String? get error;
/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfirmationCopyWith<Confirmation> get copyWith => _$ConfirmationCopyWithImpl<Confirmation>(this as Confirmation, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Confirmation&&const DeepCollectionEquality().equals(other.away, away)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(away),isSubmitting,confirmed,error);

@override
String toString() {
  return 'Confirmation(away: $away, isSubmitting: $isSubmitting, confirmed: $confirmed, error: $error)';
}


}

/// @nodoc
abstract mixin class $ConfirmationCopyWith<$Res>  {
  factory $ConfirmationCopyWith(Confirmation value, $Res Function(Confirmation) _then) = _$ConfirmationCopyWithImpl;
@useResult
$Res call({
 Set<int> away, bool isSubmitting, ReservationWithPayment? confirmed, String? error
});




}
/// @nodoc
class _$ConfirmationCopyWithImpl<$Res>
    implements $ConfirmationCopyWith<$Res> {
  _$ConfirmationCopyWithImpl(this._self, this._then);

  final Confirmation _self;
  final $Res Function(Confirmation) _then;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? away = null,Object? isSubmitting = null,Object? confirmed = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as Set<int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,confirmed: freezed == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as ReservationWithPayment?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Confirmation].
extension ConfirmationPatterns on Confirmation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Confirmation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Confirmation value)  $default,){
final _that = this;
switch (_that) {
case _Confirmation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Confirmation value)?  $default,){
final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<int> away,  bool isSubmitting,  ReservationWithPayment? confirmed,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
return $default(_that.away,_that.isSubmitting,_that.confirmed,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<int> away,  bool isSubmitting,  ReservationWithPayment? confirmed,  String? error)  $default,) {final _that = this;
switch (_that) {
case _Confirmation():
return $default(_that.away,_that.isSubmitting,_that.confirmed,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<int> away,  bool isSubmitting,  ReservationWithPayment? confirmed,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _Confirmation() when $default != null:
return $default(_that.away,_that.isSubmitting,_that.confirmed,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _Confirmation implements Confirmation {
  const _Confirmation({final  Set<int> away = const <int>{}, this.isSubmitting = false, this.confirmed, this.error}): _away = away;
  

/// The participants who no longer come, by id.
 final  Set<int> _away;
/// The participants who no longer come, by id.
@override@JsonKey() Set<int> get away {
  if (_away is EqualUnmodifiableSetView) return _away;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_away);
}

@override@JsonKey() final  bool isSubmitting;
/// Set once confirmed: the page leaves for the payment, not for the detail.
@override final  ReservationWithPayment? confirmed;
@override final  String? error;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConfirmationCopyWith<_Confirmation> get copyWith => __$ConfirmationCopyWithImpl<_Confirmation>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Confirmation&&const DeepCollectionEquality().equals(other._away, _away)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.confirmed, confirmed) || other.confirmed == confirmed)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_away),isSubmitting,confirmed,error);

@override
String toString() {
  return 'Confirmation(away: $away, isSubmitting: $isSubmitting, confirmed: $confirmed, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ConfirmationCopyWith<$Res> implements $ConfirmationCopyWith<$Res> {
  factory _$ConfirmationCopyWith(_Confirmation value, $Res Function(_Confirmation) _then) = __$ConfirmationCopyWithImpl;
@override @useResult
$Res call({
 Set<int> away, bool isSubmitting, ReservationWithPayment? confirmed, String? error
});




}
/// @nodoc
class __$ConfirmationCopyWithImpl<$Res>
    implements _$ConfirmationCopyWith<$Res> {
  __$ConfirmationCopyWithImpl(this._self, this._then);

  final _Confirmation _self;
  final $Res Function(_Confirmation) _then;

/// Create a copy of Confirmation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? away = null,Object? isSubmitting = null,Object? confirmed = freezed,Object? error = freezed,}) {
  return _then(_Confirmation(
away: null == away ? _self._away : away // ignore: cast_nullable_to_non_nullable
as Set<int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,confirmed: freezed == confirmed ? _self.confirmed : confirmed // ignore: cast_nullable_to_non_nullable
as ReservationWithPayment?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
