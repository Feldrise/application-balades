import 'package:balade/features/admin/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart' show expectNoOverflow;
import 'gift_voucher_api.dart';
import '../support/fonts.dart';

const _collecting = {'manage': true, 'offer': true};

List<Map<String, Object?>> _vouchers() => [
  managedVoucher(3, 'OFRT-WXYZ-2345-6789', kind: 'offered', initialAmount: 2000, recipientEmail: 'winner@example.com'),
  managedVoucher(2, 'CNCL-ABCD-EFGH-JKMN', initialAmount: 3000, status: 'cancelled', balance: 0, buyerEmail: 'bob@example.com', cancellationReason: 'Fraude'),
  managedVoucher(1, 'ABCD-EFGH-JKMN-PQRS', initialAmount: 5000, balance: 2600, buyerEmail: 'alice@example.com', uses: [managedUse(1, amount: 2400)]),
];

Future<void> _openGiftVouchers(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is ManagementMenu), matching: find.text('Bons cadeaux')));
  await tester.pumpAndSettle();
}

Iterable<Uri> _listed(GiftVoucherApi api) => api.requests.where((r) => r.method == 'GET' && r.url.path.endsWith('/gift-vouchers')).map((r) => r.url);

void main() {
  setUpAll(loadAppFonts);

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the collector lists the vouchers, and searches and filters them $name', (tester) async {
      final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, managed: _vouchers());
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin', user: guide, size: size);
        await _openGiftVouchers(tester);

        expect(currentLocation(tester), '/admin/bons-cadeaux');
        expect(find.text('ABCD-EFGH-JKMN-PQRS'), findsOneWidget);
        expect(find.textContaining('alice@example.com'), findsOneWidget);
        expect(find.textContaining('26\u00a0€ sur 50\u00a0€'), findsOneWidget);
        expect(find.text('OFRT-WXYZ-2345-6789'), findsOneWidget);
        expect(find.text('Bon offert, winner@example.com'), findsOneWidget);
        expect(find.text('Annulé'), findsOneWidget);
        expectNoOverflow(tester);

        await tester.enterText(find.byKey(const Key('gift-voucher-search')), 'alice');
        await tester.pumpAndSettle(const Duration(seconds: 1));
        expect(_listed(api).last.queryParameters['search'], 'alice');
        expect(find.text('OFRT-WXYZ-2345-6789'), findsNothing);

        await tester.enterText(find.byKey(const Key('gift-voucher-search')), '');
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await tester.tap(find.byKey(const Key('gift-voucher-status')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Annulés').last);
        await tester.pumpAndSettle();
        expect(_listed(api).last.queryParameters['status'], 'cancelled');
        expect(find.text('CNCL-ABCD-EFGH-JKMN'), findsOneWidget);
        expect(find.text('ABCD-EFGH-JKMN-PQRS'), findsNothing);

        await tester.tap(find.byKey(const Key('gift-voucher-kind')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Offerts').last);
        await tester.pumpAndSettle();
        expect(_listed(api).last.queryParameters, {'status': 'cancelled', 'kind': 'offered'});
        expect(find.text('Aucun bon cadeau'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('the collector opens a voucher and sees its uses', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, managed: _vouchers());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux', user: guide, size: phone);

      await tester.tap(find.text('ABCD-EFGH-JKMN-PQRS'));
      await tester.pumpAndSettle();

      expect(currentLocation(tester), '/admin/bons-cadeaux/1');
      expect(find.text('Alice Martin'), findsOneWidget);
      expect(find.text('Utilisations'), findsOneWidget);
      expect(find.text('Champignons de Paimpont'), findsOneWidget);
      expect(find.textContaining('Val Morin'), findsOneWidget);
      expect(find.text('24\u00a0€'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });

  testWidgets('the collector offers a voucher of any amount to a recipient', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, managed: _vouchers());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux', user: guide, size: phone);

      await tester.tap(find.text('Offrir un bon'));
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/admin/bons-cadeaux/offrir');

      await tester.enterText(find.byKey(const Key('offer-amount')), 'beaucoup');
      await tester.enterText(find.byKey(const Key('offer-recipient')), 'pas un email');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.pumpAndSettle();
      expect(find.text('Indiquez un montant en euros.'), findsOneWidget);
      expect(find.text('Indiquez un email valide.'), findsOneWidget);
      expect(api.offers, isEmpty);

      await tester.enterText(find.byKey(const Key('offer-amount')), '450');
      await tester.enterText(find.byKey(const Key('offer-recipient')), 'winner@example.com');
      await tester.enterText(find.byKey(const Key('offer-beneficiary')), 'Bob');
      await tester.enterText(find.byKey(const Key('offer-message')), 'Bravo !');
      await tester.enterText(find.byKey(const Key('offer-reason')), 'Jeu concours de Noël');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.tap(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.pumpAndSettle();

      expect(api.offers.single, {'amount': 45000, 'recipient_email': 'winner@example.com', 'beneficiary_name': 'Bob', 'message': 'Bravo !', 'internal_reason': 'Jeu concours de Noël'});
      expect(api.requests.where((r) => r.url.path.endsWith('/gift-vouchers/offered')).single.headers['Authorization'], 'Bearer guide-token');
      expect(find.text('Bon offert envoyé à winner@example.com'), findsOneWidget);
      expect(currentLocation(tester), '/admin/bons-cadeaux/101');
      expectNoOverflow(tester);
    });
  });

  testWidgets('an offer refused without collector is told', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, offerRefusal: refusal(409, 'no_collector'));
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/offrir', user: guide, size: phone);

      await tester.enterText(find.byKey(const Key('offer-amount')), '20');
      await tester.enterText(find.byKey(const Key('offer-recipient')), 'winner@example.com');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.tap(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Aucun guide encaisseur'), findsOneWidget);
    });
  });

  testWidgets('the collector cancels a voucher with a reason, once told its uses stay due', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, managed: _vouchers());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/1', user: guide, size: phone);

      await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Annuler le bon'));
      await tester.tap(find.widgetWithText(OutlinedButton, 'Annuler le bon'));
      await tester.pumpAndSettle();
      expect(find.textContaining('restent dues'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Annuler le bon'));
      await tester.pumpAndSettle();
      expect(find.text('Indiquez le motif de l\'annulation.'), findsOneWidget);
      expect(api.cancellations, isEmpty);

      await tester.enterText(find.byKey(const Key('cancel-reason')), 'Bon émis par erreur');
      await tester.tap(find.widgetWithText(FilledButton, 'Annuler le bon'));
      await tester.pumpAndSettle();

      expect(api.cancellations, [(1, 'Bon émis par erreur')]);
      expect(find.text('Annulé'), findsOneWidget);
      expect(find.textContaining('Bon émis par erreur'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Annuler le bon'), findsNothing);
      expectNoOverflow(tester);
    });
  });

  testWidgets('a former collector sees his vouchers but does not offer any', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: const {'manage': true, 'offer': false}, managed: _vouchers());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux', user: guide, size: phone);

      expect(find.text('ABCD-EFGH-JKMN-PQRS'), findsOneWidget);
      expect(find.text('Offrir un bon'), findsNothing);
    });
  });

  testWidgets('a guide who is not a collector does not get the gift vouchers', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], managed: _vouchers());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin', user: guide, size: phone);
      expect(find.text('Bons cadeaux'), findsNothing);

      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux', user: guide, size: phone);
      expect(find.text('ABCD-EFGH-JKMN-PQRS'), findsNothing);
      expect(find.textContaining('réservés au guide encaisseur'), findsOneWidget);
      expect(_listed(api), isEmpty);
    });
  });

  testWidgets('the texts of an offer printed on the voucher stop at what fits its page', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/offrir', user: guide, size: phone);

      await tester.enterText(find.byKey(const Key('offer-amount')), '20');
      await tester.enterText(find.byKey(const Key('offer-recipient')), 'winner@example.com');
      await tester.enterText(find.byKey(const Key('offer-beneficiary')), 'b' * 70);
      await tester.enterText(find.byKey(const Key('offer-message')), 'm' * 350);
      await tester.pump();
      expect(find.text('300/300'), findsOneWidget);
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.tap(find.widgetWithText(FilledButton, 'Offrir le bon'));
      await tester.pumpAndSettle();

      expect(api.offers.single['beneficiary_name'], 'b' * 60);
      expect(api.offers.single['message'], 'm' * 300);
    });
  });

  for (final (field, key, limit) in [('beneficiary_name', 'offer-beneficiary', 60), ('message', 'offer-message', 300)]) {
    testWidgets('an offer with its $field refused as too long by the API is told on its field', (tester) async {
      final api = GiftVoucherApi(
        rambles: [balade(1, inDays: 2)],
        access: _collecting,
        offerRefusal: json({'status': 'invalid request', 'error': '$field is limited to $limit characters'}, status: 400),
      );
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/offrir', user: guide, size: phone);

        await tester.enterText(find.byKey(const Key('offer-amount')), '20');
        await tester.enterText(find.byKey(const Key('offer-recipient')), 'winner@example.com');
        await tester.ensureVisible(find.widgetWithText(FilledButton, 'Offrir le bon'));
        await tester.tap(find.widgetWithText(FilledButton, 'Offrir le bon'));
        await tester.pumpAndSettle();

        expect(find.descendant(of: find.byKey(Key(key)), matching: find.text('$limit caractères au plus.')), findsOneWidget);
        expect(find.textContaining('Une erreur est survenue'), findsNothing);
      });
    });
  }
}
