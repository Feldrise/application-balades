import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../management/management_app.dart';
import '../public/public_app.dart' show expectNoOverflow;
import 'gift_voucher_api.dart';
import 'voucher_payment_api.dart';
import '../support/fonts.dart';

/// The reservation 1 of Claire, of 24\u00a0€, paid entirely by the gift voucher ****-****-****-PQRS.
Map<String, Object?> _paidByVoucher() => {
  ...reservation(
    1,
    email: 'claire@example.com',
    estimatedAmount: 2400,
    amountPaid: 2400,
    ramble: {'title': 'Champignons de Paimpont', 'date': '2026-11-14T10:00:00Z'},
    participants: [participant(1, 'Claire', 'Martin', isBooker: true), participant(2, 'Léo', 'Martin', priceAmount: 12)],
  ),
  'amount_paid_by_gift_voucher': 2400,
  'gift_voucher_uses': [voucherUse('ABCDEFGHJKMNPQRS', 2400)],
};

/// The fake API of the guide recrediting the uses of gift vouchers on the reservations served, as the API does.
class _RecreditApi extends FakeApi {
  _RecreditApi({this.recreditRefusal})
    : super(
        rambles: [balade(1, inDays: 6, title: 'Champignons de Paimpont')],
        reservations: [_paidByVoucher()],
      );

  /// When set, the API refuses the recredit with this answer.
  final http.Response? recreditRefusal;

  /// The amounts recredited, by use.
  final List<(int, int)> recredits = [];

  @override
  Future<http.Response> handle(http.Request request) async {
    final match = RegExp(r'/reservations/(\d+)/gift-voucher-uses/(\d+)/recredit$').firstMatch(request.url.path);
    if (match == null) return super.handle(request);
    requests.add(request);
    if (recreditRefusal != null) return recreditRefusal!;

    final useId = int.parse(match.group(2)!);
    final amount = (jsonDecode(request.body) as Map<String, Object?>)['amount']! as int;
    recredits.add((useId, amount));
    final index = reservations.indexWhere((r) => '${r['id']}' == match.group(1));
    final uses = [
      for (final use in reservations[index]['gift_voucher_uses']! as List)
        if ((use as Map<String, Object?>)['id'] == useId)
          {...use, 'recredited_amount': (use['recredited_amount']! as int) + amount, 'net_amount': (use['net_amount']! as int) - amount}
        else
          use,
    ];
    reservations[index] = {
      ...reservations[index],
      'gift_voucher_uses': uses,
      'amount_paid': (reservations[index]['amount_paid']! as int) - amount,
      'amount_paid_by_gift_voucher': (reservations[index]['amount_paid_by_gift_voucher']! as int) - amount,
      'amount_due': (reservations[index]['amount_due']! as int) + amount,
    };
    return json(reservations[index]);
  }
}

Future<void> _openClaire(WidgetTester tester) async {
  await tester.tap(find.text('Claire Martin'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the guide recredits part of a use of a gift voucher, the most he can being told', (tester) async {
    final api = _RecreditApi();
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/reservations', user: guide, size: phone);
      await _openClaire(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Recréditer'));
      await tester.pumpAndSettle();

      expect(find.text('Recréditer le bon ?'), findsOneWidget);
      expect(find.textContaining('24\u00a0€ au plus'), findsOneWidget);
      expect(find.textContaining('n\'est pas prolongée'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('recredit-amount')), '30');
      await tester.tap(find.widgetWithText(FilledButton, 'Recréditer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('au plus 24\u00a0€'), findsOneWidget, reason: 'more than the use is refused before sending');
      expect(api.recredits, isEmpty);

      await tester.enterText(find.byKey(const Key('recredit-amount')), '12');
      await tester.tap(find.widgetWithText(FilledButton, 'Recréditer'));
      await tester.pumpAndSettle();

      expect(api.recredits, [(voucherUse('ABCDEFGHJKMNPQRS', 0)['id'], 1200)]);
      expect(find.text('12\u00a0€ recrédités sur le bon'), findsOneWidget);
      expectNoOverflow(tester);

      await _openClaire(tester);
      expect(find.text('Payé 12\u00a0€ : 24\u00a0€ moins 12\u00a0€ recrédité'), findsOneWidget, reason: 'the reservation reloaded');
      expect(find.text('Reste à payer'), findsOneWidget);
    });
  });

  for (final (reason, message) in [('gift_voucher_expired', 'expiré'), ('gift_voucher_cancelled', 'annulé')]) {
    testWidgets('a recredit refused as the voucher is $message is told', (tester) async {
      final api = _RecreditApi(recreditRefusal: refusal(409, reason));
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/reservations', user: guide, size: phone);
        await _openClaire(tester);

        await tester.tap(find.widgetWithText(TextButton, 'Recréditer'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Recréditer'));
        await tester.pumpAndSettle();

        expect(find.textContaining('est $message'), findsOneWidget);
        expect(find.textContaining('directement avec la personne'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('a use recredited entirely is not offered to recredit again', (tester) async {
    final api = _RecreditApi();
    api.reservations[0] = {
      ...api.reservations[0],
      'gift_voucher_uses': [voucherUse('ABCDEFGHJKMNPQRS', 2400, recredited: 2400)],
    };
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/reservations', user: guide, size: phone);
      await _openClaire(tester);

      expect(find.widgetWithText(TextButton, 'Recréditer'), findsNothing);
    });
  });
}
