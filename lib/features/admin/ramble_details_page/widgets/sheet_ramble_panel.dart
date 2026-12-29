import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/ramble_details_page/widgets/ramble_sheet_actions.dart';
import 'package:balade/features/navigation/public/text_links.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// The balade on its feuille: Modifier and Dupliquer, then the practical information, the tarifs and the
/// description, and apart, the way to cancel it.
class SheetRamblePanel extends ConsumerWidget {
  const SheetRamblePanel({super.key, required this.ramble, required this.canEdit, required this.canDuplicate, this.onCancel});

  final Ramble ramble;
  final bool canEdit;
  final bool canDuplicate;

  /// Asks to cancel the balade; null when the account cannot, or when it is done.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guides = ramble.guides.map((g) => [g.firstName, g.lastName].whereType<String>().join(' ').trim()).where((n) => n.isNotEmpty).join(', ');
    final documents = ramble.additionalDocumentsUrl;

    return ManagementPanel(
      divided: false,
      children: [
        Padding(
          padding: const EdgeInsets.all(Valeurs.espace16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('La balade', style: theme.textTheme.titleMedium?.copyWith(fontSize: Valeurs.texte17)),
              ),
              if (canEdit || canDuplicate) ...[
                const SizedBox(height: Valeurs.espace8),
                Wrap(
                  spacing: Valeurs.espace8,
                  runSpacing: Valeurs.espace8,
                  children: [
                    if (canEdit) FilledButton(onPressed: () => context.go('/admin/modifier-balade/${ramble.id}'), child: const Text('Modifier')),
                    if (canDuplicate) OutlinedButton(onPressed: () => duplicateRamble(context, ref, ramble), child: const Text('Dupliquer')),
                  ],
                ),
              ],
              _Fact('État', child: RambleStatusLabel(ramble: ramble)),
              if (ramble.isCancelled)
                _Fact('Motif de l\'annulation', value: ramble.cancellationReason?.isNotEmpty == true ? ramble.cancellationReason! : 'Sans motif'),
              if (guides.isNotEmpty) _Fact(ramble.guides.length > 1 ? 'Guides' : 'Guide', value: guides),
              if (ramble.location?.isNotEmpty == true) _Fact('Lieu', value: ramble.location!),
              if (ramble.meetingPoint?.isNotEmpty == true) _Fact('Rendez-vous', value: ramble.meetingPoint!),
              if (ramble.durationText != null) _Fact('Durée', value: ramble.durationText!),
              _Fact('Difficulté', value: rambleDifficultyLabels[ramble.difficulty] ?? ramble.difficulty),
              _Fact('Capacité', value: ramble.maxParticipants == null ? 'Sans limite' : '${ramble.maxParticipants} places'),
              _Fact('Tarifs', value: ramble.prices.isEmpty ? 'Gratuit' : ramble.prices.map((p) => '${p.label} ${formatEuros(p.amount)}').join('\n')),
              if (ramble.equipmentNeeded?.isNotEmpty == true) _Fact('Équipement', value: ramble.equipmentNeeded!),
              if (ramble.prerequisites?.isNotEmpty == true) _Fact('Conditions', value: ramble.prerequisites!),
              if (documents?.isNotEmpty == true)
                UnderlinedLink(
                  label: 'Documents complémentaires',
                  onTap: () => launchUrl(Uri.parse(documents!), mode: LaunchMode.externalApplication),
                ),
              if (ramble.description?.isNotEmpty == true) _Fact('Description', value: ramble.description!),
              if (onCancel != null) ...[
                const Divider(height: Valeurs.espace32),
                UnderlinedLink(label: 'Annuler la balade', color: Valeurs.couleurErreur, acts: true, onTap: onCancel),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Something to know about the balade: what it is, then its [value], or a [child] of another kind.
class _Fact extends StatelessWidget {
  const _Fact(this.label, {this.value, this.child});

  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace8),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.labelSmall),
            child ?? Text(value!, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
