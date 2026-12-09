import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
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

  /// On a phone, the calendar folds behind a line so that the balades come first.
  bool _calendarOpen = false;

  /// The heading of the list, brought into view when the link under the list goes to the next month.
  final _listTop = GlobalKey();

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

  void _changeMonth(DateTime month) => setState(() {
    _month = month;
    _day = null;
  });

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
      onMonthChanged: _changeMonth,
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
    final next = DateTime(month.year, month.month + 1);
    final nextCount = _cardCount([
      for (final ramble in inScope)
        if (ramble.localDate!.year == next.year && ramble.localDate!.month == next.month) ramble,
    ]);
    final list = _RamblesList(
      headingKey: _listTop,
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
      nextMonth: nextCount == 0 ? null : (month: next, count: nextCount),
      onNextMonth: () {
        _changeMonth(next);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final top = _listTop.currentContext;
          if (top != null && top.mounted) Scrollable.ensureVisible(top, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
        });
      },
    );

    return PublicPage(
      title: 'Le programme des balades',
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
          const SizedBox(height: 12),
          PublicGrid(
            child: _FoldedCalendar(
              label: 'Choisir une date, ${DateFormat('MMMM yyyy', 'fr').format(month)}',
              open: _calendarOpen,
              onToggle: () => setState(() => _calendarOpen = !_calendarOpen),
              calendar: calendar,
            ),
          ),
          const SizedBox(height: 14),
          chips(scrolls: true, padding: EdgeInsets.symmetric(horizontal: PublicLayout.margin(context))),
          const SizedBox(height: 28),
          PublicGrid(child: list),
        ],
      ],
    );
  }
}

/// The number of cards [rambles] make: one per title.
int _cardCount(Iterable<Ramble> rambles) => rambles.map((ramble) => ramble.title).toSet().length;

/// On a phone, the calendar folded behind one line, « Choisir une date, décembre 2026 », that opens it.
class _FoldedCalendar extends StatelessWidget {
  const _FoldedCalendar({required this.label, required this.open, required this.onToggle, required this.calendar});

  final String label;
  final bool open;
  final VoidCallback onToggle;
  final Widget calendar;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: FocusRing(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: Charte.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Charte.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 20, color: Charte.shadowGreen),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(label, style: text.labelLarge?.copyWith(color: Charte.ink)),
                        ),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(Icons.expand_more, color: Charte.shadowGreen),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open ? Padding(padding: const EdgeInsets.only(top: 10), child: calendar) : const SizedBox(width: double.infinity),
        ),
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

/// The editorial head of the catalogue: the title and a sentence.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    required this.headingKey,
    required this.upcoming,
    required this.rambles,
    required this.shown,
    required this.heading,
    required this.onWholeMonth,
    required this.onRetry,
    required this.nextMonth,
    required this.onNextMonth,
  });

  final Key headingKey;
  final AsyncValue<List<Ramble>> upcoming;

  /// Every balade to come in the zone, where the other dates of a card are found.
  final List<Ramble> rambles;
  final List<Ramble> shown;
  final String heading;

  /// Goes back to the whole month; null when the whole month is shown.
  final VoidCallback? onWholeMonth;
  final VoidCallback onRetry;

  /// The month after the one shown and its number of balades; null when it has none.
  final ({DateTime month, int count})? nextMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final cards = <Ramble>[];
    for (final ramble in shown) {
      if (!cards.any((card) => card.title == ramble.title)) cards.add(ramble);
    }

    final next = nextMonth;
    final nextLink = next == null || upcoming.isLoading
        ? null
        : UnderlinedLink(
            label: 'Voir ${DateFormat('MMMM', 'fr').format(next.month)}, ${next.count == 1 ? '1 balade' : '${next.count} balades'}',
            onTap: onNextMonth,
          );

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
      body = _NothingFound(nextMonthLink: nextLink);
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
          if (nextLink != null) Align(alignment: Alignment.centerLeft, child: nextLink) else const _ListEnd(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          key: headingKey,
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

/// Nothing to show: a message, the gift voucher (« ils choisiront la date ») and the man with binoculars, then the
/// newsletter that announces the balades.
class _NothingFound extends StatelessWidget {
  const _NothingFound({required this.nextMonthLink});

  /// The link to the next month, when it has balades.
  final Widget? nextMonthLink;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                    ?nextMonthLink,
                    UnderlinedLink(label: 'Offrir une balade en bon cadeau', onTap: () => context.go('/bon-cadeau')),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Image.asset('assets/illustrations/homme-jumelles.webp', height: 120, semanticLabel: 'Un homme aux jumelles'),
            ],
          ),
          const SizedBox(height: 24),
          const NewsletterSignup(),
        ],
      ),
    );
  }
}

/// The honest end of the list when no later month has balades yet: the man with binoculars, what to do meanwhile, and
/// the newsletter that announces the balades.
class _ListEnd extends StatelessWidget {
  const _ListEnd();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Charte.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const ExcludeSemantics(child: Image(image: AssetImage('assets/illustrations/homme-jumelles.webp'), height: 104)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'C\'est tout pour l\'instant. Les dates suivantes arrivent bientôt : revenez, ou offrez une balade, ils choisiront la date.',
                      style: text.bodyLarge?.copyWith(color: Charte.muted),
                    ),
                    UnderlinedLink(label: 'Offrir une balade en bon cadeau', onTap: () => context.go('/bon-cadeau')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const NewsletterSignup(),
        ],
      ),
    );
  }
}
