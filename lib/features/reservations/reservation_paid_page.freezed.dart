// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reservation_paid_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentMade {

/// In cents, when the card paid the rest.
 int? get byCard; List<GiftVoucherUse> get vouchers;
/// Create a copy of PaymentMade
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMadeCopyWith<PaymentMade> get copyWith => _$PaymentMadeCopyWithImpl<PaymentMade>(this as PaymentMade, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMade&&(identical(other.byCard, byCard) || other.byCard == byCard)&&const DeepCollectionEquality().equals(other.vouchers, vouchers));
}


@override
int get hashCode => Object.hash(runtimeType,byCard,const DeepCollectionEquality().hash(vouchers));

@override
String toString() {
  return 'PaymentMade(byCard: $byCard, vouchers: $vouchers)';
}


}

/// @nodoc
abstract mixin class $PaymentMadeCopyWith<$Res>  {
  factory $PaymentMadeCopyWith(PaymentMade value, $Res Function(PaymentMade) _then) = _$PaymentMadeCopyWithImpl;
@useResult
$Res call({
 int? byCard, List<GiftVoucherUse> vouchers
});




}
/// @nodoc
class _$PaymentMadeCopyWithImpl<$Res>
    implements $PaymentMadeCopyWith<$Res> {
  _$PaymentMadeCopyWithImpl(this._self, this._then);

  final PaymentMade _self;
  final $Res Function(PaymentMade) _then;

/// Create a copy of PaymentMade
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? byCard = freezed,Object? vouchers = null,}) {
  return _then(_self.copyWith(
byCard: freezed == byCard ? _self.byCard : byCard // ignore: cast_nullable_to_non_nullable
as int?,vouchers: null == vouchers ? _self.vouchers : vouchers // ignore: cast_nullable_to_non_nullable
as List<GiftVoucherUse>,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMade].
extension PaymentMadePatterns on PaymentMade {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentMade value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentMade() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentMade value)  $default,){
final _that = this;
switch (_that) {
case _PaymentMade():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentMade value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentMade() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? byCard,  List<GiftVoucherUse> vouchers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentMade() when $default != null:
return $default(_that.byCard,_that.vouchers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? byCard,  List<GiftVoucherUse> vouchers)  $default,) {final _that = this;
switch (_that) {
case _PaymentMade():
return $default(_that.byCard,_that.vouchers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? byCard,  List<GiftVoucherUse> vouchers)?  $default,) {final _that = this;
switch (_that) {
case _PaymentMade() when $default != null:
return $default(_that.byCard,_that.vouchers);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentMade implements PaymentMade {
  const _PaymentMade({this.byCard, final  List<GiftVoucherUse> vouchers = const <GiftVoucherUse>[]}): _vouchers = vouchers;
  

/// In cents, when the card paid the rest.
@override final  int? byCard;
 final  List<GiftVoucherUse> _vouchers;
@override@JsonKey() List<GiftVoucherUse> get vouchers {
  if (_vouchers is EqualUnmodifiableListView) return _vouchers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_vouchers);
}


/// Create a copy of PaymentMade
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentMadeCopyWith<_PaymentMade> get copyWith => __$PaymentMadeCopyWithImpl<_PaymentMade>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentMade&&(identical(other.byCard, byCard) || other.byCard == byCard)&&const DeepCollectionEquality().equals(other._vouchers, _vouchers));
}


@override
int get hashCode => Object.hash(runtimeType,byCard,const DeepCollectionEquality().hash(_vouchers));

@override
String toString() {
  return 'PaymentMade(byCard: $byCard, vouchers: $vouchers)';
}


}

/// @nodoc
abstract mixin class _$PaymentMadeCopyWith<$Res> implements $PaymentMadeCopyWith<$Res> {
  factory _$PaymentMadeCopyWith(_PaymentMade value, $Res Function(_PaymentMade) _then) = __$PaymentMadeCopyWithImpl;
@override @useResult
$Res call({
 int? byCard, List<GiftVoucherUse> vouchers
});




}
/// @nodoc
class __$PaymentMadeCopyWithImpl<$Res>
    implements _$PaymentMadeCopyWith<$Res> {
  __$PaymentMadeCopyWithImpl(this._self, this._then);

  final _PaymentMade _self;
  final $Res Function(_PaymentMade) _then;

/// Create a copy of PaymentMade
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? byCard = freezed,Object? vouchers = null,}) {
  return _then(_PaymentMade(
byCard: freezed == byCard ? _self.byCard : byCard // ignore: cast_nullable_to_non_nullable
as int?,vouchers: null == vouchers ? _self._vouchers : vouchers // ignore: cast_nullable_to_non_nullable
as List<GiftVoucherUse>,
  ));
}


}

// dart format on
