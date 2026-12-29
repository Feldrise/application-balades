import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_voucher_payment_field.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_details_page.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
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
          loading: () => const TunnelPage(children: [PublicLoading()]),
          error: (_, _) => const ReservationFailed(),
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
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final date = (reservation.ramble?.date ?? ramble?.date)?.toLocal();
    final byCard = payment?.byCard;
    final help = Theme.of(context).textTheme.bodySmall;

    return PublicPage(
      title: 'Merci, c\'est payé',
      children: [
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PublicOpening(
                words: PageHeading(
                  title: 'Merci, c\'est payé',
                  lead: date == null
                      ? 'Votre réservation est réglée.'
                      : 'Votre réservation est réglée. Rendez-vous le ${dayInSentence(date)} à ${hourOf(date)}.',
                ),
                scene: const Scene(living: Living.deer, pose: Pose.dos, height: 270),
              ),
              PublicColumns(
                asideFirst: true,
                aside: ReservationTicket(
                  reservation: reservation,
                  ramble: ramble,
                  total: 'Total',
                  after: [
                    for (final use in payment?.vouchers ?? const <GiftVoucherUse>[]) Text(giftVoucherUsedText(use), style: help),
                    if (byCard != null && byCard > 0) AmountLine(label: 'Payé par carte', amount: formatMoney(byCard)),
                  ],
                ),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ramble != null) ...[MeetingPanel(ramble: ramble), const SizedBox(height: Valeurs.espace24)],
                    Wrap(
                      spacing: Valeurs.espace24,
                      runSpacing: Valeurs.espace12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
                        UnderlinedLink(label: 'Offrir une balade à quelqu\'un', onTap: () => context.go('/bon-cadeau')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
