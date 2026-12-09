import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// How many days of balades the home page shows.
const _shown = 4;

/// The sessions of one balade held on one day: the same title, place and guides, the same date, soonest first.
typedef RambleDay = List<Ramble>;

/// [rambles] (soonest first) grouped by balade and by day: two sessions of the same balade on the same day make one
/// line, « 10h, 10 places » and « 14h, plus que 2 places ».
List<RambleDay> rambleDays(List<Ramble> rambles) {
  final days = <RambleDay>[];
  for (final ramble in rambles) {
    final date = ramble.localDate;
    final same = days.where((day) {
      final first = day.first;
      return first.title == ramble.title &&
          first.location == ramble.location &&
          _guideIds(first) == _guideIds(ramble) &&
          date != null &&
          first.localDate != null &&
          DateUtils.isSameDay(first.localDate, date);
    }).firstOrNull;
    if (same != null) {
      same.add(ramble);
    } else {
      days.add([ramble]);
    }
  }
  return days;
}

String _guideIds(Ramble ramble) => (ramble.guides.map((guide) => guide.id).toList()..sort()).join(',');

/// The session a line of [sessions] opens: the first one with places left, else the first one.
Ramble sessionToOpen(RambleDay sessions) => sessions.where((session) => !session.isFull).firstOrNull ?? sessions.first;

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

/// « Forêt domaniale de Rennes, avec Vera »: the place and the first names of the guides.
String placeAndGuides(Ramble ramble) {
  final guides = ramble.guides.map((guide) => guide.firstName).join(' et ');
  return [?ramble.location, if (guides.isNotEmpty) 'avec $guides'].where((part) => part.isNotEmpty).join(', ');
}

/// « Les prochaines balades », from the API: one line per day and balade, the date as the headline on the left, then
/// the cover, the title, the place and the guides, the sessions with their places, and the price oval. « Tout le
/// programme » leads to the catalogue.
class NextRambles extends StatelessWidget {
  const NextRambles({super.key, required this.upcoming, required this.onRetry});

  /// The balades to come, soonest first; loading or failed as told.
  final AsyncValue<List<Ramble>> upcoming;

  /// Loads the programme again, after it failed.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final all = UnderlinedLink(label: 'Tout le programme', onTap: () => context.go('/balades'));
    final heading = SectionHeading(title: 'Les prochaines balades', trailing: all);

    final Widget content = upcoming.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Message('Le programme n\'a pas pu être chargé. Vérifiez votre connexion, puis réessayez.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
      data: (rambles) {
        final days = rambleDays(rambles).take(_shown).toList();
        if (days.isEmpty) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_Message('Les prochaines dates arrivent bientôt.'), SizedBox(height: 20), NewsletterSignup()],
          );
        }
        return DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Charte.ink, width: 2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final day in days) _DayRow(sessions: day)],
          ),
        );
      },
    );

    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          SizedBox(height: wide ? 28 : 18),
          content,
          if (!wide) ...[const SizedBox(height: 8), Align(alignment: Alignment.centerLeft, child: all)],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Text(message, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Charte.muted));
}

/// One line of the next balades: the date in large on the left, the cover, the title, the place and the guides, the
/// sessions of the day, the price. On a phone, the cover, the date and the price on a first row, the rest under it.
class _DayRow extends StatelessWidget {
  const _DayRow({required this.sessions});

  final RambleDay sessions;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final ramble = sessions.first;
    final date = ramble.localDate;
    final from = ramble.fromPrice;

    final when = date == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('EEEE', 'fr').format(date), style: text.labelLarge?.copyWith(fontSize: 15, color: Charte.muted)),
              Text(dayShort(date), style: text.headlineLarge?.copyWith(fontSize: wide ? 30 : 24, height: 1.05)),
            ],
          );
    final cover = SizedBox(
      width: wide ? 136 : 96,
      height: wide ? 102 : 80,
      child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(8)),
    );
    final price = from == null ? const SizedBox.shrink() : PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'dès' : null, width: 84);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ramble.title, style: text.titleLarge?.copyWith(fontSize: wide ? 23 : 20)),
        const SizedBox(height: 4),
        Text(placeAndGuides(ramble), style: text.bodyLarge?.copyWith(color: Charte.muted)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final session in sessions)
              Text(
                sessionText(session),
                style: text.labelLarge?.copyWith(
                  fontSize: 15,
                  color: session.isFull
                      ? Charte.darkRed
                      : session.isFew
                      ? Charte.ochreText
                      : Charte.ink,
                ),
              ),
          ],
        ),
      ],
    );

    final label = [
      ramble.title,
      if (date != null) dayLong(date),
      for (final session in sessions) sessionText(session),
      if (from != null) 'dès ${euros(from)}',
    ].join(', ');

    void open() => context.go('/balades/${sessionToOpen(sessions).id}');

    return Semantics(
      button: true,
      label: label,
      onTap: open,
      excludeSemantics: true,
      child: FocusRing(
        child: InkWell(
          onTap: open,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: wide ? 22 : 18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Charte.line)),
            ),
            child: wide
                ? Row(
                    children: [
                      SizedBox(width: 150, child: when),
                      const SizedBox(width: 28),
                      cover,
                      const SizedBox(width: 28),
                      Expanded(child: body),
                      const SizedBox(width: 28),
                      price,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          cover,
                          const SizedBox(width: 14),
                          Expanded(child: when),
                          price,
                        ],
                      ),
                      const SizedBox(height: 12),
                      body,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
