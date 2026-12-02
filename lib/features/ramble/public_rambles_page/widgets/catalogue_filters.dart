import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The filters of the catalogue besides the calendar: the zones, then « Avec Vera » for each guide of [guides].
/// A filter touched again is removed. They wrap on desktop, and scroll on one line on a phone ([scrolls]).
class CatalogueFilterChips extends StatelessWidget {
  const CatalogueFilterChips({
    super.key,
    required this.zone,
    required this.onZone,
    required this.guides,
    required this.guide,
    required this.onGuide,
    this.scrolls = false,
    this.padding = EdgeInsets.zero,
  });

  final String? zone;
  final ValueChanged<String?> onZone;
  final List<Guide> guides;
  final Guide? guide;
  final ValueChanged<Guide?> onGuide;
  final bool scrolls;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final MapEntry(key: value, value: label) in rambleZoneLabels.entries)
        _Chip(label: label, selected: zone == value, onTap: () => onZone(zone == value ? null : value)),
      for (final candidate in guides)
        _Chip(
          label: 'Avec ${candidate.firstName}',
          leading: GuidePortrait(guide: candidate, size: 28),
          selected: guide?.id == candidate.id,
          onTap: () => onGuide(guide?.id == candidate.id ? null : candidate),
        ),
    ];
    if (!scrolls) {
      return Padding(
        padding: padding,
        child: Wrap(spacing: 8, runSpacing: 8, children: chips),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (i, chip) in chips.indexed) ...[if (i > 0) const SizedBox(width: 8), chip],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap, this.leading});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Charte.shadowGreen : Charte.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? Charte.shadowGreen : Charte.line, width: 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 40,
            padding: EdgeInsets.only(left: leading != null ? 5 : 14, right: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 7)],
                Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: selected ? Colors.white : Charte.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The search field of the catalogue, round and sober.
class CatalogueSearchField extends StatelessWidget {
  const CatalogueSearchField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(99),
      borderSide: const BorderSide(color: Charte.line, width: 1.5),
    );
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Champignons, oiseaux, Paimpont…',
        prefixIcon: const Icon(Icons.search, color: Charte.shadowGreen),
        filled: true,
        fillColor: Charte.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: border,
        border: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: Charte.shadowGreen, width: 2)),
      ),
    );
  }
}
