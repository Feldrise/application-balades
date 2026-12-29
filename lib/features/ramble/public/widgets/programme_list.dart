import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/features/ramble/public/widgets/places_text.dart';
import 'package:balade/features/ramble/public/widgets/ramble_cover.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The rows of a programme in a single white block, a hairline between two of them: one compares by going down.
class ProgrammeList extends StatelessWidget {
  const ProgrammeList({super.key, required this.rows});

  final List<ProgrammeRow> rows;

  @override
  Widget build(BuildContext context) => PublicBlock(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[if (i > 0) const Divider(height: 1), row],
      ],
    ),
  );
}

/// The programme could not be loaded: said in place of the list, never as if there were no balade.
class ProgrammeFailed extends StatelessWidget {
  const ProgrammeFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Message(
    'Vérifiez votre connexion, puis réessayez.',
    title: 'Le programme n\'a pas pu être chargé',
    kind: MessageKind.error,
    action: OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
  );
}

/// A balade in a programme, always in this order: the date, the cover, the title with the place, the guides and the
/// time, the price and the places, a chevron. The whole row opens [sessionToOpen]; the [otherDates] of the balade open
/// their own page. [sessions] holds several ones when the balade goes out more than once on that day. In a narrow list
/// the cover and the chevron leave, and the price goes under the words.
class ProgrammeRow extends StatefulWidget {
  const ProgrammeRow({super.key, required this.sessions, this.otherDates = const []});

  final List<Ramble> sessions;
  final List<Ramble> otherDates;

  @override
  State<ProgrammeRow> createState() => _ProgrammeRowState();
}

class _ProgrammeRowState extends State<ProgrammeRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sessions = widget.sessions;
    final ramble = sessions.first;
    final from = ramble.fromPrice;
    final several = sessions.length > 1;

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ramble.title, style: text.titleLarge?.copyWith(decoration: _hovered ? TextDecoration.underline : null, decorationThickness: 1.5)),
        const SizedBox(height: Valeurs.espace4),
        if (placeAndGuides(ramble).isNotEmpty) Text(placeAndGuides(ramble), style: text.bodyLarge),
        if (several)
          for (final session in sessions)
            Text(
              sessionText(session),
              style: text.titleMedium?.copyWith(
                color: session.isFull
                    ? Valeurs.couleurErreur
                    : session.isFew
                    ? Valeurs.couleurAvertissement
                    : Valeurs.couleurEncre,
              ),
            )
        else if (ramble.hourText.isNotEmpty)
          Text([ramble.hourText, if (ramble.durationText != null) 'pendant ${ramble.durationText}'].join(', '), style: text.bodyLarge),
        if (widget.otherDates.isNotEmpty) _OtherDates(ramble: ramble, dates: widget.otherDates),
      ],
    );
    final price = from == null
        ? null
        : Text(from == 0 ? 'Gratuit' : '${ramble.prices.length > 1 ? 'dès ' : ''}${euros(from)}', softWrap: false, style: text.titleMedium);

    void open() => context.go('/balades/${sessionToOpen(sessions).id}');

    return Semantics(
      container: true,
      link: true,
      child: FocusRing(
        borderRadius: BorderRadius.circular(Valeurs.coinBloc),
        gap: -3,
        child: InkWell(
          onTap: open,
          onHover: (hovered) => setState(() => _hovered = hovered),
          borderRadius: BorderRadius.circular(Valeurs.coinBloc),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The room of the list, not of the screen, once the text has grown
              final room = constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
              if (room >= 576) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace24, vertical: Valeurs.espace16),
                  child: Row(
                    children: [
                      _RowDate(date: ramble.localDate, width: 84),
                      const SizedBox(width: Valeurs.espace24),
                      SizedBox(width: 128, height: 96, child: RambleCover(ramble: ramble)),
                      const SizedBox(width: Valeurs.espace24),
                      Expanded(child: words),
                      const SizedBox(width: Valeurs.espace24),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: MediaQuery.textScalerOf(context).scale(144)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ?price,
                            if (!several) PlacesText(ramble: ramble, textAlign: TextAlign.right),
                          ],
                        ),
                      ),
                      const SizedBox(width: Valeurs.espace24),
                      const Icon(LucideIcons.chevronRight),
                    ],
                  ),
                );
              }

              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  words,
                  const SizedBox(height: Valeurs.espace4),
                  Wrap(
                    spacing: Valeurs.espace12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ?price,
                      if (!several) PlacesText(ramble: ramble),
                    ],
                  ),
                ],
              );
              // With a large text on a phone, the date goes above the words rather than squeezing them
              final squeezed = room < 260;
              return Padding(
                padding: const EdgeInsets.all(Valeurs.espace16),
                child: squeezed
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (ramble.localDate != null) Text(dayLong(ramble.localDate!), style: text.titleMedium),
                          details,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _RowDate(date: ramble.localDate, width: 72, small: true),
                          const SizedBox(width: Valeurs.espace16),
                          Expanded(child: details),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// « samedi / 16 / janvier », the day in large.
class _RowDate extends StatelessWidget {
  const _RowDate({required this.date, required this.width, this.small = false});

  final DateTime? date;
  final double width;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    final text = Theme.of(context).textTheme;
    final word = text.bodyLarge?.copyWith(fontSize: small ? Valeurs.texte14 : Valeurs.texte16, height: 1.15);
    return SizedBox(
      width: MediaQuery.textScalerOf(context).scale(width),
      child: date == null
          ? null
          : Column(
              children: [
                Text(DateFormat('EEEE', 'fr').format(date), style: word, softWrap: false),
                Text('${date.day}', style: text.displayLarge?.copyWith(fontSize: Valeurs.texte35, height: 1)),
                Text(DateFormat('MMMM', 'fr').format(date), style: word, softWrap: false),
              ],
            ),
    );
  }
}

