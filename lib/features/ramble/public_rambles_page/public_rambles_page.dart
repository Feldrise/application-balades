import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/catalogue_filters.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/month_calendar.dart';
import 'package:balade/themes/charte.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The catalogue `/balades`: the programme of the month in a calendar, filtered by zone (by the API), guide and
/// words, then a wide card per balade, the dates of one title grouped on its card.
class PublicRamblesPage extends ConsumerStatefulWidget {
  const PublicRamblesPage({super.key});

  @override
  ConsumerState<PublicRamblesPage> createState() => _PublicRamblesPageState();
}

class _PublicRamblesPageState extends ConsumerState<PublicRamblesPage> {
  final _search = TextEditingController();
  String? _zone;
  Guide? _guide;

  /// The month chosen with the arrows; until then, the month of the next balade.
  DateTime? _month;
  DateTime? _day;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Whether [ramble] matches the words searched and the guide chosen.
  bool _matches(Ramble ramble) {
    if (_guide != null && !ramble.guides.any((guide) => guide.id == _guide!.id)) return false;
    final words = _folded(_search.text).split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    if (words.isEmpty) return true;
    final haystack = _folded(
      [
        ramble.title,
        ramble.description,
        ramble.location,
        ramble.zoneLabel,
        rambleTypeLabels[ramble.type],
        for (final guide in ramble.guides) guide.fullName,
      ].join(' '),
    );
    return words.every(haystack.contains);
  }

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final upcoming = ref.watch(upcomingRamblesProvider(_zone));
    final rambles = upcoming.valueOrNull ?? const <Ramble>[];
    final inScope = rambles.where(_matches).toList();
    final now = clock.now();
    final first = rambles.firstOrNull?.localDate ?? now;
    final month = _month ?? DateTime(first.year, first.month);

    final guides = <Guide>[for (final ramble in rambles) ...ramble.guides, ?_guide];
    final distinctGuides = {for (final guide in guides) guide.id: guide}.values.toList();

    final search = CatalogueSearchField(controller: _search);
    final calendar = MonthCalendar(
      month: month,
      rambles: inScope,
      selectedDay: _day,
      onDaySelected: (day) => setState(() => _day = day),
      onMonthChanged: (month) => setState(() {
        _month = month;
        _day = null;
      }),
    );
    CatalogueFilterChips chips({bool scrolls = false, EdgeInsets padding = EdgeInsets.zero}) => CatalogueFilterChips(
      zone: _zone,
      onZone: (zone) => setState(() => _zone = zone),
      guides: distinctGuides,
      guide: _guide,
      onGuide: (guide) => setState(() => _guide = guide),
      scrolls: scrolls,
      padding: padding,
    );
    final list = _RamblesList(
      upcoming: upcoming,
      rambles: rambles,
      shown: [
        for (final ramble in inScope)
          if (_day != null ? DateUtils.isSameDay(ramble.localDate, _day) : ramble.localDate!.year == month.year && ramble.localDate!.month == month.month)
            ramble,
      ],
      heading: _day != null ? dayLong(_day!) : 'Tout ${DateFormat('MMMM', 'fr').format(month)}',
      onWholeMonth: _day == null ? null : () => setState(() => _day = null),
      onRetry: () => ref.invalidate(upcomingRamblesProvider(_zone)),
    );

    return PublicPage(
      children: [
        SizedBox(height: wide ? 56 : 32),
        const PublicGrid(child: _Intro()),
        SizedBox(height: wide ? 40 : 24),
        if (wide)
          PublicGrid(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 380,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [search, const SizedBox(height: 20), calendar, const SizedBox(height: 20), chips()],
                  ),
                ),
                const SizedBox(width: 56),
                Expanded(child: list),
              ],
            ),
          )
        else ...[
          PublicGrid(child: search),
          const SizedBox(height: 16),
          PublicGrid(child: calendar),
          const SizedBox(height: 14),
          chips(scrolls: true, padding: EdgeInsets.symmetric(horizontal: PublicLayout.margin(context))),
          const SizedBox(height: 28),
          PublicGrid(child: list),
        ],
      ],
    );
  }
}

/// Lower case, without accents, for the search.
String _folded(String text) {
  const accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'œ': 'oe',
  };
  return text.toLowerCase().split('').map((char) => accents[char] ?? char).join();
}

/// The editorial head of the catalogue: overline, title and a sentence.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Rennes et Brocéliande · toute l\'année'),
        const SizedBox(height: 10),
        Text('Le programme des balades', style: (wide ? text.displayLarge : text.displaySmall)?.copyWith(fontSize: wide ? 44 : 30)),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            'Petits groupes de 8 à 10 personnes, dès 6 ans, avec un guide naturaliste. Choisissez une date, on s\'occupe du reste.',
            style: text.bodyLarge?.copyWith(color: Charte.muted, fontSize: wide ? 17 : 15.5),
          ),
        ),
      ],
    );
  }
}

/// The balades of the month or of the day chosen: a card per title, its other dates in « Aussi le ».
class _RamblesList extends StatelessWidget {
  const _RamblesList({
    required this.upcoming,
    required this.rambles,
    required this.shown,
    required this.heading,
    required this.onWholeMonth,
    required this.onRetry,
  });

  final AsyncValue<List<Ramble>> upcoming;

  /// Every balade to come in the zone, where the other dates of a card are found.
  final List<Ramble> rambles;
  final List<Ramble> shown;
  final String heading;

  /// Goes back to the whole month; null when the whole month is shown.
  final VoidCallback? onWholeMonth;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final cards = <Ramble>[];
    for (final ramble in shown) {
      if (!cards.any((card) => card.title == ramble.title)) cards.add(ramble);
    }

    final Widget body;
    if (upcoming.hasError && !upcoming.hasValue) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Le programme n\'a pas pu être chargé.', style: text.bodyLarge),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      );
    } else if (upcoming.isLoading) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (cards.isEmpty) {
      body = const _NothingFound();
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final card in cards)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: RambleWideCard(
                ramble: card,
                otherDates: [
                  for (final date in datesOf(card, rambles))
                    if (date.id != card.id) date,
                ],
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(heading, style: text.headlineSmall?.copyWith(fontSize: wide ? 26 : 21)),
            ),
            if (onWholeMonth != null) TextButton(onPressed: onWholeMonth, child: const Text('Tout le mois')),
          ],
        ),
        if (!upcoming.isLoading) Text(cards.length == 1 ? '1 balade' : '${cards.length} balades', style: text.labelMedium?.copyWith(color: Charte.muted)),
        const SizedBox(height: 18),
        body,
      ],
    );
  }
}

/// Nothing to show: a message, the gift voucher (« ils choisiront la date ») and the man with binoculars.
class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aucune balade ne correspond', style: text.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Essayez un autre mois, une autre zone ou un autre guide, ou offrez une balade : ils choisiront la date.',
                  style: text.bodyMedium?.copyWith(color: Charte.muted),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => context.go('/bon-cadeau'),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Offrir une balade en bon cadeau'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Image.asset('assets/illustrations/homme-jumelles.webp', height: 120, semanticLabel: 'Un homme aux jumelles'),
        ],
      ),
    );
  }
}
