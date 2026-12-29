import 'package:balade/core/widgets/loading.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/reservations_management/providers/admin_reservations_provider.dart';
import 'package:balade/features/admin/reservations_management/providers/bulk_actions_provider.dart';
import 'package:balade/features/admin/reservations_management/widgets/bulk_actions_toolbar.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_detail_sheet.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_filters_sheet.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_row.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_status_filter.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The reservations of the management area: the search and the statuses that filter the list,
/// rows on a phone and a tablet, a full table with bulk actions on desktop. A guide only sees the reservations of their balades.
class AdminReservationsPage extends ConsumerStatefulWidget {
  const AdminReservationsPage({super.key});

  @override
  ConsumerState<AdminReservationsPage> createState() => _AdminReservationsPageState();
}

class _AdminReservationsPageState extends ConsumerState<AdminReservationsPage> {
  late final TextEditingController _search = TextEditingController(text: ref.read(adminReservationsProvider).filters.search ?? '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String? get _token => ref.read(authenticationProvider)?.token;

  void _reload() {
    if (_token == null) return;
    ref.read(adminReservationsProvider.notifier).loadReservations(token: _token);
  }

  void _onSearchChanged(String value) {
    final filters = ref.read(adminReservationsProvider).filters;
    ref.read(adminReservationsProvider.notifier).updateFilters(filters.copyWith(search: value.isEmpty ? null : value), token: _token);
  }

  Future<void> _openFilters() async {
    final filters = ref.read(adminReservationsProvider).filters;
    final chosen = await showReservationFiltersSheet(context, current: filters);
    if (chosen != null) ref.read(adminReservationsProvider.notifier).updateFilters(chosen, token: _token, debounce: false);
  }

  void _onSort(String sortBy) {
    final sort = ref.read(adminReservationsProvider).sort;
    final next = sort.copyWith(sortBy: sortBy, sortAscending: sort.sortBy == sortBy ? !sort.sortAscending : false);
    ref.read(adminReservationsProvider.notifier).updateSort(next, token: _token);
  }

  void _clearFilters() {
    _search.clear();
    ref.read(adminReservationsProvider.notifier).clearFilters(token: _token);
  }

  void _export() {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export en cours de développement')));
  }

  void _open(Reservation reservation) {
    showReservationDetailSheet(context, reservation: reservation, onChanged: _reload, onOpenRamble: () => context.go('/admin/balade/${reservation.rambleId}'));
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = ManagementBreakpoints.isPhone(context);
    final isDesktop = ManagementBreakpoints.isDesktop(context);

    return Column(
      children: [
        Expanded(
          child: ManagementScrollPage(
            onRefresh: () async => _reload(),
            header: ManagementPageHeader(
              title: 'Réservations',
              icons: [
                if (isPhone)
                  IconButton(tooltip: 'Exporter', onPressed: _export, icon: const Icon(LucideIcons.download))
                else
                  IconButton(tooltip: 'Actualiser', onPressed: _reload, icon: const Icon(LucideIcons.refreshCw)),
              ],
              actions: [if (!isPhone) OutlinedButton.icon(onPressed: _export, icon: const Icon(LucideIcons.download), label: const Text('Exporter'))],
              below: ManagementSearchField(label: 'Personne qui réserve, e-mail, balade', controller: _search, onChanged: _onSearchChanged),
            ),
            children: [
              const ReservationStatusFilter(),
              const SizedBox(height: Valeurs.espace8),
              _Content(onOpen: _open, onReload: _reload, onSort: _onSort, onFilters: _openFilters, onClearFilters: _clearFilters, desktop: isDesktop),
            ],
          ),
        ),
        if (isDesktop) const BulkActionsToolbar(),
      ],
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.onOpen,
    required this.onReload,
    required this.onSort,
    required this.onFilters,
    required this.onClearFilters,
    required this.desktop,
  });

  final ValueChanged<Reservation> onOpen;
  final VoidCallback onReload;
  final ValueChanged<String> onSort;
  final VoidCallback onFilters;
  final VoidCallback onClearFilters;

  /// The bulk actions and the sorts of a desktop screen: in the headings of the table, or above the rows that take its
  /// place with a large text.
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminReservationsProvider);
    final reservations = state.reservations;

    if (state.isLoading && reservations.isEmpty) return const ManagementLoading();

    if (state.error != null) {
      return ManagementLoadError(title: 'Impossible de charger les réservations', message: state.error!, retry: onReload);
    }

