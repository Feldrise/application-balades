import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// « C'est réservé », where a reservation lands once saved `/balades/:id/reservee`: booked, booked and confirmed
/// within 3 days of the balade, or in the waiting list. Aligned on the left, the reservation itself is the centrepiece,
/// as a ticket (the date in large, the number and the total on the stub), the creator beside it; then what comes next.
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
    final title = waiting ? 'Vous êtes en liste d\'attente' : (confirmed ? 'C\'est réservé et confirmé' : 'C\'est réservé');
    final date = (reservation.ramble?.date ?? ramble?.date)?.toLocal();

    final ticket = ReservationTicket(
      main: BookedRamble(reservation: reservation, ramble: ramble, date: date, who: participantsCount(reservation.participants.length)),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StubLine(label: 'Réservation', value: 'n°\u00a0${reservation.id}'),
          const SizedBox(height: 12),
          StubLine(label: 'Total estimé', value: formatReservationAmount(reservation), strong: true),
          const SizedBox(height: 8),
          Text(paymentTiming(pays: pays, confirmed: confirmed), style: text.bodySmall?.copyWith(color: Charte.ochreText)),
        ],
      ),
    );

    return TunnelPage(
      title: title,
      maxWidth: 1000,
      children: [
        TunnelTitle(title: title, intro: 'Un récapitulatif part à ${reservation.contactEmail}. Pensez à regarder vos courriers indésirables.'),
        SizedBox(height: wide ? 36 : 24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: ticket),
              const SizedBox(width: 24),
              ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', height: 200)),
            ],
          )
        else
          ticket,
        SizedBox(height: wide ? 48 : 32),
        if (waiting)
          const TunnelNotice(
            'Toute votre réservation passera en entier dès que des places se libèrent. On vous écrit à ce moment-là.',
            kind: NoticeKind.warning,
          )
        else ...[
          const BlockTitle('La suite'),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: StepsTimeline(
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
          ),
        ],
        const SizedBox(height: 32),
        Wrap(
          spacing: 24,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
            UnderlinedLink(label: 'Retour au programme', onTap: () => context.go('/balades')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Vous la retrouverez dans « Mes réservations », en vous connectant avec cet email.', style: text.bodySmall),
      ],
    );
  }
}

/// The main part of the ticket of a reservation: the cover, the date and time in large, the title, the meeting point
/// with the guides, and [who] comes.
class BookedRamble extends StatelessWidget {
  const BookedRamble({super.key, required this.reservation, required this.ramble, required this.date, required this.who});

  final Reservation reservation;
  final Ramble? ramble;
  final DateTime? date;
  final String who;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final date = this.date;
    final guides = (ramble?.guides ?? const []).map((guide) => guide.firstName).join(' et ');
    final where = [?meetingPointOf(ramble), if (guides.isNotEmpty) 'avec $guides'].join(', ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RambleThumb(ramble: ramble, width: wide ? 120 : 84, height: wide ? 120 : 84, stamp: false),
        SizedBox(width: wide ? 22 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (date != null) Text('${dayLong(date)}, ${hourOf(date)}', style: text.headlineLarge?.copyWith(fontSize: wide ? 30 : 23, height: 1.1)),
              const SizedBox(height: 6),
              Text(reservation.ramble?.title ?? ramble?.title ?? 'Votre balade', style: text.titleLarge?.copyWith(fontSize: wide ? 20 : 18)),
              if (where.isNotEmpty) ...[const SizedBox(height: 4), Text(capitalized(where), style: text.bodyLarge?.copyWith(color: Charte.muted))],
              const SizedBox(height: 10),
              Text(who, style: text.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
