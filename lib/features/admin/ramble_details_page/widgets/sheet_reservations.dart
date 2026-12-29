import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/ramble_details_page/presence/presence_sync.dart';
import 'package:balade/features/admin/ramble_details_page/presence/roll_call_widgets.dart';
import 'package:balade/features/admin/ramble_details_page/ramble_sheet.dart';
import 'package:balade/features/admin/reservations_management/status_change/reservation_status_change.dart';
import 'package:balade/features/admin/reservations_management/widgets/booker_contact_buttons.dart';
import 'package:balade/features/admin/reservations_management/widgets/managed_participant_row.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_detail_sheet.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The figures of the feuille de balade: places taken, present, confirmed, to confirm, cancelled.
class SheetNumbers extends StatelessWidget {
  const SheetNumbers({super.key, required this.sheet, this.presence});

  final RambleSheet sheet;

  /// The roll call under way, when there is one: the presence it shows counts.
  final PresenceSync? presence;

  @override
  Widget build(BuildContext context) {
    final max = sheet.ramble.maxParticipants;
    final confirmed = sheet.count(ReservationStatus.confirmed), cancelled = sheet.count(ReservationStatus.cancelled);
    return NumbersLine(
      numbers: [
        (max == null ? '${sheet.placesTaken}' : '${sheet.placesTaken}/$max', 'places prises'),
        ('${sheet.presentCount(presence?.presenceOf)}/${sheet.placesTaken}', 'présents'),
        ('$confirmed', confirmed > 1 ? 'confirmées' : 'confirmée'),
        ('${sheet.count(ReservationStatus.pending)}', 'à confirmer'),
        ('$cancelled', cancelled > 1 ? 'annulées' : 'annulée'),
      ],
    );
  }
}

/// The reservations of the feuille de balade: the expected ones first, then the waiting list and the cancelled ones apart.
/// Searchable by name or email. [wide] lays each reservation out as a table row (desktop).
/// With a [presence], each expected participant gets a roll-call checkbox.
class SheetReservations extends StatefulWidget {
  const SheetReservations({super.key, required this.sheet, required this.wide, required this.onChanged, this.presence});

  final RambleSheet sheet;
  final bool wide;

  /// The roll call, from the day of the balade for its guide and the admin; null when not available.
  final PresenceSync? presence;

  /// A reservation changed: the sheet reloads.
  final VoidCallback onChanged;

  @override
  State<SheetReservations> createState() => _SheetReservationsState();
}

class _SheetReservationsState extends State<SheetReservations> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Reservation reservation) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return reservation.contactEmail.toLowerCase().contains(query) ||
        reservation.participants.any((p) => '${p.firstName} ${p.lastName}'.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final sections = [
      ('Attendues', sheet.expected.where(_matches).toList(), true),
      ('Liste d\'attente', sheet.waitingList.where(_matches).toList(), false),
      ('Annulées', sheet.cancelled.where(_matches).toList(), false),
    ];
    final shown = sections.fold<int>(0, (sum, s) => sum + s.$2.length);
    final presence = widget.presence;
    const gap = SizedBox(height: Valeurs.espace16);

    if (sheet.reservations.isEmpty) {
      return const ManagementPanel(
        children: [ManagementEmptyState(title: 'Aucune réservation', message: 'Personne n\'a encore réservé cette balade.')],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (presence != null && sheet.expectedParticipants.isNotEmpty) ...[
          RollCallBar(
            present: sheet.presentCount(presence.presenceOf),
            expected: sheet.placesTaken,
            pendingCount: presence.pendingCount,
            refusal: presence.refusal,
          ),
          gap,
        ],
        ManagementSearchField(label: 'Rechercher un nom ou un e-mail', controller: _search, onChanged: (_) => setState(() {})),
        gap,
        if (shown == 0)
          ManagementPanel(
            children: [
              ManagementEmptyState(
                title: 'Aucune réservation trouvée',
                message: 'Essayez un autre nom ou un autre e-mail.',
                action: OutlinedButton(onPressed: () => setState(_search.clear), child: const Text('Effacer la recherche')),
              ),
            ],
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              // The menu and the panel of the balade may leave too little room for the names
              final table = widget.wide && ManagementTable.fits(context, _columns, constraints.maxWidth);
              return ManagementTable(
                // On a phone, the tab says it
                caption: widget.wide ? 'Réservations' : null,
                columns: table ? _columns : null,
                rows: [
                  for (final (label, reservations, expected) in sections)
                    if (reservations.isNotEmpty) ...[
                      ManagementTableGroup('$label, ${reservations.length}', inTable: table),
                      for (final reservation in reservations)
                        _ReservationRow(reservation: reservation, wide: table, onChanged: widget.onChanged, presence: expected ? presence : null),
                    ],
                ],
              );
            },
          ),
      ],
    );
  }
}

