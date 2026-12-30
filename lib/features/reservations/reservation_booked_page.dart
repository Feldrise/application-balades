import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// « C'est réservé », where a reservation lands once saved `/balades/:id/reservee`: booked, booked and confirmed
/// within 3 days of the balade, or in the waiting list. A scene, the ticket of the reservation, and what comes next:
/// nothing is yellow, nothing is asked.
class ReservationBookedPage extends ConsumerWidget {
  const ReservationBookedPage({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final now = ref.watch(reservationClockProvider)();
    final pays = ramble?.paymentEnabled ?? false;
    final confirmed = reservation.status == 'confirmed';
    final waiting = reservation.status == 'waiting_list';
    final title = waiting ? 'Vous êtes en liste d\'attente' : (confirmed ? 'C\'est réservé et confirmé' : 'C\'est réservé');

    return PublicPage(
      title: title,
      children: [
        PageTop(
          child: PublicOpening(
            onHill: true,
            words: PageHeading(title: title, lead: 'Un récapitulatif part à ${reservation.contactEmail}. Pensez à regarder vos courriers indésirables.'),
            scene: const Scene(living: Living.chanterelle, pose: Pose.loupe, height: 270),
          ),
        ),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PublicColumns(
                asideFirst: true,
                aside: ReservationTicket(
                  reservation: reservation,
                  ramble: ramble,
                  total: 'Total estimé',
                  after: [
                    const SizedBox(height: Valeurs.espace8),
                    Text(
                      paymentTiming(pays: pays, confirmed: confirmed),
                      style: text.bodySmall,
                    ),
                  ],
                ),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (waiting)
                      const Message(
                        'Toute votre réservation passera en entier dès que des places se libèrent. On vous écrit à ce moment-là.',
                        kind: MessageKind.warning,
                      )
                    else
                      PublicBlock(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SectionHeading(title: 'La suite'),
                            const SizedBox(height: Valeurs.espace16),
                            StepsTimeline(
                              steps: bookingSteps(
                                rambleDate: (reservation.ramble?.date ?? ramble?.date)?.toLocal(),
                                pays: pays,
                                meetingPoint: meetingPointOf(ramble),
                                guides: ramble?.guides ?? const [],
                                now: now,
                                bookedToday: true,
                                confirmed: confirmed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: Valeurs.espace24),
                    Wrap(
                      spacing: Valeurs.espace24,
                      runSpacing: Valeurs.espace12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton(onPressed: () => context.go('/mes-reservations/${reservation.id}'), child: const Text('Voir ma réservation')),
                        UnderlinedLink(label: 'Retour au programme', onTap: () => context.go('/balades')),
                      ],
                    ),
                    const SizedBox(height: Valeurs.espace16),
                    Text('Vous la retrouverez dans « Mes réservations », en vous connectant avec cet email.', style: text.bodySmall),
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
