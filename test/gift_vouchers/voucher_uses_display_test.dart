import 'package:balade/features/navigation/public/public.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../reservations/booker_app.dart';
import 'voucher_payment_api.dart';

/// The reservation 12, of 18,50\u00a0€: 10\u00a0€ paid by a gift voucher, 5\u00a0€ by an offered voucher (1\u00a0€ of it recredited),
/// and the rest, 4,50\u00a0€, left to pay.
Map<String, Object?> _paidInPartByVouchers(Map<String, Object?> reservation) => {
  ...reservation,
  'amount_paid': 1400,
  'amount_due': 450,
  'has_successful_payment': true,
  'amount_paid_by_card': 0,
  'amount_paid_by_gift_voucher': 1000,
  'amount_paid_by_offered_voucher': 400,
  'gift_voucher_uses': [voucherUse('ABCDEFGHJKMNPQRS', 1000), voucherUse('OFFRDVCHR0000001', 500, kind: 'offered', recredited: 100)],
};

void main() {
  testWidgets('the booker sees the amounts paid by voucher, their codes masked, and what is left to pay', (tester) async {
    final api = VoucherPaymentApi(reservation: _paidInPartByVouchers(confirmedReservation()));
    await withFakeApi(api, () async {
      await withClock(Clock.fixed(DateTime.utc(2026, 11, 29, 10)), () async {
        await pumpManagementApp(tester, api: api, location: '/mes-reservations/12', user: booker, size: phone);

        expect(find.text('Bon cadeau ****-****-****-PQRS'), findsOneWidget);
        expect(find.text('10\u00a0€'), findsOneWidget);
        expect(find.text('Bon offert ****-****-****-0001 · 1\u00a0€ recrédité'), findsOneWidget);
        expect(find.text('4\u00a0€'), findsOneWidget);
        expect(find.text('Reste à payer'), findsOneWidget);
        expect(find.text('4,50\u00a0€'), findsOneWidget);
        expect(find.widgetWithText(CallToActionButton, 'Payer 4,50\u00a0€'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'nothing overflows at 390 px');
      });
    });
  });

  testWidgets('the guide sees apart the parts paid by gift voucher, by offered voucher and by card', (tester) async {
    final api = FakeApi(
      rambles: [balade(1, inDays: 6, title: 'Champignons de Paimpont')],
      reservations: [
        {
          ..._paidInPartByVouchers(
            reservation(
              1,
              email: 'claire@example.com',
              estimatedAmount: 2400,
              ramble: {'title': 'Champignons de Paimpont', 'date': '2026-11-14T10:00:00Z'},
              participants: [
                participant(1, 'Claire', 'Martin', isBooker: true),
                participant(2, 'Léo', 'Martin', priceLabel: 'Enfant', priceAmount: 12),
              ],
            ),
          ),
          'amount_paid': 2400,
          'amount_due': 0,
          'amount_paid_by_card': 1000,
          'payments': [
            {'id': 5, 'created_at': '2026-11-02T10:00:00Z', 'amount': 1000, 'currency': 'eur', 'status': 'succeeded', 'paid_at': '2026-11-03T10:00:00Z'},
          ],
        },
      ],
    );
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/reservations', user: guide, size: phone);

      await tester.tap(find.text('Claire Martin'));
      await tester.pumpAndSettle();

      expect(find.text('PAIEMENT'), findsOneWidget);
      expect(find.text('Carte bancaire'), findsOneWidget);
      expect(find.text('Bon cadeau'), findsOneWidget);
      expect(find.text('Bon offert'), findsOneWidget);
      expect(find.text('10\u00a0€'), findsNWidgets(2), reason: 'by card, and by gift voucher');
      expect(find.text('4\u00a0€'), findsOneWidget, reason: 'by offered voucher, net of what was recredited');
      expect(find.textContaining('****-****-****-PQRS'), findsOneWidget);
      expect(find.text('Bon offert ****-****-****-0001'), findsOneWidget);
      expect(find.text('Payé 4\u00a0€ : 5\u00a0€ moins 1\u00a0€ recrédité'), findsOneWidget, reason: 'the net amount is not read as the amount recredited');
      expect(tester.takeException(), isNull, reason: 'nothing overflows at 390 px');
    });
  });
}