/// The columns of the reservations of a balade on desktop; the participants go under each of them.
const _columns = [
  ManagementColumn('Personne qui réserve'),
  ManagementColumn('Statut', width: 150),
  ManagementColumn('Paiement', width: 130, isNumber: true),
  ManagementColumn('Contact', width: 120, isNumber: true),
];

class _ReservationRow extends StatelessWidget {
  const _ReservationRow({required this.reservation, required this.wide, required this.onChanged, this.presence});

  final Reservation reservation;
  final bool wide;
  final VoidCallback onChanged;
  final PresenceSync? presence;

  @override
  Widget build(BuildContext context) {
    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CellText(bookerName(reservation), style: TableText.name(context)),
        CellText(reservation.contactEmail, style: TableText.detail(context)),
      ],
    );
    final badge = ChangeableStatusBadge(reservation: reservation, onChanged: (_) => onChanged());
    final payment = Text(formatReservationPayment(reservation), textAlign: TextAlign.end, style: TableText.cell(context));
    final contact = BookerContactButtons(reservation: reservation);
    final participants = Column(
      children: [
        for (final participant in reservation.participants)
          if (presence case final presence?)
            _RollCallParticipant(participant: participant, presence: presence)
          else
            ManagedParticipantRow(participant: participant),
      ],
    );
    void open() => showReservationDetailSheet(context, reservation: reservation, onChanged: onChanged);

    if (wide) {
      return ManagementTableRow(
        columns: _columns,
        label: 'Ouvrir la réservation de ${bookerName(reservation)}',
        onTap: open,
        cells: [who, badge, payment, contact],
        below: Padding(
          padding: const EdgeInsets.only(bottom: Valeurs.espace8),
          child: participants,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagementRow(
          padding: const EdgeInsets.fromLTRB(Valeurs.espace12, Valeurs.espace8, Valeurs.espace4, 0),
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: who),
                  contact,
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: Valeurs.espace8),
                child: ManagementEnds(start: badge, end: payment),
              ),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(Valeurs.espace12, 0, Valeurs.espace12, Valeurs.espace8), child: participants),
      ],
    );
  }
}

/// A participant during the roll call: the whole row ticks or unticks them. Unticking unmarks them.
class _RollCallParticipant extends StatelessWidget {
  const _RollCallParticipant({required this.participant, required this.presence});

  final Participant participant;
  final PresenceSync presence;

  @override
  Widget build(BuildContext context) {
    final present = presence.presenceOf(participant) == true;
    void mark(bool value) => presence.mark(participant, value ? true : null);
    return InkWell(
      // The checkbox speaks for the row
      excludeFromSemantics: true,
      canRequestFocus: false,
      onTap: () => mark(!present),
      child: ManagedParticipantRow(
        participant: participant,
        leading: Transform.translate(
          offset: const Offset(-10, 0),
          child: PresenceCheckbox(name: '${participant.firstName} ${participant.lastName}', present: present, onChanged: mark),
        ),
      ),
    );
  }
}
