// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gift_voucher_purchase.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GiftVoucherPurchase {

/// The amount chosen among the suggestions, in euros; null for a free amount.
 int? get suggested;/// The free amount, as typed.
 String get freeAmount; String get beneficiary; String get message; String get buyerName; String get buyerEmail;/// The buyer subscribes to the newsletter with the purchase, once it is paid.
 bool get newsletter;/// The balade the buyer comes from (`?balade=`), and the amount its adult tariff gave (`?montant=`).
 int? get rambleId; int? get tariffAmount;/// The payment the API created for the voucher composed, to be made by card.
 PaymentToMake? get payment;/// The email the voucher paid is sent to, once paid.
 String? get sentTo; bool get isSending; bool get isPaying;/// Why the purchase could not start, told on the form.
 String? get purchaseError;/// Why the card payment did not succeed, told on the payment.
 String? get paymentError;/// The errors the API told on the text fields, by field, until the next attempt.
 Map<String, String> get fieldErrors;
/// Create a copy of GiftVoucherPurchase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GiftVoucherPurchaseCopyWith<GiftVoucherPurchase> get copyWith => _$GiftVoucherPurchaseCopyWithImpl<GiftVoucherPurchase>(this as GiftVoucherPurchase, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GiftVoucherPurchase&&(identical(other.suggested, suggested) || other.suggested == suggested)&&(identical(other.freeAmount, freeAmount) || other.freeAmount == freeAmount)&&(identical(other.beneficiary, beneficiary) || other.beneficiary == beneficiary)&&(identical(other.message, message) || other.message == message)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.buyerEmail, buyerEmail) || other.buyerEmail == buyerEmail)&&(identical(other.newsletter, newsletter) || other.newsletter == newsletter)&&(identical(other.rambleId, rambleId) || other.rambleId == rambleId)&&(identical(other.tariffAmount, tariffAmount) || other.tariffAmount == tariffAmount)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.sentTo, sentTo) || other.sentTo == sentTo)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.isPaying, isPaying) || other.isPaying == isPaying)&&(identical(other.purchaseError, purchaseError) || other.purchaseError == purchaseError)&&(identical(other.paymentError, paymentError) || other.paymentError == paymentError)&&const DeepCollectionEquality().equals(other.fieldErrors, fieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,suggested,freeAmount,beneficiary,message,buyerName,buyerEmail,newsletter,rambleId,tariffAmount,payment,sentTo,isSending,isPaying,purchaseError,paymentError,const DeepCollectionEquality().hash(fieldErrors));

