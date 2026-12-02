import 'package:balade/features/payments/card_payments.dart';
import 'package:flutter/material.dart';

/// Card payments without Stripe: the card field is a switch telling the card complete, and paying
/// answers [outcome], or throws [failure].
class FakeCardPayments implements CardPayments {
  CardPaymentOutcome outcome = CardPaymentOutcome.succeeded;
  Object? failure;

  /// The payments made, as (publishable key, client secret).
  final List<(String, String)> paid = [];

  @override
  Widget cardField({required String publishableKey, required ValueChanged<bool> onChanged}) => _FakeCardField(onChanged: onChanged);

  @override
  Future<CardPaymentOutcome> pay({required String publishableKey, required String clientSecret}) async {
    paid.add((publishableKey, clientSecret));
    if (failure != null) throw failure!;
    return outcome;
  }
}

class _FakeCardField extends StatefulWidget {
  const _FakeCardField({required this.onChanged});

  final ValueChanged<bool> onChanged;

  @override
  State<_FakeCardField> createState() => _FakeCardFieldState();
}

class _FakeCardFieldState extends State<_FakeCardField> {
  bool _complete = false;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: const Text('Carte de test complète'),
    value: _complete,
    onChanged: (complete) {
      setState(() => _complete = complete);
      widget.onChanged(complete);
    },
  );
}