    final table = ManagementBreakpoints.hasTable(context);
    final selectable = desktop && canBulkReservations(ref);
    final bulk = selectable ? ref.watch(bulkActionsProvider) : null;
    final notifier = ref.read(bulkActionsProvider.notifier);
    final activeFilters = activeSheetFilters(state.filters);
    final total = state.pagination.total;

    void changed(Reservation updated) {
      ref.read(adminReservationsProvider.notifier).refreshReservation(updated);
      onReload();
    }

    final filters = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.only(right: Valeurs.espace12),
            child: Loading.small(),
          ),
        TextButton.icon(
          onPressed: onFilters,
          icon: const Icon(LucideIcons.slidersHorizontal),
          label: Text(activeFilters == 0 ? 'Filtres' : 'Filtres, $activeFilters'),
        ),
      ],
    );

    if (reservations.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: Alignment.centerRight, child: filters),
          const SizedBox(height: Valeurs.espace8),
          ManagementPanel(
            children: [
              ManagementEmptyState(
                title: 'Aucune réservation',
                message: state.filters.hasActiveFilters
                    ? 'Aucune réservation ne correspond à ces filtres.'
                    : 'Les réservations apparaîtront ici dès qu\'une personne aura réservé.',
                action: state.filters.hasActiveFilters ? OutlinedButton(onPressed: onClearFilters, child: const Text('Effacer les filtres')) : null,
              ),
            ],
          ),
        ],
      );
    }

    final allSelected = reservations.every((r) => bulk?.selectedReservationIds.contains(r.id) ?? false);
    Widget sortable(String label, String key) =>
        SortableHeading(label: label, active: state.sort.sortBy == key, ascending: state.sort.sortAscending, onSort: () => onSort(key));
    final first = selectable ? 1 : 0;
    final selectAll = FocusRing(
      gap: -FocusRing.width,
      child: Checkbox(
        key: const ValueKey('select-all-reservations'),
        semanticLabel: 'Choisir toutes les réservations',
        value: allSelected,
        onChanged: (_) => allSelected ? notifier.clearSelection() : notifier.selectAll([for (final r in reservations) r.id]),
      ),
    );
    final byBooker = sortable('Personne qui réserve', 'contact_email');
    final byStatus = sortable('Statut', 'status');
    Widget selection(Reservation reservation) => FocusRing(
      gap: -FocusRing.width,
      child: Checkbox(
        key: ValueKey('select-reservation-${reservation.id}'),
        semanticLabel: 'Choisir la réservation de ${bookerName(reservation)}',
        value: bulk!.selectedReservationIds.contains(reservation.id),
        onChanged: (_) => notifier.toggleSelection(reservation.id),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagementTable(
          caption: '$total réservation${total > 1 ? 's' : ''}',
          trailing: filters,
          columns: table ? reservationColumns(selectable: selectable) : null,
          headings: {if (selectable) 0: selectAll, first: byBooker, first + 3: byStatus},
          rows: [
            if (desktop && !table)
              Wrap(
                spacing: Valeurs.espace24,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [if (selectable) selectAll else const SizedBox.shrink(), byBooker, byStatus],
              ),
            for (final reservation in reservations)
              if (table)
                ReservationTableRow(
                  reservation: reservation,
                  selection: selectable ? selection(reservation) : null,
                  selected: bulk?.selectedReservationIds.contains(reservation.id) ?? false,
                  onOpen: () => onOpen(reservation),
                  onChanged: changed,
                )
              else if (selectable)
                Row(
                  children: [
                    selection(reservation),
                    Expanded(
                      child: ReservationRow(reservation: reservation, onOpen: () => onOpen(reservation), onChanged: changed),
                    ),
                  ],
                )
              else
                ReservationRow(reservation: reservation, onOpen: () => onOpen(reservation), onChanged: changed),
          ],
        ),
        if (state.pagination.totalPages > 1) _Pagination(pagination: state.pagination),
      ],
    );
  }
}

class _Pagination extends ConsumerWidget {
  const _Pagination({required this.pagination});

  final AdminReservationsPaginationState pagination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminReservationsProvider.notifier);
    final token = ref.read(authenticationProvider)?.token;
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Page précédente',
            onPressed: pagination.hasPreviousPage ? () => notifier.previousPage(token: token) : null,
            icon: const Icon(LucideIcons.chevronLeft),
          ),
          Text('Page ${pagination.page} sur ${pagination.totalPages}', style: Theme.of(context).textTheme.labelSmall),
          IconButton(
            tooltip: 'Page suivante',
            onPressed: pagination.hasNextPage ? () => notifier.nextPage(token: token) : null,
            icon: const Icon(LucideIcons.chevronRight),
          ),
        ],
      ),
    );
  }
}
