import 'package:balade/features/admin/reservations_management/providers/admin_reservations_provider.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/choice_button.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The statuses that filter the list, each with its count: « Toutes, 5 », then what waits for an action, then the
/// others. Tapping one filters the list on that status; tapping the selected one, or « Toutes », shows everything again.
class ReservationStatusFilter extends ConsumerWidget {
  const ReservationStatusFilter({super.key});

  static const _statuses = [
    (ReservationStatus.pending, 'À confirmer'),
    (ReservationStatus.confirmed, 'Confirmées'),
    (ReservationStatus.waitingList, 'Liste d\'attente'),
    (ReservationStatus.cancelled, 'Annulées'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(reservationStatusCountsProvider).valueOrNull;
    final selected = ref.watch(adminReservationsProvider.select((s) => s.filters.statuses));
    final selectedStatus = selected == null || selected.length != 1 ? null : ReservationStatus.tryParse(selected.single);

    void select(ReservationStatus? status) {
      final notifier = ref.read(adminReservationsProvider.notifier);
      final filters = ref.read(adminReservationsProvider).filters;
      notifier.updateFilters(filters.copyWith(statuses: status == null ? null : [status.apiValue]), token: ref.read(authenticationProvider)?.token, debounce: false);
    }

    Widget choice(String key, String label, int? count, {required bool selected, required VoidCallback onTap}) =>
        ChoiceButton(key: ValueKey('status-filter-$key'), label: [label, ?count].join(', '), background: Valeurs.couleurSurface, selected: selected, onTap: onTap);

    return Wrap(
      spacing: Valeurs.espace8,
      runSpacing: Valeurs.espace8,
      children: [
        choice(
          'all',
          'Toutes',
          counts == null || counts.isEmpty ? null : counts.values.fold<int>(0, (sum, n) => sum + n),
          selected: selectedStatus == null,
          onTap: () => select(null),
        ),
        for (final (status, label) in _statuses)
          choice(status.apiValue, label, counts?[status], selected: selectedStatus == status, onTap: () => select(selectedStatus == status ? null : status)),
      ],
    );
  }
}