@override
String toString() {
  return 'GiftVoucherPurchase(suggested: $suggested, freeAmount: $freeAmount, beneficiary: $beneficiary, message: $message, buyerName: $buyerName, buyerEmail: $buyerEmail, newsletter: $newsletter, rambleId: $rambleId, tariffAmount: $tariffAmount, payment: $payment, sentTo: $sentTo, isSending: $isSending, isPaying: $isPaying, purchaseError: $purchaseError, paymentError: $paymentError, fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $GiftVoucherPurchaseCopyWith<$Res>  {
  factory $GiftVoucherPurchaseCopyWith(GiftVoucherPurchase value, $Res Function(GiftVoucherPurchase) _then) = _$GiftVoucherPurchaseCopyWithImpl;
@useResult
$Res call({
 int? suggested, String freeAmount, String beneficiary, String message, String buyerName, String buyerEmail, bool newsletter, int? rambleId, int? tariffAmount, PaymentToMake? payment, String? sentTo, bool isSending, bool isPaying, String? purchaseError, String? paymentError, Map<String, String> fieldErrors
});




}
/// @nodoc
class _$GiftVoucherPurchaseCopyWithImpl<$Res>
    implements $GiftVoucherPurchaseCopyWith<$Res> {
  _$GiftVoucherPurchaseCopyWithImpl(this._self, this._then);

  final GiftVoucherPurchase _self;
  final $Res Function(GiftVoucherPurchase) _then;

/// Create a copy of GiftVoucherPurchase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? suggested = freezed,Object? freeAmount = null,Object? beneficiary = null,Object? message = null,Object? buyerName = null,Object? buyerEmail = null,Object? newsletter = null,Object? rambleId = freezed,Object? tariffAmount = freezed,Object? payment = freezed,Object? sentTo = freezed,Object? isSending = null,Object? isPaying = null,Object? purchaseError = freezed,Object? paymentError = freezed,Object? fieldErrors = null,}) {
  return _then(_self.copyWith(
suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as int?,freeAmount: null == freeAmount ? _self.freeAmount : freeAmount // ignore: cast_nullable_to_non_nullable
as String,beneficiary: null == beneficiary ? _self.beneficiary : beneficiary // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,buyerEmail: null == buyerEmail ? _self.buyerEmail : buyerEmail // ignore: cast_nullable_to_non_nullable
as String,newsletter: null == newsletter ? _self.newsletter : newsletter // ignore: cast_nullable_to_non_nullable
as bool,rambleId: freezed == rambleId ? _self.rambleId : rambleId // ignore: cast_nullable_to_non_nullable
as int?,tariffAmount: freezed == tariffAmount ? _self.tariffAmount : tariffAmount // ignore: cast_nullable_to_non_nullable
as int?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentToMake?,sentTo: freezed == sentTo ? _self.sentTo : sentTo // ignore: cast_nullable_to_non_nullable
as String?,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,isPaying: null == isPaying ? _self.isPaying : isPaying // ignore: cast_nullable_to_non_nullable
as bool,purchaseError: freezed == purchaseError ? _self.purchaseError : purchaseError // ignore: cast_nullable_to_non_nullable
as String?,paymentError: freezed == paymentError ? _self.paymentError : paymentError // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: null == fieldErrors ? _self.fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [GiftVoucherPurchase].
extension GiftVoucherPurchasePatterns on GiftVoucherPurchase {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GiftVoucherPurchase value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GiftVoucherPurchase() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GiftVoucherPurchase value)  $default,){
final _that = this;
switch (_that) {
case _GiftVoucherPurchase():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GiftVoucherPurchase value)?  $default,){
final _that = this;
switch (_that) {
case _GiftVoucherPurchase() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? suggested,  String freeAmount,  String beneficiary,  String message,  String buyerName,  String buyerEmail,  bool newsletter,  int? rambleId,  int? tariffAmount,  PaymentToMake? payment,  String? sentTo,  bool isSending,  bool isPaying,  String? purchaseError,  String? paymentError,  Map<String, String> fieldErrors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GiftVoucherPurchase() when $default != null:
return $default(_that.suggested,_that.freeAmount,_that.beneficiary,_that.message,_that.buyerName,_that.buyerEmail,_that.newsletter,_that.rambleId,_that.tariffAmount,_that.payment,_that.sentTo,_that.isSending,_that.isPaying,_that.purchaseError,_that.paymentError,_that.fieldErrors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? suggested,  String freeAmount,  String beneficiary,  String message,  String buyerName,  String buyerEmail,  bool newsletter,  int? rambleId,  int? tariffAmount,  PaymentToMake? payment,  String? sentTo,  bool isSending,  bool isPaying,  String? purchaseError,  String? paymentError,  Map<String, String> fieldErrors)  $default,) {final _that = this;
switch (_that) {
case _GiftVoucherPurchase():
return $default(_that.suggested,_that.freeAmount,_that.beneficiary,_that.message,_that.buyerName,_that.buyerEmail,_that.newsletter,_that.rambleId,_that.tariffAmount,_that.payment,_that.sentTo,_that.isSending,_that.isPaying,_that.purchaseError,_that.paymentError,_that.fieldErrors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? suggested,  String freeAmount,  String beneficiary,  String message,  String buyerName,  String buyerEmail,  bool newsletter,  int? rambleId,  int? tariffAmount,  PaymentToMake? payment,  String? sentTo,  bool isSending,  bool isPaying,  String? purchaseError,  String? paymentError,  Map<String, String> fieldErrors)?  $default,) {final _that = this;
switch (_that) {
case _GiftVoucherPurchase() when $default != null:
return $default(_that.suggested,_that.freeAmount,_that.beneficiary,_that.message,_that.buyerName,_that.buyerEmail,_that.newsletter,_that.rambleId,_that.tariffAmount,_that.payment,_that.sentTo,_that.isSending,_that.isPaying,_that.purchaseError,_that.paymentError,_that.fieldErrors);case _:
  return null;

}
}

}

/// @nodoc


class _GiftVoucherPurchase extends GiftVoucherPurchase {
  const _GiftVoucherPurchase({this.suggested = defaultSuggestedAmount, this.freeAmount = '', this.beneficiary = '', this.message = '', this.buyerName = '', this.buyerEmail = '', this.newsletter = false, this.rambleId, this.tariffAmount, this.payment, this.sentTo, this.isSending = false, this.isPaying = false, this.purchaseError, this.paymentError, final  Map<String, String> fieldErrors = const <String, String>{}}): _fieldErrors = fieldErrors,super._();
  

/// The amount chosen among the suggestions, in euros; null for a free amount.
@override@JsonKey() final  int? suggested;
/// The free amount, as typed.
@override@JsonKey() final  String freeAmount;
@override@JsonKey() final  String beneficiary;
@override@JsonKey() final  String message;
@override@JsonKey() final  String buyerName;
@override@JsonKey() final  String buyerEmail;
/// The buyer subscribes to the newsletter with the purchase, once it is paid.
@override@JsonKey() final  bool newsletter;
/// The balade the buyer comes from (`?balade=`), and the amount its adult tariff gave (`?montant=`).
@override final  int? rambleId;
@override final  int? tariffAmount;
/// The payment the API created for the voucher composed, to be made by card.
@override final  PaymentToMake? payment;
/// The email the voucher paid is sent to, once paid.
@override final  String? sentTo;
@override@JsonKey() final  bool isSending;
@override@JsonKey() final  bool isPaying;
/// Why the purchase could not start, told on the form.
@override final  String? purchaseError;
/// Why the card payment did not succeed, told on the payment.
@override final  String? paymentError;
/// The errors the API told on the text fields, by field, until the next attempt.
 final  Map<String, String> _fieldErrors;
/// The errors the API told on the text fields, by field, until the next attempt.
@override@JsonKey() Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of GiftVoucherPurchase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GiftVoucherPurchaseCopyWith<_GiftVoucherPurchase> get copyWith => __$GiftVoucherPurchaseCopyWithImpl<_GiftVoucherPurchase>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GiftVoucherPurchase&&(identical(other.suggested, suggested) || other.suggested == suggested)&&(identical(other.freeAmount, freeAmount) || other.freeAmount == freeAmount)&&(identical(other.beneficiary, beneficiary) || other.beneficiary == beneficiary)&&(identical(other.message, message) || other.message == message)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.buyerEmail, buyerEmail) || other.buyerEmail == buyerEmail)&&(identical(other.newsletter, newsletter) || other.newsletter == newsletter)&&(identical(other.rambleId, rambleId) || other.rambleId == rambleId)&&(identical(other.tariffAmount, tariffAmount) || other.tariffAmount == tariffAmount)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.sentTo, sentTo) || other.sentTo == sentTo)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.isPaying, isPaying) || other.isPaying == isPaying)&&(identical(other.purchaseError, purchaseError) || other.purchaseError == purchaseError)&&(identical(other.paymentError, paymentError) || other.paymentError == paymentError)&&const DeepCollectionEquality().equals(other._fieldErrors, _fieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,suggested,freeAmount,beneficiary,message,buyerName,buyerEmail,newsletter,rambleId,tariffAmount,payment,sentTo,isSending,isPaying,purchaseError,paymentError,const DeepCollectionEquality().hash(_fieldErrors));

