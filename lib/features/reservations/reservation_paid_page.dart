import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_voucher_payment_field.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_booked_page.dart';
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

    final ticket = ReservationTicket(
      main: BookedRamble(
        reservation: reservation,
        ramble: ramble,
        date: date,
        who: '${participantsCount(reservation.participants.length)} : ${reservation.participants.map((p) => p.firstName).join(', ')}',
      ),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StubLine(label: 'Réservation', value: 'n°\u00a0${reservation.id}'),
          const SizedBox(height: 12),
          StubLine(label: 'Total', value: formatReservationAmount(reservation), strong: true),
          for (final use in payment?.vouchers ?? const <GiftVoucherUse>[]) ...[
            const SizedBox(height: 6),
            Text(giftVoucherUsedText(use), style: text.bodySmall?.copyWith(color: Charte.shadowGreen)),
          ],
          if (byCard != null && byCard > 0) ...[
            const SizedBox(height: 6),
            Text('Payé par carte : ${formatMoney(byCard)}', style: text.bodySmall?.copyWith(color: Charte.ochreText)),
          ],
        ],
      ),
    );

    return TunnelPage(
      title: 'Merci, c\'est payé',
      maxWidth: 1000,
      children: [
        TunnelTitle(
          title: 'Merci, c\'est payé',
          intro: date == null ? 'Votre réservation est réglée.' : 'Votre réservation est réglée. Rendez-vous le ${dateAndHour(date).toLowerCase()}.',
        ),
        SizedBox(height: wide ? 36 : 24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: ticket),
              const SizedBox(width: 24),
              ExcludeSemantics(child: Image.asset('assets/illustrations/femme-panier.webp', height: 200)),
            ],
          )
        else
          ticket,
        if (ramble != null) ...[
          SizedBox(height: wide ? 32 : 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: MeetingPanel(ramble: ramble, date: date),
          ),
        ],
        const SizedBox(height: 28),
        Wrap(
          spacing: 24,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
            UnderlinedLink(label: 'Offrir une balade à quelqu\'un', onTap: () => context.go('/bon-cadeau')),
          ],
        ),
      ],
    );
  }
}
