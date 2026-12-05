import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('formatCents', () {
    test('drops the decimals of whole euros', () => expect(formatCents(3100), '31\u00a0€'));
    test('uses a decimal comma for cents', () => expect(formatCents(1850), '18,50\u00a0€'));
    test('keeps the leading zero of small amounts', () => expect(formatCents(5), '0,05\u00a0€'));
    test('shows a free reservation as Gratuit', () => expect(formatCents(0), 'Gratuit'));
  });

  group('formatEuros', () {
    test('formats a tariff amount in euros', () => expect(formatEuros(12.5), '12,50\u00a0€'));
    test('formats a round tariff without decimals', () => expect(formatEuros(6), '6\u00a0€'));
  });

  group('paymentTiming', () {
    test('promises no payment without online payment', () => expect(paymentTiming(pays: false), 'Rien à payer en ligne.'));
    test('opens the payment with the confirmation, even after the balade', () {
      expect(paymentTiming(pays: true), 'Le paiement s\'ouvre à la confirmation et reste possible même après la balade.');
      expect(paymentTiming(pays: true, confirmed: true), contains('même après la balade'));
    });
  });

  group('confirmationWindow', () {
    test(
      'spans two days',
      () => expect(confirmationWindow(DateTime(2026, 11, 28, 10), DateTime(2026, 11, 30, 22)), 'entre le 28 novembre et le 30 novembre à 22h'),
    );
    test('says one day once', () => expect(confirmationWindow(DateTime(2026, 11, 28, 10), DateTime(2026, 11, 28, 22)), 'le 28 novembre, avant 22h'));
  });
}
