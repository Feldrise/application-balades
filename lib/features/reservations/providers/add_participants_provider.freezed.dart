// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_participants_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParticipantsAddition {

 Ramble get ramble; Reservation get reservation; ReservationDraft get draft; bool get isSubmitting; String? get error;
/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipantsAdditionCopyWith<ParticipantsAddition> get copyWith => _$ParticipantsAdditionCopyWithImpl<ParticipantsAddition>(this as ParticipantsAddition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipantsAddition&&(identical(other.ramble, ramble) || other.ramble == ramble)&&(identical(other.reservation, reservation) || other.reservation == reservation)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,ramble,reservation,draft,isSubmitting,error);

@override
String toString() {
  return 'ParticipantsAddition(ramble: $ramble, reservation: $reservation, draft: $draft, isSubmitting: $isSubmitting, error: $error)';
}


}

/// @nodoc
abstract mixin class $ParticipantsAdditionCopyWith<$Res>  {
  factory $ParticipantsAdditionCopyWith(ParticipantsAddition value, $Res Function(ParticipantsAddition) _then) = _$ParticipantsAdditionCopyWithImpl;
@useResult
$Res call({
 Ramble ramble, Reservation reservation, ReservationDraft draft, bool isSubmitting, String? error
});


$RambleCopyWith<$Res> get ramble;$ReservationCopyWith<$Res> get reservation;

}
/// @nodoc
class _$ParticipantsAdditionCopyWithImpl<$Res>
    implements $ParticipantsAdditionCopyWith<$Res> {
  _$ParticipantsAdditionCopyWithImpl(this._self, this._then);

  final ParticipantsAddition _self;
  final $Res Function(ParticipantsAddition) _then;

/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ramble = null,Object? reservation = null,Object? draft = null,Object? isSubmitting = null,Object? error = freezed,}) {
  return _then(_self.copyWith(
ramble: null == ramble ? _self.ramble : ramble // ignore: cast_nullable_to_non_nullable
as Ramble,reservation: null == reservation ? _self.reservation : reservation // ignore: cast_nullable_to_non_nullable
as Reservation,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ReservationDraft,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RambleCopyWith<$Res> get ramble {
  
  return $RambleCopyWith<$Res>(_self.ramble, (value) {
    return _then(_self.copyWith(ramble: value));
  });
}/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservationCopyWith<$Res> get reservation {
  
  return $ReservationCopyWith<$Res>(_self.reservation, (value) {
    return _then(_self.copyWith(reservation: value));
  });
}
}


/// Adds pattern-matching-related methods to [ParticipantsAddition].
extension ParticipantsAdditionPatterns on ParticipantsAddition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipantsAddition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipantsAddition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipantsAddition value)  $default,){
final _that = this;
switch (_that) {
case _ParticipantsAddition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipantsAddition value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipantsAddition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Ramble ramble,  Reservation reservation,  ReservationDraft draft,  bool isSubmitting,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipantsAddition() when $default != null:
return $default(_that.ramble,_that.reservation,_that.draft,_that.isSubmitting,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Ramble ramble,  Reservation reservation,  ReservationDraft draft,  bool isSubmitting,  String? error)  $default,) {final _that = this;
switch (_that) {
case _ParticipantsAddition():
return $default(_that.ramble,_that.reservation,_that.draft,_that.isSubmitting,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Ramble ramble,  Reservation reservation,  ReservationDraft draft,  bool isSubmitting,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _ParticipantsAddition() when $default != null:
return $default(_that.ramble,_that.reservation,_that.draft,_that.isSubmitting,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ParticipantsAddition extends ParticipantsAddition {
  const _ParticipantsAddition({required this.ramble, required this.reservation, required this.draft, this.isSubmitting = false, this.error}): super._();
  

@override final  Ramble ramble;
@override final  Reservation reservation;
@override final  ReservationDraft draft;
@override@JsonKey() final  bool isSubmitting;
@override final  String? error;

/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipantsAdditionCopyWith<_ParticipantsAddition> get copyWith => __$ParticipantsAdditionCopyWithImpl<_ParticipantsAddition>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipantsAddition&&(identical(other.ramble, ramble) || other.ramble == ramble)&&(identical(other.reservation, reservation) || other.reservation == reservation)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,ramble,reservation,draft,isSubmitting,error);

@override
String toString() {
  return 'ParticipantsAddition(ramble: $ramble, reservation: $reservation, draft: $draft, isSubmitting: $isSubmitting, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ParticipantsAdditionCopyWith<$Res> implements $ParticipantsAdditionCopyWith<$Res> {
  factory _$ParticipantsAdditionCopyWith(_ParticipantsAddition value, $Res Function(_ParticipantsAddition) _then) = __$ParticipantsAdditionCopyWithImpl;
@override @useResult
$Res call({
 Ramble ramble, Reservation reservation, ReservationDraft draft, bool isSubmitting, String? error
});


@override $RambleCopyWith<$Res> get ramble;@override $ReservationCopyWith<$Res> get reservation;

}
/// @nodoc
class __$ParticipantsAdditionCopyWithImpl<$Res>
    implements _$ParticipantsAdditionCopyWith<$Res> {
  __$ParticipantsAdditionCopyWithImpl(this._self, this._then);

  final _ParticipantsAddition _self;
  final $Res Function(_ParticipantsAddition) _then;

/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ramble = null,Object? reservation = null,Object? draft = null,Object? isSubmitting = null,Object? error = freezed,}) {
  return _then(_ParticipantsAddition(
ramble: null == ramble ? _self.ramble : ramble // ignore: cast_nullable_to_non_nullable
as Ramble,reservation: null == reservation ? _self.reservation : reservation // ignore: cast_nullable_to_non_nullable
as Reservation,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ReservationDraft,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RambleCopyWith<$Res> get ramble {
  
  return $RambleCopyWith<$Res>(_self.ramble, (value) {
    return _then(_self.copyWith(ramble: value));
  });
}/// Create a copy of ParticipantsAddition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservationCopyWith<$Res> get reservation {
  
  return $ReservationCopyWith<$Res>(_self.reservation, (value) {
    return _then(_self.copyWith(reservation: value));
  });
}
}

// dart format on
