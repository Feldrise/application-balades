import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// « C'est réservé ! », where a reservation lands once saved `/balades/:id/reservee`: booked, booked and confirmed
/// within 3 days of the balade, or in the waiting list; the recap like a ticket, then what comes next.
class ReservationBookedPage extends ConsumerWidget {
  const ReservationBookedPage({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final now = ref.watch(reservationClockProvider)();
    final pays = ramble?.paymentEnabled ?? false;
    final confirmed = reservation.status == 'confirmed';
    final waiting = reservation.status == 'waiting_list';
    final title = waiting ? 'Vous êtes en liste d\'attente' : (confirmed ? 'C\'est réservé et confirmé !' : 'C\'est réservé !');
    final date = (reservation.ramble?.date ?? ramble?.date)?.toLocal();

    return TunnelPage(
      maxWidth: 680,
      children: [
        Center(
          child: ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', height: wide ? 190 : 150)),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 28, color: Charte.ink),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'Un récapitulatif part à ${reservation.contactEmail}. Pensez à regarder vos courriers indésirables.',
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
                        if (date != null) Text(dateAndHour(date), style: text.bodyMedium),
                        Text(reservation.participants.map((p) => p.firstName).join(', '), style: text.bodyMedium?.copyWith(color: Charte.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AmountLine(label: 'Total estimé', amount: formatReservationAmount(reservation), strong: true),
              Text(
                !pays
                    ? 'Rien à payer en ligne.'
                    : confirmed
                    ? 'À payer depuis votre réservation, par carte ou bon cadeau, même après la balade.'
                    : 'À payer en confirmant, par carte ou bon cadeau.',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        if (waiting)
          const TunnelNotice(
            'Toute votre réservation passera en entier dès que des places se libèrent. On vous écrit à ce moment-là.',
            kind: NoticeKind.warning,
          )
        else ...[
          const BlockTitle('La suite'),
          StepsTimeline(
            steps: bookingSteps(
              rambleDate: date,
              pays: pays,
              meetingPoint: meetingPointOf(ramble),
              guides: ramble?.guides ?? const [],
              now: now,
              bookedToday: true,
              confirmed: confirmed,
            ),
            current: confirmed ? 2 : 1,
          ),
        ],
        const SizedBox(height: 32),
        Wrap(
          spacing: 18,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
            TextButton.icon(onPressed: () => context.go('/balades'), icon: const Icon(Icons.arrow_forward), label: const Text('Retour au programme')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Vous la retrouverez dans « Mes réservations », en vous connectant avec cet email.', style: text.bodySmall),
      ],
    );
  }
}
