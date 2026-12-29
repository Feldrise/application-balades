import 'package:balade/core/widgets/whole_words.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/rambles_management/managed_rambles.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// « Sam 23 janv ».
String _day(Ramble ramble) => ramble.localDate == null ? 'À définir' : capitalized(DateFormat('EEE d MMM', 'fr').format(ramble.localDate!).replaceAll('.', ''));

/// The zone first, to spot a misplaced balade.
String _place(Ramble ramble) => [?ramble.zoneLabel, if (ramble.location?.isNotEmpty == true) ramble.location!].join(', ');

String _guides(Ramble ramble) => ramble.guides.isEmpty ? 'Sans guide' : ramble.guides.map((g) => g.firstName).join(', ');

void _open(BuildContext context, Ramble ramble) => context.go('/admin/balade/${ramble.id}');

/// The places taken over the capacity, « 9/12 ».
class PlacesCount extends StatelessWidget {
  const PlacesCount({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final max = ramble.maxParticipants;
    final taken = placesTaken(ramble);
    return Text(
      max == null ? 'Sans limite' : '$taken/$max',
      semanticsLabel: max == null ? 'Places sans limite' : '$taken places prises sur $max',
      style: TableText.cell(context),
    );
  }
}

/// A balade in the list, on a phone or a tablet: the whole row opens the feuille de balade.
class RambleRow extends StatelessWidget {
  const RambleRow({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final place = _place(ramble);
    return ManagementRow(
      onTap: () => _open(context, ramble),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text([_day(ramble), if (ramble.localDate != null) ramble.hourText].join(', '), style: TableText.cell(context))),
              const SizedBox(width: Valeurs.espace8),
              RambleStatusLabel(ramble: ramble, dense: true),
            ],
          ),
          Text(ramble.title, style: TableText.name(context)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text([if (place.isNotEmpty) place, _guides(ramble)].join(', '), style: TableText.detail(context))),
              const SizedBox(width: Valeurs.espace8),
              PlacesCount(ramble: ramble),
            ],
          ),
        ],
      ),
    );
  }
}

/// The columns of the desktop table.
const rambleColumns = [
  ManagementColumn('Date', width: 120),
  ManagementColumn('Balade'),
  ManagementColumn('Guide', width: 180),
  ManagementColumn('Places', width: 110, isNumber: true),
  ManagementColumn('État', width: 130),
];

/// A balade in the desktop table.
class RambleTableRow extends StatelessWidget {
  const RambleTableRow({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final place = _place(ramble);
    return ManagementTableRow(
      columns: rambleColumns,
      label: 'Ouvrir la balade ${ramble.title}',
      onTap: () => _open(context, ramble),
      cells: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_day(ramble), style: TableText.cell(context)),
            if (ramble.localDate != null) Text(ramble.hourText, style: TableText.detail(context)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WholeWords(
              child: Text(ramble.title, style: TableText.name(context), maxLines: TableText.lines(context)),
            ),
            if (place.isNotEmpty)
              WholeWords(
                child: Text(place, style: TableText.detail(context), maxLines: TableText.lines(context)),
              ),
          ],
        ),
        WholeWords(
          child: Text(_guides(ramble), style: TableText.cell(context), maxLines: TableText.lines(context, most: 2)),
        ),
        PlacesCount(ramble: ramble),
        RambleStatusLabel(ramble: ramble, dense: true),
      ],
    );
  }
}
