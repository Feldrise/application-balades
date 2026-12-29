import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where the booker confirms who comes, from the link of the confirmation request.
String confirmLocation(int reservationId) => '/mes-reservations/$reservationId/confirmer';

/// « Mes réservations », sorted by what is left to do: « À faire maintenant » (to confirm or to pay, with the call),
/// « À venir », then « Passées et annulées ».
class UserReservationsPage extends ConsumerWidget {
  const UserReservationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authed = ref.watch(authenticationProvider);
    if (authed == null) {
      return const SignInInvite(title: 'Mes réservations', message: 'Connectez-vous pour voir vos réservations', redirection: '/mes-reservations');
    }

    final now = ref.watch(reservationClockProvider)();
    final reservations = ref.watch(bookerReservationsProvider);

    return TunnelPage(
      title: 'Mes réservations',
      maxWidth: 848,
      children: [
        SizedBox(height: PublicLayout.isWide(context) ? Valeurs.espace32 : Valeurs.espace12),
        const PageHeading(title: 'Mes réservations'),
        const SizedBox(height: Valeurs.espace8),
        Text('Connecté avec ${authed.user.email}', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: Valeurs.espace32),
        reservations.when(
          loading: () => const PublicLoading(),
          error: (_, _) => Message(
            'Vérifiez votre connexion, puis réessayez.',
            title: 'Vos réservations n\'ont pas pu être chargées',
            kind: MessageKind.error,
            action: OutlinedButton(onPressed: () => ref.invalidate(userReservationsProvider), child: const Text('Réessayer')),
          ),
          data: (all) {
            if (all.isEmpty) return const _NoReservation();
            final progress = [for (final (reservation, ramble) in all) BookingProgress(reservation, ramble: ramble, now: now)];
            progress.sort((a, b) => (a.rambleDate ?? DateTime(0)).compareTo(b.rambleDate ?? DateTime(0)));
            final todo = progress.where((p) => p.actionNeeded).toList();
            final upcoming = progress.where((p) => !p.actionNeeded && !p.isPast && !p.isCancelled).toList();
            final past = progress.where((p) => !p.actionNeeded && (p.isPast || p.isCancelled)).toList().reversed.toList();
            // One yellow button per screen: for the first thing to do, the most urgent one, a confirmation before a payment
            final first = todo.where((p) => p.canConfirmNow).firstOrNull ?? todo.firstOrNull;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (title, items) in [('À faire maintenant', todo), ('À venir', upcoming), ('Passées et annulées', past)])
                  if (items.isNotEmpty) ...[
                    SectionHeading(title: title),
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.only(top: Valeurs.espace24),
                        child: _ReservationBlock(progress: item, first: item == first),
                      ),
                    const SizedBox(height: Valeurs.espace48),
                  ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The call of a reservation to do now: confirm (and pay), or pay what is left. Yellow for the [first] of them only.
class _NextAction extends StatelessWidget {
  const _NextAction({required this.progress, required this.first});

  final BookingProgress progress;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final id = progress.reservation.id;
    final (label, location) = progress.canConfirmNow
        ? (progress.pays ? 'Confirmer et payer' : 'Confirmer', confirmLocation(id))
        : ('Payer ${formatMoney(progress.amountDue)}', reservationPaymentLocation(id));
    void go() => context.go(location);
    return first ? CallToActionButton(label: label, onPressed: go) : OutlinedButton(onPressed: go, child: Text(label));
  }
}

/// « Parking de l'étang, devant le panneau, Étang des Gayeulles, Rennes »: where to meet, then the place or the town,
/// unless the meeting point already names it.
String _meetingAndPlace(Ramble? ramble, String? booked) {
  final point = ramble?.meetingPoint?.trim() ?? '';
  final place = (ramble?.location ?? booked)?.trim() ?? '';
  if (point.isEmpty || place.isEmpty) return point + place;
  return point.toLowerCase().contains(place.toLowerCase()) ? point : '$point, $place';
}

/// A reservation in the list: the cover (not on a phone), the title, when and where, the status in words, who and how
/// much, what comes next, and the call when there is something to do. Touching it opens the reservation, as
/// its chevron tells.
class _ReservationBlock extends StatefulWidget {
  const _ReservationBlock({required this.progress, required this.first});

  final BookingProgress progress;
  final bool first;

  @override
  State<_ReservationBlock> createState() => _ReservationBlockState();
}

class _ReservationBlockState extends State<_ReservationBlock> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = widget.progress;
    final Reservation reservation = progress.reservation;
    final Ramble? ramble = progress.ramble;
    final date = progress.rambleDate;
    final place = _meetingAndPlace(ramble, reservation.ramble?.location);
    final when = [if (date != null) '${dayAndMonth(date)} à ${hourOf(date)}', if (place.isNotEmpty) place].join(', ');
    const gap = SizedBox(height: Valeurs.espace12);

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(
            reservation.ramble?.title ?? ramble?.title ?? 'Balade',
            style: text.titleLarge?.copyWith(decoration: _hovered ? TextDecoration.underline : null, decorationThickness: 1.5),
          ),
        ),
        if (when.isNotEmpty) ...[gap, Text(when, style: text.bodyLarge)],
        gap,
        BookingStatusText(status: progress.status),
        gap,
        Text('${participantsCount(reservation.participants.length)}, ${formatReservationAmount(reservation)}', style: text.bodyLarge),
        if (!progress.isCancelled) ...[gap, Text(progress.nextStep, style: text.bodyLarge)],
        if (progress.actionNeeded) ...[gap, _NextAction(progress: progress, first: widget.first)],
      ],
    );

    return PublicBlock(
      padding: EdgeInsets.zero,
      child: Semantics(
        container: true,
        link: true,
        child: FocusRing(
          borderRadius: BorderRadius.circular(Valeurs.coinBloc),
          child: InkWell(
            onTap: () => context.go('/mes-reservations/${reservation.id}'),
            onHover: (hovered) => setState(() => _hovered = hovered),
            borderRadius: BorderRadius.circular(Valeurs.coinBloc),
            child: Padding(
              padding: const EdgeInsets.all(Valeurs.espace24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (PublicLayout.isWide(context)) ...[
                    SizedBox(width: 128, height: 96, child: RambleCover(ramble: ramble)),
                    const SizedBox(width: Valeurs.espace24),
                  ],
                  Expanded(child: words),
                  const SizedBox(width: Valeurs.espace8),
                  const Icon(LucideIcons.chevronRight),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoReservation extends StatelessWidget {
  const _NoReservation();

  @override
  Widget build(BuildContext context) => EmptyState(
    living: Living.wagtail,
    pose: Pose.loupe,
    title: 'Pas encore de réservation',
    message: 'Choisissez une balade au programme : vous réservez sans payer.',
    isPage: false,
    action: CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
  );
}
