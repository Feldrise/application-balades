import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/navigation/routes.dart';
import 'package:balade/features/newsletter/newsletter_service.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../management/management_app.dart';
import '../support/fake_card_payments.dart';

/// Pumps the routed app on [location] as a visitor (not signed in), on a screen of [size], paying by card with
/// [cardPayments]. Must run inside [withFakeApi] with the same [api].
Future<void> pumpPublicApp(WidgetTester tester, {required FakeApi api, required String location, required Size size, FakeCardPayments? cardPayments}) async {
  await initializeDateFormatting('fr');
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reservationsServiceProvider.overrideWithValue(ReservationsService(client: MockClient(api.handle))),
        giftVouchersServiceProvider.overrideWithValue(GiftVouchersService(client: MockClient(api.handle))),
        newsletterServiceProvider.overrideWithValue(NewsletterService(client: MockClient(api.handle))),
        cardPaymentsProvider.overrideWithValue(cardPayments ?? FakeCardPayments()),
      ],
      child: MaterialApp.router(
        theme: appTheme(),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: router(null, initialLocation: location),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Fails when the last pump raised any framework error (overflows included), naming the widget at fault.
void expectNoOverflow(WidgetTester tester) {
  final errors = <String>[];
  for (Object? error = tester.takeException(); error != null; error = tester.takeException()) {
    final culprit = error is FlutterError ? error.diagnostics.map((d) => '$d').where((line) => line.contains('/lib/')).take(1).join() : '';
    errors.add(['$error'.split('\n').take(6).join(' / '), culprit].where((part) => part.isNotEmpty).join(' — '));
  }
  expect(errors, isEmpty);
}
