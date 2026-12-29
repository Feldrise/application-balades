import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// A participant of a reservation in the management area: name, and tariff on the right.
/// An unknown tariff reads « tarif à préciser ». In a list, the texts are those of the tables.
class ManagedParticipantRow extends StatelessWidget {
  const ManagedParticipantRow({super.key, required this.participant, this.leading, this.dense = true});

  final Participant participant;

  /// Before the name, sized by itself, e.g. the roll-call checkbox. A plain person icon by default.
  final Widget? leading;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tariff = formatParticipantTariff(participant);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        children: [
          leading ??
              const Padding(
                padding: EdgeInsets.only(right: Valeurs.espace8),
                child: Icon(LucideIcons.user, size: 16, color: Valeurs.couleurTexteSecond),
              ),
          Expanded(
            child: ManagementEnds(
              start: Text('${participant.firstName} ${participant.lastName}', style: dense ? TableText.cell(context) : text.bodyMedium),
              end: Text(
                tariff,
                style: (dense ? TableText.detail(context) : text.labelSmall)?.copyWith(
                  color: participant.priceMissing ? Valeurs.couleurAvertissement : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
