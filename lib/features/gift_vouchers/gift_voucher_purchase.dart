import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'gift_voucher_purchase.freezed.dart';

/// Where the purchase of a gift voucher stands, from `/bon-cadeau` to its payment and its thanks: the voucher composed,
/// the payment the API created for it, and to whom the voucher paid is sent.
@freezed
abstract class GiftVoucherPurchase with _$GiftVoucherPurchase {
  const GiftVoucherPurchase._();

  const factory GiftVoucherPurchase({
    /// The amount chosen among the suggestions, in euros; null for a free amount.
    @Default(defaultSuggestedAmount) int? suggested,

    /// The free amount, as typed.
    @Default('') String freeAmount,
    @Default('') String beneficiary,
    @Default('') String message,
    @Default('') String buyerName,
    @Default('') String buyerEmail,

    /// The buyer subscribes to the newsletter with the purchase, once it is paid.
    @Default(false) bool newsletter,

    /// The balade the buyer comes from (`?balade=`), and the amount its adult tariff gave (`?montant=`).
    int? rambleId,
    int? tariffAmount,

    /// The payment the API created for the voucher composed, to be made by card.
    PaymentToMake? payment,

    /// The email the voucher paid is sent to, once paid.
    String? sentTo,
    @Default(false) bool isSending,
    @Default(false) bool isPaying,

    /// Why the purchase could not start, told on the form.
    String? purchaseError,

    /// Why the card payment did not succeed, told on the payment.
    String? paymentError,

    /// The errors the API told on the text fields, by field, until the next attempt.
    @Default(<String, String>{}) Map<String, String> fieldErrors,
  }) = _GiftVoucherPurchase;

  bool get freeAmountChosen => suggested == null;

  /// The amount chosen, in whole euros, null when the free amount typed is not one.
  int? get amount {
    if (!freeAmountChosen) return suggested;
    final euros = int.tryParse(freeAmount.trim());
    return euros == null || euros < giftVoucherMinimumAmount || euros > giftVoucherMaximumAmount ? null : euros;
  }

  /// « Pour Léa, de la part de Alice », as printed on the voucher.
  String get fromLine => voucherFromLine(beneficiary: beneficiary, buyer: buyerName);

  /// The free amount is still the adult tariff of the balade the buyer comes from.
  bool get offersTheBalade => freeAmountChosen && rambleId != null && amount == tariffAmount;
}

/// The purchase of a gift voucher, kept while its pages follow one another, so that going back finds it as composed.
final giftVoucherPurchaseProvider = StateNotifierProvider<GiftVoucherPurchaseNotifier, GiftVoucherPurchase>(
  (ref) => GiftVoucherPurchaseNotifier(ref.read(giftVouchersServiceProvider), ref.read(cardPaymentsProvider)),
);

class GiftVoucherPurchaseNotifier extends StateNotifier<GiftVoucherPurchase> {
  GiftVoucherPurchaseNotifier(this._service, this._cards) : super(const GiftVoucherPurchase());

  final GiftVouchersService _service;
  final CardPayments _cards;

  /// Arrives on the form offering a balade (`?montant=<adult tariff>&balade=<id>`): its tariff becomes the free
  /// amount. Coming back from the same balade, or without one, keeps the voucher as composed.
  void arriveFrom({double? tariff, int? rambleId}) {
    if (tariff == null || tariff <= 0) return;
    final amount = amountForTariff(tariff);
    if (amount == state.tariffAmount && rambleId == state.rambleId) return;
    state = state.copyWith(suggested: null, freeAmount: '$amount', tariffAmount: amount, rambleId: rambleId, payment: null);
  }

  /// Chooses a suggested amount, or the free amount with null.
  void choose(int? suggested) => _edit(state.copyWith(suggested: suggested));

  /// Takes what was typed in the fields given.
  void type({String? freeAmount, String? beneficiary, String? message, String? buyerName, String? buyerEmail}) {
    final next = state.copyWith(
      freeAmount: freeAmount ?? state.freeAmount,
      beneficiary: beneficiary ?? state.beneficiary,
      message: message ?? state.message,
      buyerName: buyerName ?? state.buyerName,
      buyerEmail: buyerEmail ?? state.buyerEmail,
    );
    if (next != state) _edit(next);
  }

  /// Ticks or unticks the subscription of the buyer to the newsletter, sent with the purchase.
  void subscribeToNewsletter(bool newsletter) => _edit(state.copyWith(newsletter: newsletter));

  /// A voucher changed is paid by a new payment.
  void _edit(GiftVoucherPurchase next) => state = next.copyWith(payment: null);

  /// Forgets the errors of the last attempt, before checking the form again.
  void clearErrors() => state = state.copyWith(purchaseError: null, paymentError: null, fieldErrors: const {});

  /// Starts the purchase of the voucher composed: true once the API created its payment, to make on the next page.
  /// A refusal is told on the form, on the field at fault when it is one.
  Future<bool> startPayment() async {
    final amount = state.amount;
    if (amount == null || state.isSending) return false;
    state = state.copyWith(isSending: true, purchaseError: null, fieldErrors: const {}, sentTo: null);
    try {
      final payment = await _service.purchase(
        buyerName: state.buyerName.trim(),
        buyerEmail: state.buyerEmail.trim(),
        amount: amount * 100,
        beneficiaryName: state.beneficiary.trim(),
        message: state.message.trim(),
        newsletter: state.newsletter,
      );
      state = state.copyWith(isSending: false, payment: payment, paymentError: null);
      return true;
    } on GiftVoucherException catch (e) {
      final tooLong = giftVoucherTextTooLong(e);
      state = tooLong == null
          ? state.copyWith(isSending: false, purchaseError: giftVoucherPurchaseErrorMessage(e))
          : state.copyWith(isSending: false, fieldErrors: {tooLong.field: tooLong.error});
    } catch (_) {
      state = state.copyWith(isSending: false, purchaseError: 'Impossible de joindre le serveur. Réessayez dans un instant.');
    }
    return false;
  }

  /// Pays the voucher by card: true once paid, the voucher then on its way to the buyer, and another one to compose
  /// blank but for the buyer.
  Future<bool> pay() async {
    final payment = state.payment;
    if (payment == null || state.isPaying) return false;
    state = state.copyWith(isPaying: true, paymentError: null);
    try {
      final outcome = await _cards.pay(publishableKey: payment.publishableKey, clientSecret: payment.clientSecret);
      if (outcome == CardPaymentOutcome.succeeded) {
        state = GiftVoucherPurchase(buyerName: state.buyerName, buyerEmail: state.buyerEmail, sentTo: state.buyerEmail.trim());
        return true;
      }
      state = state.copyWith(isPaying: false, paymentError: 'Le paiement n\'a pas abouti. Vous pouvez réessayer.');
    } catch (_) {
      state = state.copyWith(isPaying: false, paymentError: 'Le paiement a échoué. Vérifiez votre carte puis réessayez.');
    }
    return false;
  }
}
