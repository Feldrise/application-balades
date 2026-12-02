// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gift_voucher_coverage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SuggestedAmount {

/// In whole euros.
 int get amount; String get who; String get detail; int get adults; int get children;
/// Create a copy of SuggestedAmount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuggestedAmountCopyWith<SuggestedAmount> get copyWith => _$SuggestedAmountCopyWithImpl<SuggestedAmount>(this as SuggestedAmount, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestedAmount&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.who, who) || other.who == who)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.adults, adults) || other.adults == adults)&&(identical(other.children, children) || other.children == children));
}


@override
int get hashCode => Object.hash(runtimeType,amount,who,detail,adults,children);

@override
String toString() {
  return 'SuggestedAmount(amount: $amount, who: $who, detail: $detail, adults: $adults, children: $children)';
}


}

/// @nodoc
abstract mixin class $SuggestedAmountCopyWith<$Res>  {
  factory $SuggestedAmountCopyWith(SuggestedAmount value, $Res Function(SuggestedAmount) _then) = _$SuggestedAmountCopyWithImpl;
@useResult
$Res call({
 int amount, String who, String detail, int adults, int children
});




}
/// @nodoc
class _$SuggestedAmountCopyWithImpl<$Res>
    implements $SuggestedAmountCopyWith<$Res> {
  _$SuggestedAmountCopyWithImpl(this._self, this._then);

  final SuggestedAmount _self;
  final $Res Function(SuggestedAmount) _then;

/// Create a copy of SuggestedAmount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amount = null,Object? who = null,Object? detail = null,Object? adults = null,Object? children = null,}) {
  return _then(_self.copyWith(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,who: null == who ? _self.who : who // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,adults: null == adults ? _self.adults : adults // ignore: cast_nullable_to_non_nullable
as int,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SuggestedAmount].
extension SuggestedAmountPatterns on SuggestedAmount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuggestedAmount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuggestedAmount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuggestedAmount value)  $default,){
final _that = this;
switch (_that) {
case _SuggestedAmount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuggestedAmount value)?  $default,){
final _that = this;
switch (_that) {
case _SuggestedAmount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int amount,  String who,  String detail,  int adults,  int children)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuggestedAmount() when $default != null:
return $default(_that.amount,_that.who,_that.detail,_that.adults,_that.children);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int amount,  String who,  String detail,  int adults,  int children)  $default,) {final _that = this;
switch (_that) {
case _SuggestedAmount():
return $default(_that.amount,_that.who,_that.detail,_that.adults,_that.children);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int amount,  String who,  String detail,  int adults,  int children)?  $default,) {final _that = this;
switch (_that) {
case _SuggestedAmount() when $default != null:
return $default(_that.amount,_that.who,_that.detail,_that.adults,_that.children);case _:
  return null;

}
}

}

/// @nodoc


class _SuggestedAmount implements SuggestedAmount {
  const _SuggestedAmount(this.amount, this.who, this.detail, {required this.adults, this.children = 0});
  

/// In whole euros.
@override final  int amount;
@override final  String who;
@override final  String detail;
@override final  int adults;
@override@JsonKey() final  int children;

/// Create a copy of SuggestedAmount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuggestedAmountCopyWith<_SuggestedAmount> get copyWith => __$SuggestedAmountCopyWithImpl<_SuggestedAmount>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuggestedAmount&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.who, who) || other.who == who)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.adults, adults) || other.adults == adults)&&(identical(other.children, children) || other.children == children));
}


@override
int get hashCode => Object.hash(runtimeType,amount,who,detail,adults,children);

@override
String toString() {
  return 'SuggestedAmount(amount: $amount, who: $who, detail: $detail, adults: $adults, children: $children)';
}


}

/// @nodoc
abstract mixin class _$SuggestedAmountCopyWith<$Res> implements $SuggestedAmountCopyWith<$Res> {
  factory _$SuggestedAmountCopyWith(_SuggestedAmount value, $Res Function(_SuggestedAmount) _then) = __$SuggestedAmountCopyWithImpl;
@override @useResult
$Res call({
 int amount, String who, String detail, int adults, int children
});




}
/// @nodoc
class __$SuggestedAmountCopyWithImpl<$Res>
    implements _$SuggestedAmountCopyWith<$Res> {
  __$SuggestedAmountCopyWithImpl(this._self, this._then);

  final _SuggestedAmount _self;
  final $Res Function(_SuggestedAmount) _then;

/// Create a copy of SuggestedAmount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amount = null,Object? who = null,Object? detail = null,Object? adults = null,Object? children = null,}) {
  return _then(_SuggestedAmount(
null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,null == who ? _self.who : who // ignore: cast_nullable_to_non_nullable
as String,null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,adults: null == adults ? _self.adults : adults // ignore: cast_nullable_to_non_nullable
as int,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
