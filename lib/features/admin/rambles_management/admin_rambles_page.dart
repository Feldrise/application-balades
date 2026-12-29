import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/rambles_management/managed_rambles.dart';
import 'package:balade/features/admin/rambles_management/widgets/ramble_row.dart';
import 'package:balade/features/admin/rambles_management/widgets/rambles_filter_bar.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/guides/providers/current_guide_provider.dart';
import 'package:balade/features/ramble/ramble_permissions.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The balades list of the management area: grouped by period, a table on desktop, the search and the filters above.
class AdminRamblesPage extends ConsumerWidget {
  const AdminRamblesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rambles = ref.watch(managedRamblesProvider);
    final query = ref.watch(rambleListQueryProvider);
    final permission = ref.watch(permissionProvider);
    final canCreate = canCreateBalade(permission, ref.watch(isFunctionalGuideProvider));

    return ManagementScrollPage(
      onRefresh: () => ref.refresh(managedRamblesProvider.future),
      header: ManagementPageHeader(
        title: 'Balades',
        actions: [
          if (canCreate)
            FilledButton.icon(onPressed: () => context.go('/admin/nouvelle-balade'), icon: const Icon(LucideIcons.plus), label: const Text('Nouvelle balade')),
        ],
        below: ManagementSearchField(
          label: 'Rechercher une balade, un lieu, un guide',
          onChanged: (value) => ref.read(rambleListQueryProvider.notifier).update((q) => q.copyWith(search: value)),
        ),
      ),
      children: rambles.when(
        skipLoadingOnRefresh: false,
        loading: () => const [ManagementLoading()],
        error: (error, _) => [ManagementLoadError(title: 'Impossible de charger les balades', retry: () => ref.invalidate(managedRamblesProvider))],
        data: (all) => [
          RamblesFilterBar(rambles: all, showGuideFilter: permission?.isAdmin() == true),
          const SizedBox(height: Valeurs.espace16),
          _RamblesList(groups: groupRambles(all, query), filter: query.filter),
        ],
      ),
    );
  }
}

/// « 5 balades à venir ».
String _count(int count, RambleListFilter filter) {
  final s = count > 1 ? 's' : '';
  return '$count balade$s ${switch (filter) {
    RambleListFilter.upcoming => 'à venir',
    RambleListFilter.published => 'publiée$s',
    RambleListFilter.drafts => 'en brouillon',
    RambleListFilter.cancelled => 'annulée$s',
    RambleListFilter.past => 'passée$s',
  }}';
}

class _RamblesList extends ConsumerWidget {
  const _RamblesList({required this.groups, required this.filter});

  final List<RambleGroup> groups;
  final RambleListFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (groups.isEmpty) {
      return ManagementPanel(
        children: [
          ManagementEmptyState(
            title: 'Aucune balade',
            message: 'Aucune balade ne correspond à ces filtres.',
            action: OutlinedButton(onPressed: () => ref.invalidate(rambleListQueryProvider), child: const Text('Effacer les filtres')),
          ),
        ],
      );
    }
    final table = ManagementBreakpoints.hasTable(context);
    return ManagementTable(
      caption: _count(groups.fold<int>(0, (sum, g) => sum + g.rambles.length), filter),
      columns: table ? rambleColumns : null,
      rows: [
        for (final group in groups) ...[
          ManagementTableGroup('${group.label}, ${group.rambles.length}', inTable: table),
          for (final ramble in group.rambles) table ? RambleTableRow(ramble: ramble) : RambleRow(ramble: ramble),
        ],
      ],
    );
  }
}
