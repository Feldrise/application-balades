import 'package:balade/core/widgets/whole_words.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/reservations_management/status_change/reservation_status_change.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// « 23 janv, 14h ».
String _when(Reservation reservation) {
  final date = reservation.ramble?.date?.toLocal();
  return date == null ? 'Date à définir' : '${dayShort(date)}, ${hourOf(date)}';
}

String _rambleTitle(Reservation reservation) => reservation.ramble?.title ?? 'Balade n° ${reservation.rambleId}';

/// A reservation in the list, on a phone or a tablet: the booker and the status, the balade, then date, participants and payment.
/// The whole row opens the detail.
class ReservationRow extends StatelessWidget {
  const ReservationRow({super.key, required this.reservation, required this.onOpen, required this.onChanged});

  final Reservation reservation;
  final VoidCallback onOpen;

  /// Called with the reservation once its status was changed from the badge.
  final ValueChanged<Reservation> onChanged;

  @override
  Widget build(BuildContext context) {
    final count = reservation.participants.length;
    return ManagementRow(
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(Valeurs.espace12, Valeurs.espace4, Valeurs.espace12, Valeurs.espace8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementEnds(
            start: Text(bookerName(reservation), style: TableText.name(context)),
            end: ChangeableStatusBadge(reservation: reservation, onChanged: onChanged),
          ),
          Text(_rambleTitle(reservation), style: TableText.cell(context)),
          ManagementEnds(
            start: Text('${_when(reservation)}, $count participant${count > 1 ? 's' : ''}', style: TableText.detail(context)),
            end: Text(formatReservationPayment(reservation), style: TableText.cell(context)),
          ),
        ],
      ),
    );
  }
}

/// The columns of the desktop table; [selectable] adds the checkbox of the bulk actions.
List<ManagementColumn> reservationColumns({required bool selectable}) => [
  if (selectable) const ManagementColumn('Choisir', width: 48),
  const ManagementColumn('Personne qui réserve'),
  const ManagementColumn('Balade'),
  const ManagementColumn('Participants', width: 110, isNumber: true),
  const ManagementColumn('Statut', width: 172),
  const ManagementColumn('Paiement', width: 140, isNumber: true),
];

/// A heading that sorts the table, with an arrow when it is the one sorting it.
class SortableHeading extends StatelessWidget {
  const SortableHeading({super.key, required this.label, required this.active, required this.ascending, required this.onSort});

  final String label;
  final bool active;
  final bool ascending;
  final VoidCallback onSort;

  static const _clear = 6.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: 'Trier par ${label.toLowerCase()}',
      // The ring stays inside the table, that clips what goes past it, and clear of the words, still on the edge of their column
      child: Transform.translate(
        offset: const Offset(-_clear, 0),
        child: FocusRing(
          gap: -FocusRing.width,
          child: InkWell(
            onTap: onSort,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Valeurs.pageCible, minWidth: Valeurs.pageCible),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _clear),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: WholeWords(child: Text(label, style: TableText.heading(context))),
                      ),
                      if (active) Icon(ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown, size: 16, color: Valeurs.couleurTexteSecond),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reservation in the desktop table. [selection] is its checkbox, null when the account cannot act on several reservations.
class ReservationTableRow extends StatelessWidget {
  const ReservationTableRow({
    super.key,
    required this.reservation,
    required this.selection,
    required this.selected,
    required this.onOpen,
    required this.onChanged,
  });

  final Reservation reservation;
  final Widget? selection;
  final bool selected;
  final VoidCallback onOpen;
  final ValueChanged<Reservation> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget two(String first, TextStyle? style, String second) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WholeWords(
          child: Text(first, style: style, maxLines: TableText.lines(context)),
        ),
        WholeWords(
          child: Text(second, style: TableText.detail(context), maxLines: TableText.lines(context)),
        ),
      ],
    );

    return ManagementTableRow(
      columns: reservationColumns(selectable: selection != null),
      label: 'Ouvrir la réservation de ${bookerName(reservation)}',
      onTap: onOpen,
      selected: selected,
      cells: [
        ?selection,
        two(bookerName(reservation), TableText.name(context), reservation.contactEmail),
        two(_rambleTitle(reservation), TableText.cell(context), _when(reservation)),
        Text('${reservation.participants.length}', style: TableText.cell(context)),
        ChangeableStatusBadge(reservation: reservation, onChanged: onChanged),
        Text(formatReservationPayment(reservation), textAlign: TextAlign.end, style: TableText.cell(context)),
      ],
    );
  }
}
