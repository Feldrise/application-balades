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
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where the booker confirms who comes, from the link of the confirmation request.
String confirmLocation(int reservationId) => '/mes-reservations/$reservationId/confirmer';

/// « Mes réservations », sorted by what is left to do: « À faire maintenant » (to confirm or to pay, with the call),
/// « À venir », then « Passées et annulées », in grey.
class UserReservationsPage extends ConsumerWidget {
  const UserReservationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authed = ref.watch(authenticationProvider);
    if (authed == null) {
      return const SignInInvite(title: 'Mes réservations', message: 'Connectez-vous pour voir vos réservations', redirection: '/mes-reservations');
    }

    final wide = PublicLayout.isWide(context);
    final now = ref.watch(reservationClockProvider)();
    final reservations = ref.watch(bookerReservationsProvider);

    return TunnelPage(
      title: 'Mes réservations',
      maxWidth: 860,
      children: [
        TunnelTitle(overline: 'Votre espace', title: 'Mes réservations', intro: 'Connecté avec ${authed.user.email}'),
        SizedBox(height: wide ? 36 : 28),
        reservations.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TunnelNotice('Vos réservations n\'ont pas pu être chargées.', kind: NoticeKind.error),
              const SizedBox(height: 12),
              TextButton.icon(onPressed: () => ref.invalidate(userReservationsProvider), icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
            ],
          ),
          data: (all) {
            if (all.isEmpty) return const _NoReservation();
            final progress = [for (final (reservation, ramble) in all) BookingProgress(reservation, ramble: ramble, now: now)];
            progress.sort((a, b) => (a.rambleDate ?? DateTime(0)).compareTo(b.rambleDate ?? DateTime(0)));
            final todo = progress.where((p) => p.actionNeeded).toList();
            final upcoming = progress.where((p) => !p.actionNeeded && !p.isPast && !p.isCancelled).toList();
            final past = progress.where((p) => !p.actionNeeded && (p.isPast || p.isCancelled)).toList().reversed.toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (todo.isNotEmpty) ...[
                  const Overline('À faire maintenant'),
                  const SizedBox(height: 12),
                  for (final item in todo) ...[
                    TicketBox(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ReservationRow(progress: item),
                          const SizedBox(height: 12),
                          Align(
                            alignment: wide ? Alignment.centerRight : Alignment.centerLeft,
                            child: _NextAction(progress: item),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 24),
                ],
                if (upcoming.isNotEmpty) ...[
                  const Overline('À venir'),
                  const SizedBox(height: 8),
                  for (final (i, item) in upcoming.indexed) ...[if (i > 0) const Filet() else const SizedBox(height: 8), _ReservationRow(progress: item)],
                  const SizedBox(height: 40),
                ],
                if (past.isNotEmpty) ...[
                  const Overline('Passées et annulées', color: Charte.muted),
                  const SizedBox(height: 8),
                  for (final (i, item) in past.indexed) ...[
                    if (i > 0) const Filet() else const SizedBox(height: 8),
                    _ReservationRow(progress: item, dim: true),
                  ],
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The call of a reservation to do now: confirm (and pay), or pay what is left.
class _NextAction extends StatelessWidget {
  const _NextAction({required this.progress});

  final BookingProgress progress;

  @override
  Widget build(BuildContext context) {
    final id = progress.reservation.id;
    if (progress.canConfirmNow) {
      return CallToActionButton(label: progress.pays ? 'Confirmer et payer' : 'Confirmer', onPressed: () => context.go(confirmLocation(id)));
    }
    return CallToActionButton(label: 'Payer ${formatMoney(progress.amountDue)}', onPressed: () => context.go(reservationPaymentLocation(id)));
  }
}

/// A reservation in the list: the cover with its date, the title, when and where, the status, who and how much, and
/// what comes next. Opens the reservation.
class _ReservationRow extends StatelessWidget {
  const _ReservationRow({required this.progress, this.dim = false});

  final BookingProgress progress;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final Reservation reservation = progress.reservation;
    final Ramble? ramble = progress.ramble;
    final date = progress.rambleDate;
    final place = reservation.ramble?.location ?? ramble?.location ?? '';
    final when = [
      if (date != null) ...[capitalized(dayShort(date)), hourOf(date)],
      if (place.isNotEmpty) place,
    ].join(' · ');

    return FocusRing(
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.go('/mes-reservations/${reservation.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RambleThumb(ramble: ramble, width: wide ? 132 : 100, height: wide ? 96 : 76, grey: dim),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservation.ramble?.title ?? ramble?.title ?? 'Balade',
                      style: text.titleLarge?.copyWith(fontSize: wide ? 19 : 17, color: dim ? Charte.muted : Charte.ink),
                    ),
                    const SizedBox(height: 3),
                    if (when.isNotEmpty) Text(when, style: text.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        BookingStatusPill(status: progress.status),
                        Text('${participantsCount(reservation.participants.length)} · ${formatReservationAmount(reservation)}', style: text.bodySmall),
                      ],
                    ),
                    if (!dim) ...[const SizedBox(height: 6), Text(progress.nextStep, style: text.bodyMedium?.copyWith(fontSize: 14))],
                  ],
                ),
              ),
              // The row opens the reservation: the chevron tells so, on a phone too.
              Padding(
                padding: EdgeInsets.only(top: wide ? 30 : 24, left: wide ? 8 : 4),
                child: const Icon(Icons.chevron_right, color: Charte.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoReservation extends StatelessWidget {
  const _NoReservation();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', height: 150)),
          const SizedBox(height: 12),
          Text('Pas encore de réservation', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            'Choisissez une balade au programme : vous réservez sans payer.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Charte.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => context.go('/balades'), child: const Text('Voir le programme')),
        ],
      ),
    );
  }
}