/// « Aussi samedi 6 février, lundi 8 février et 4 autres dates »: a link for each of the first three of [dates], and how
/// many more. A day held more than once, [ramble] included, comes with its time.
class _OtherDates extends StatelessWidget {
  const _OtherDates({required this.ramble, required this.dates});

  final Ramble ramble;
  final List<Ramble> dates;

  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall;
    final days = [ramble, ...dates].map((date) => date.localDate).nonNulls.map(dayInSentence).toList();
    String label(Ramble date) {
      final day = dayInSentence(date.localDate!);
      final when = days.where((other) => other == day).length > 1 ? '$day à ${date.hourText}' : day;
      return date.isFull ? '$when, complet' : when;
    }

    final more = dates.length - _shown;
    return Wrap(
      spacing: Valeurs.espace12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Aussi', style: muted),
        for (final date in dates.take(_shown)) UnderlinedLink(label: label(date), isDate: true, onTap: () => context.go('/balades/${date.id}')),
        if (more > 0) Text('et ${more == 1 ? 'une autre date' : '$more autres dates'}', style: muted),
      ],
    );
  }
}

/// The session a row of [sessions] opens: the first one with places left, else the first one.
Ramble sessionToOpen(List<Ramble> sessions) => sessions.where((session) => !session.isFull).firstOrNull ?? sessions.first;

/// « 10h, 10 places », « 14h, plus que 2 places », « 14h, complet »: a session and its places left.
String sessionText(Ramble ramble) {
  final places = ramble.placesLeft == null
      ? null
      : ramble.isFull
      ? 'complet'
      : ramble.isFew
      ? ramble.placesText.toLowerCase()
      : '${ramble.placesLeft} places';
  return [ramble.hourText, ?places].where((part) => part.isNotEmpty).join(', ');
}

/// « Forêt domaniale de Rennes, avec Vera Lorenzetti »: the place and the guides.
String placeAndGuides(Ramble ramble) =>
    [?ramble.location?.trim(), if (ramble.guides.isNotEmpty) 'avec ${guideNames(ramble.guides)}'].where((part) => part.isNotEmpty).join(', ');
