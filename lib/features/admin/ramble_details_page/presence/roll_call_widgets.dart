import 'package:balade/core/motion.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The large roll-call checkbox: a touch zone of 48 px around a 28 px box, for one-handed use at the meeting point.
class PresenceCheckbox extends StatelessWidget {
  const PresenceCheckbox({super.key, required this.name, required this.present, required this.onChanged});

  /// The participant, for the screen readers.
  final String name;
  final bool present;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Présence de $name',
      checked: present,
      button: true,
      excludeSemantics: true,
      onTap: () => onChanged(!present),
      child: FocusRing(
        gap: -4,
        child: InkResponse(
          onTap: () => onChanged(!present),
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: gestureDuration(context),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: present ? Valeurs.couleurVert : Valeurs.couleurSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: present ? Valeurs.couleurVert : Valeurs.couleurTexteSecond, width: 2),
                ),
                child: present ? const Icon(LucideIcons.check, size: 20, color: Valeurs.couleurSurface) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The state of the roll call: « X / Y présents », whether every change reached the API, and why the API refused them.
class RollCallBar extends StatelessWidget {
  const RollCallBar({super.key, required this.present, required this.expected, required this.pendingCount, this.refusal});

  final int present;
  final int expected;
  final int pendingCount;
  final String? refusal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final synced = pendingCount == 0;
    final color = synced ? Valeurs.couleurVert : Valeurs.couleurAvertissement;
    return ManagementPanel(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace12, vertical: Valeurs.espace8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text('$present / $expected présents', style: theme.textTheme.titleMedium),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(synced ? LucideIcons.cloudCheck : LucideIcons.cloudUpload, size: 18, color: color),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      synced ? 'Synchronisé' : '$pendingCount modification${pendingCount > 1 ? 's' : ''} en attente',
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              if (refusal != null && !synced)
                Row(
                  children: [
                    const Icon(LucideIcons.circleAlert, size: 18, color: Valeurs.couleurErreur),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(refusal!, style: theme.textTheme.labelSmall?.copyWith(color: Valeurs.couleurErreur)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