@override
String toString() {
  return 'GiftVoucherPurchase(suggested: $suggested, freeAmount: $freeAmount, beneficiary: $beneficiary, message: $message, buyerName: $buyerName, buyerEmail: $buyerEmail, newsletter: $newsletter, rambleId: $rambleId, tariffAmount: $tariffAmount, payment: $payment, sentTo: $sentTo, isSending: $isSending, isPaying: $isPaying, purchaseError: $purchaseError, paymentError: $paymentError, fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class _$GiftVoucherPurchaseCopyWith<$Res> implements $GiftVoucherPurchaseCopyWith<$Res> {
  factory _$GiftVoucherPurchaseCopyWith(_GiftVoucherPurchase value, $Res Function(_GiftVoucherPurchase) _then) = __$GiftVoucherPurchaseCopyWithImpl;
@override @useResult
$Res call({
 int? suggested, String freeAmount, String beneficiary, String message, String buyerName, String buyerEmail, bool newsletter, int? rambleId, int? tariffAmount, PaymentToMake? payment, String? sentTo, bool isSending, bool isPaying, String? purchaseError, String? paymentError, Map<String, String> fieldErrors
});




}
/// @nodoc
class __$GiftVoucherPurchaseCopyWithImpl<$Res>
    implements _$GiftVoucherPurchaseCopyWith<$Res> {
  __$GiftVoucherPurchaseCopyWithImpl(this._self, this._then);

  final _GiftVoucherPurchase _self;
  final $Res Function(_GiftVoucherPurchase) _then;

/// Create a copy of GiftVoucherPurchase
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? suggested = freezed,Object? freeAmount = null,Object? beneficiary = null,Object? message = null,Object? buyerName = null,Object? buyerEmail = null,Object? newsletter = null,Object? rambleId = freezed,Object? tariffAmount = freezed,Object? payment = freezed,Object? sentTo = freezed,Object? isSending = null,Object? isPaying = null,Object? purchaseError = freezed,Object? paymentError = freezed,Object? fieldErrors = null,}) {
  return _then(_GiftVoucherPurchase(
suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as int?,freeAmount: null == freeAmount ? _self.freeAmount : freeAmount // ignore: cast_nullable_to_non_nullable
as String,beneficiary: null == beneficiary ? _self.beneficiary : beneficiary // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,buyerEmail: null == buyerEmail ? _self.buyerEmail : buyerEmail // ignore: cast_nullable_to_non_nullable
as String,newsletter: null == newsletter ? _self.newsletter : newsletter // ignore: cast_nullable_to_non_nullable
as bool,rambleId: freezed == rambleId ? _self.rambleId : rambleId // ignore: cast_nullable_to_non_nullable
as int?,tariffAmount: freezed == tariffAmount ? _self.tariffAmount : tariffAmount // ignore: cast_nullable_to_non_nullable
as int?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentToMake?,sentTo: freezed == sentTo ? _self.sentTo : sentTo // ignore: cast_nullable_to_non_nullable
as String?,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,isPaying: null == isPaying ? _self.isPaying : isPaying // ignore: cast_nullable_to_non_nullable
as bool,purchaseError: freezed == purchaseError ? _self.purchaseError : purchaseError // ignore: cast_nullable_to_non_nullable
as String?,paymentError: freezed == paymentError ? _self.paymentError : paymentError // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
