import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/widgets/booker_page_frame.dart';
import 'package:balade/features/reservations/widgets/reservation_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One reservation of the booker: the target of the link of the confirmation request, after login.
class ReservationDetailsPage extends ConsumerWidget {
  const ReservationDetailsPage({super.key, required this.reservationId});

  final int reservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authed = ref.watch(authenticationProvider);

    if (authed == null) {
      return BookerPageFrame(
        title: 'Ma réservation',
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, color: theme.colorScheme.primary, size: 40),
                  const SizedBox(height: 12),
                  Text('Connectez-vous pour voir votre réservation', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.go(Uri(path: '/connexion', queryParameters: {'redirection': '/mes-reservations/$reservationId'}).toString()),
                    icon: const Icon(Icons.login),
                    label: const Text('Se connecter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final reservationAsync = ref.watch(reservationProvider(reservationId));
    final refresh = IconButton(
      onPressed: () {
        ref.invalidate(reservationProvider(reservationId));
        ref.invalidate(reservationRambleProvider);
      },
      icon: const Icon(Icons.refresh),
      tooltip: 'Actualiser',
    );

    return BookerPageFrame(
      title: 'Ma réservation',
      leading: IconButton(onPressed: () => context.go('/mes-reservations'), icon: const Icon(Icons.arrow_back), tooltip: 'Mes réservations'),
      actions: [refresh],
      child: reservationAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Impossible de charger cette réservation', style: theme.textTheme.titleMedium),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref.invalidate(reservationProvider(reservationId)),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (reservation) => ReservationDetail(reservation: reservation),
      ),
    );
  }
}
