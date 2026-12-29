import 'package:balade/core/motion.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/catalogue_filters.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/month_calendar.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The catalogue `/balades`: the programme of the month in a calendar, filtered by zone (by the API), guide and
/// words, then a row per balade, the dates of one title grouped on its row.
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

  bool get _filtered => _zone != null || _guide != null || _day != null || _search.text.trim().isNotEmpty;

  void _clearFilters() => setState(() {
    _zone = null;
    _guide = null;
    _day = null;
    _search.clear();
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = ref.watch(upcomingRamblesProvider(_zone));
    final rambles = upcoming.valueOrNull ?? const <Ramble>[];
    final inScope = rambles.where(_matches).toList();
    final now = clock.now();
    final first = rambles.firstOrNull?.localDate ?? now;
    final month = _month ?? DateTime(first.year, first.month);

    final guides = <Guide>[for (final ramble in rambles) ...ramble.guides, ?_guide];
    final distinctGuides = {for (final guide in guides) guide.id: guide}.values.toList();

    final next = DateTime(month.year, month.month + 1);
    final nextCount = _rowCount([
      for (final ramble in inScope)
        if (ramble.localDate!.year == next.year && ramble.localDate!.month == next.month) ramble,
    ]);
    final shown = [
      for (final ramble in inScope)
        if (_day != null ? DateUtils.isSameDay(ramble.localDate, _day) : ramble.localDate!.year == month.year && ramble.localDate!.month == month.month) ramble,
    ];
    final nothing = upcoming.hasValue && !upcoming.isLoading && shown.isEmpty;

    return PublicPage(
      title: 'Le programme des balades',
      children: [
        PublicGrid(
          child: PublicOpening(
            words: const PageHeading(
              title: 'Le programme des balades',
              lead: 'Petits groupes de 8 à 10 personnes, dès 6 ans, avec un guide naturaliste. Choisissez une date, on s\'occupe du reste.',
            ),
            // One scene per page: with nothing to show, it goes with the way out
            // Small on a phone, for the list to come first
            scene: nothing ? null : Scene(living: Living.wagtail, pose: Pose.couche, height: PublicLayout.isWide(context) ? 190 : 96),
          ),
        ),
        PublicGrid(
          child: PublicColumns(
            leading: true,
            asideFirst: true,
            aside: CatalogueFilters(
              search: _search,
              zone: _zone,
              onZone: (zone) => setState(() => _zone = zone),
              calendar: MonthCalendar(
                month: month,
                rambles: inScope,
                selectedDay: _day,
                onDaySelected: (day) => setState(() => _day = day),
                onMonthChanged: _changeMonth,
              ),
              guides: distinctGuides,
              guide: _guide,
              onGuide: (guide) => setState(() => _guide = guide),
            ),
            content: _RamblesList(
              headingKey: _listTop,
              upcoming: upcoming,
              rambles: rambles,
              shown: shown,
              heading: _day != null ? dayLong(_day!) : 'Tout ${DateFormat('MMMM', 'fr').format(month)}',
              onWholeMonth: _day == null ? null : () => setState(() => _day = null),
              onRetry: () => ref.invalidate(upcomingRamblesProvider(_zone)),
              onClearFilters: _filtered ? _clearFilters : null,
              nextMonth: nextCount == 0 ? null : (month: next, count: nextCount),
              onNextMonth: () {
                _changeMonth(next);
                bringIntoView(_listTop);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// The number of rows [rambles] make: one per title.
int _rowCount(Iterable<Ramble> rambles) => rambles.map((ramble) => ramble.title).toSet().length;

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

/// The balades of the month or of the day chosen: a row per title, its other dates in « Aussi ».
class _RamblesList extends StatelessWidget {
  const _RamblesList({
    required this.headingKey,
    required this.upcoming,
    required this.rambles,
    required this.shown,
    required this.heading,
    required this.onWholeMonth,
    required this.onRetry,
    required this.onClearFilters,
    required this.nextMonth,
    required this.onNextMonth,
  });

  final Key headingKey;
  final AsyncValue<List<Ramble>> upcoming;

  /// Every balade to come in the zone, where the other dates of a row are found.
  final List<Ramble> rambles;
  final List<Ramble> shown;
  final String heading;

  /// Goes back to the whole month; null when the whole month is shown.
  final VoidCallback? onWholeMonth;
  final VoidCallback onRetry;

  /// Takes every filter back; null without any.
  final VoidCallback? onClearFilters;

  /// The month after the one shown and its number of balades; null when it has none.
  final ({DateTime month, int count})? nextMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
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
            acts: true,
          );
    if (upcoming.hasError && !upcoming.hasValue) return ProgrammeFailed(onRetry: onRetry);

    final nothing = !upcoming.isLoading && cards.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          key: headingKey,
          title: nothing ? 'Aucune balade ne correspond' : heading,
          trailing: Wrap(
            spacing: Valeurs.espace16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (onWholeMonth != null) UnderlinedLink(label: 'Tout le mois', onTap: onWholeMonth, acts: true),
              if (!upcoming.isLoading)
                Semantics(liveRegion: true, child: Text(cards.length < 2 ? '${cards.length} balade' : '${cards.length} balades', style: text.titleMedium)),
            ],
          ),
        ),
        const SizedBox(height: Valeurs.espace12),
        if (upcoming.isLoading)
          // The room of four rows
          const PublicLoading(height: 4 * 128)
        else if (nothing)
          _NothingFound(onClearFilters: onClearFilters, nextMonthLink: nextLink)
        else ...[
          ProgrammeList(
            rows: [
              for (final card in cards)
                ProgrammeRow(
                  sessions: [card],
                  otherDates: [
                    for (final date in datesOf(card, rambles))
                      if (date.id != card.id) date,
                  ],
                ),
            ],
          ),
          const SizedBox(height: Valeurs.espace16),
          nextLink == null ? const _ListEnd() : Align(alignment: Alignment.centerLeft, child: nextLink),
        ],
      ],
    );
  }
}

/// Nothing to show, but something to do: a small scene, a sentence, the filters to take back or the gift voucher, then
/// the newsletter that announces the balades.
class _NothingFound extends StatelessWidget {
  const _NothingFound({required this.onClearFilters, required this.nextMonthLink});

  final VoidCallback? onClearFilters;

  /// The link to the next month, when it has balades.
  final Widget? nextMonthLink;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Scene(living: Living.wagtail, pose: Pose.loupe, height: 176, alignment: MainAxisAlignment.start),
      const SizedBox(height: Valeurs.espace16),
      Text('Essayez un autre mois, une autre zone ou un autre guide.', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: Valeurs.espace16),
      Wrap(
        spacing: Valeurs.espace24,
        runSpacing: Valeurs.espace12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (onClearFilters != null) OutlinedButton(onPressed: onClearFilters, child: const Text('Effacer les filtres')),
          ?nextMonthLink,
          UnderlinedLink(label: 'Offrir une balade en bon cadeau', onTap: () => context.go('/bon-cadeau')),
        ],
      ),
      const SizedBox(height: Valeurs.espace24),
      const NewsletterSignup(),
    ],
  );
}

/// The honest end of the list when no later month has balades yet: what to do meanwhile, and the newsletter that
/// announces the balades.
class _ListEnd extends StatelessWidget {
  const _ListEnd();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('C\'est tout pour l\'instant. Les dates suivantes arrivent bientôt.', style: Theme.of(context).textTheme.bodyLarge),
      Align(
        alignment: Alignment.centerLeft,
        child: UnderlinedLink(label: 'Offrir une balade en bon cadeau', onTap: () => context.go('/bon-cadeau')),
      ),
      const SizedBox(height: Valeurs.espace16),
      const NewsletterSignup(),
    ],
  );
}
