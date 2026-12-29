import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:flutter/material.dart';

/// The zone of a balade: one button per zone of [rambleZoneLabels], side by side, none chosen beforehand so that the
/// guide cannot leave the wrong zone by oversight. Required: the form does not validate without a zone.
class ZoneField extends FormField<String> {
  ZoneField({super.key, super.initialValue, required ValueChanged<String> onChanged})
    : super(
        validator: (value) => value == null ? 'Choisissez la zone de la balade' : null,
        builder: (field) {
          final theme = Theme.of(field.context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Zone', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [for (final MapEntry(:key, :value) in rambleZoneLabels.entries) ButtonSegment(value: key, label: Text(value))],
                selected: {?field.value},
                emptySelectionAllowed: true,
                direction: narrowForText(field.context) ? Axis.vertical : Axis.horizontal,
                selectedIcon: const Icon(LucideIcons.check),
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  field.didChange(selection.single);
                  onChanged(selection.single);
                },
              ),
              if (field.hasError) ...[
                const SizedBox(height: 6),
                Text(
                  field.errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          );
        },
      );
}
