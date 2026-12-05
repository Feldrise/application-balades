import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_voucher_payment_field.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_details_page.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reservation_paid_page.freezed.dart';

/// Where a reservation lands once paid.
String paidLocation(int reservationId) => '/mes-reservations/$reservationId/payee';

/// What the payment page just paid: by card, and with each gift voucher used.
@freezed
abstract class PaymentMade with _$PaymentMade {
  const factory PaymentMade({
    /// In cents, when the card paid the rest.
    int? byCard,
    @Default(<GiftVoucherUse>[]) List<GiftVoucherUse> vouchers,
  }) = _PaymentMade;
}

/// « Merci, c'est payé ! » `/mes-reservations/:id/payee`: the recap, the meeting point with the guides, a way back to
/// the reservation and an invitation to offer a balade.
class ReservationPaidPage extends ConsumerWidget {
  const ReservationPaidPage({super.key, required this.reservationId, this.payment});

  final int reservationId;

  /// What was just paid; null when the page is reloaded.
  final PaymentMade? payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authenticationProvider) == null) {
      return SignInInvite(title: 'Ma réservation', message: 'Connectez-vous pour voir votre réservation', redirection: '/mes-reservations/$reservationId');
    }
    return ref
        .watch(reservationProvider(reservationId))
        .when(
          loading: () => const TunnelPage(
            children: [SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))],
          ),
          error: (_, _) => TunnelPage(
            children: [
              BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
              const TunnelNotice('Impossible de charger cette réservation.', kind: NoticeKind.error),
            ],
          ),
          data: (reservation) => _Paid(reservation: reservation, payment: payment),
        );
  }
}

class _Paid extends ConsumerWidget {
  const _Paid({required this.reservation, required this.payment});

  final Reservation reservation;
  final PaymentMade? payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final date = (reservation.ramble?.date ?? ramble?.date)?.toLocal();
    final byCard = payment?.byCard;

    return TunnelPage(
      title: 'Merci, c\'est payé\u00a0!',
      maxWidth: 680,
      children: [
        Center(
          child: ExcludeSemantics(child: Image.asset('assets/illustrations/femme-panier.webp', height: wide ? 190 : 150)),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Merci, c\'est payé\u00a0!',
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 28, color: Charte.ink),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            date == null ? 'Votre réservation est réglée.' : 'Votre réservation est réglée. Rendez-vous ${dateAndHour(date)}.',
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: Charte.muted),
          ),
        ),
        const SizedBox(height: 28),
        TicketBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RambleThumb(ramble: ramble, width: 104, height: 78),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reservation.ramble?.title ?? ramble?.title ?? 'Votre balade', style: text.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${participantsCount(reservation.participants.length)} : ${reservation.participants.map((p) => p.firstName).join(', ')}',
                          style: text.bodyMedium?.copyWith(color: Charte.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AmountLine(label: 'Total', amount: formatReservationAmount(reservation)),
              for (final use in payment?.vouchers ?? const <GiftVoucherUse>[]) ...[
                const SizedBox(height: 4),
                Text(giftVoucherUsedText(use), style: text.bodySmall?.copyWith(color: Charte.shadowGreen)),
              ],
              if (byCard != null && byCard > 0) AmountLine(label: 'Payé par carte', amount: formatMoney(byCard)),
            ],
          ),
        ),
        if (ramble != null) ...[const SizedBox(height: 20), MeetingPanel(ramble: ramble, date: date)],
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
            TextButton(onPressed: () => context.go('/bon-cadeau'), child: const Text('Offrir une balade à quelqu\'un')),
          ],
        ),
      ],
    );
  }
}
