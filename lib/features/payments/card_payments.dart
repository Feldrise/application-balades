import 'package:balade/features/payments/providers/payment_providers.dart';
import 'package:balade/features/payments/services/stripe_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// What became of a card payment confirmed on Stripe.
enum CardPaymentOutcome {
  succeeded,

  /// Not paid (declined, abandoned, further action left undone): the payer may try again.
  notCompleted,
}

/// Payment by card on the Stripe account of whoever receives it, set by the publishable key the API gives with
/// the payment: the guide of a balade, or the collector of the gift vouchers.
abstract class CardPayments {
  /// The card field, set up with [publishableKey]; [onChanged] tells whether the card entered is complete.
  Widget cardField({required String publishableKey, required ValueChanged<bool> onChanged});

  /// Pays the payment intent of [clientSecret] with the card entered.
  Future<CardPaymentOutcome> pay({required String publishableKey, required String clientSecret});
}

/// The card payments of the app, by the Stripe SDK. Replaced in the tests, where the native card field does not exist.
final cardPaymentsProvider = Provider<CardPayments>((ref) => StripeCardPayments(ref.read(stripeServiceProvider)));

class StripeCardPayments implements CardPayments {
  const StripeCardPayments(this._stripe);

  final StripeService _stripe;

  @override
  Widget cardField({required String publishableKey, required ValueChanged<bool> onChanged}) => _StripeCardField(stripe: _stripe, publishableKey: publishableKey, onChanged: onChanged);

  @override
  Future<CardPaymentOutcome> pay({required String publishableKey, required String clientSecret}) async {
    _stripe.initialize(publishableKey);
    final result = await _stripe.confirmPayment(clientSecret);
    return result.status == PaymentIntentsStatus.Succeeded ? CardPaymentOutcome.succeeded : CardPaymentOutcome.notCompleted;
  }
}

/// The Stripe card field, set up with the publishable key of whoever receives the payment.
class _StripeCardField extends StatefulWidget {
  const _StripeCardField({required this.stripe, required this.publishableKey, required this.onChanged});

  final StripeService stripe;
  final String publishableKey;
  final ValueChanged<bool> onChanged;

  @override
  State<_StripeCardField> createState() => _StripeCardFieldState();
}

class _StripeCardFieldState extends State<_StripeCardField> {
  @override
  void initState() {
    super.initState();
    widget.stripe.initialize(widget.publishableKey);
  }

  @override
  Widget build(BuildContext context) {
    return CardField(onCardChanged: (card) => widget.onChanged(card?.complete ?? false));
  }
}
