import 'package:balade/features/admin/rambles_management/managed_rambles.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/navigation/public/choice_button.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The filters above the balades list: quick choices, then a guide (admin only) and a type.
class RamblesFilterBar extends ConsumerWidget {
  const RamblesFilterBar({super.key, required this.rambles, required this.showGuideFilter});

  /// All the managed balades, to offer only the guides and types they have.
  final List<Ramble> rambles;
  final bool showGuideFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(rambleListQueryProvider);
    void update(RambleListQuery Function(RambleListQuery) change) => ref.read(rambleListQueryProvider.notifier).update(change);

    final guides = <int, Guide>{
      for (final r in rambles)
        for (final g in r.guides) g.id: g,
    }.values.toList()..sort((a, b) => a.firstName.compareTo(b.firstName));
    final types = {for (final r in rambles) r.type}.toList()..sort();

    return Wrap(
      spacing: Valeurs.espace8,
      runSpacing: Valeurs.espace8,
      children: [
        for (final filter in RambleListFilter.values)
          ChoiceButton(
            label: filter.label,
            background: Valeurs.couleurSurface,
            selected: query.filter == filter,
            onTap: () => update((q) => q.copyWith(filter: filter)),
          ),
        if (showGuideFilter && guides.isNotEmpty)
          _MenuChoice<int>(
            label: query.guideId == null ? 'Tous les guides' : guides.where((g) => g.id == query.guideId).map((g) => g.firstName).firstOrNull ?? 'Guide',
            selected: query.guideId != null,
            allLabel: 'Tous les guides',
            options: {for (final g in guides) g.id: '${g.firstName} ${g.lastName}'.trim()},
            onSelected: (id) => update((q) => q.copyWith(guideId: () => id)),
          ),
        if (types.length > 1 || query.type != null)
          _MenuChoice<String>(
            label: query.type == null ? 'Tous les types' : rambleTypeLabels[query.type] ?? query.type!,
            selected: query.type != null,
            allLabel: 'Tous les types',
            options: {for (final t in types) t: rambleTypeLabels[t] ?? t},
            onSelected: (type) => update((q) => q.copyWith(type: () => type)),
          ),
      ],
    );
  }
}

/// A choice opening a menu of [options], with a first entry [allLabel] that clears it.
class _MenuChoice<T extends Object> extends StatelessWidget {
  const _MenuChoice({required this.label, required this.selected, required this.allLabel, required this.options, required this.onSelected});

  final String label;
  final bool selected;
  final String allLabel;
  final Map<T, String> options;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: () => onSelected(null), child: Text(allLabel)),
        for (final entry in options.entries) MenuItemButton(onPressed: () => onSelected(entry.key), child: Text(entry.value)),
      ],
      builder: (context, controller, _) => ChoiceButton(
        label: label,
        background: Valeurs.couleurSurface,
        selected: selected,
        trailing: LucideIcons.chevronDown,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
