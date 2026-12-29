import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/ramble_details_page/widgets/ramble_sheet_actions.dart';
import 'package:balade/features/navigation/public/text_links.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The top of the feuille de balade: the title, the date and time, the meeting point, which opens Maps, and the
/// [numbers]. [icons] sit in the corner (the « ⋯ » menu).
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.ramble, required this.numbers, this.icons = const []});

  final Ramble ramble;
  final Widget numbers;
  final List<Widget> icons;

  @override
  Widget build(BuildContext context) {
    final date = ramble.localDate;
    final place = ramble.meetingPoint?.isNotEmpty == true ? ramble.meetingPoint! : ramble.location;

    return ManagementPageHeader(
      title: ramble.title,
      back: BackLink(label: 'Balades', onTap: () => context.go('/admin')),
      icons: icons,
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Valeurs.espace8,
            children: [
              Text(date == null ? 'Date à définir' : '${dayLong(date)}, ${ramble.hourText}', style: Theme.of(context).textTheme.bodyMedium),
              if (place != null && place.isNotEmpty)
                UnderlinedLink(label: place, semanticLabel: '$place, ouvrir la carte', inInk: true, onTap: () => openMeetingPoint(context, ramble)),
            ],
          ),
          numbers,
        ],
      ),
    );
  }
}
