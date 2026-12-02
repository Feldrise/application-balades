// PROTOTYPE — throwaway (branche proto/catalogue-fiche).
// B · Par balade : on vend une expérience, pas une date. Les balades de même titre sont regroupées en une carte,
// avec leurs prochaines dates en pastilles. La fiche est éditoriale (bandeau de l'accueil) et propose de changer
// de date sans revenir au catalogue.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/catalogue/variant_a.dart' show rambleTypeLabel;
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Regroupe les dates par titre, dans l'ordre de la prochaine date.
List<List<Ramble>> groupByTitle(List<Ramble> list) {
  final groups = <String, List<Ramble>>{};
  for (final r in list) {
    groups.putIfAbsent(r.title, () => []).add(r);
  }
  return groups.values.toList();
}

/// Pastille d'une date : jour, heure, et l'état des places.
Widget dateChip(BuildContext context, Ramble r, {bool selected = false, bool showMonth = true}) {
  final full = isFull(r), few = isFew(r);
  return tappable(
    Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: selected ? Pdf.shadow : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selected ? Pdf.shadow : lineColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            showMonth ? dayShort(r) : '${cap(weekdayAbbr(r))} ${dayNumber(r)}',
            style: c.uiFont(14, weight: FontWeight.w800, color: selected ? Colors.white : ink).copyWith(decoration: full && !selected ? TextDecoration.lineThrough : null),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(hourOf(r), style: c.uiFont(12.5, weight: FontWeight.w600, color: selected ? Colors.white70 : muted)),
              if (full || few) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: full ? const Color(0xffffe4e2) : Pdf.yellow, borderRadius: BorderRadius.circular(4)),
                  child: Text(full ? 'complet' : '${r.placesLeft} pl.', style: c.uiFont(11, weight: FontWeight.w800, color: full ? const Color(0xffb3000c) : Pdf.ink)),
                ),
              ],
            ],
          ),
        ],
      ),
    ),
    () => context.go('/balades/${r.id}'),
  );
}

class CatalogueB extends StatelessWidget {
  const CatalogueB({super.key, required this.all});
  final List<Ramble> all;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: catalogueFilters,
    builder: (context, f, _) {
      final wide = isWide(context);
      final shown = all.where(f.matches).toList();
      final groups = groupByTitle(shown);
      return ListView(
        padding: EdgeInsets.only(top: wide ? 56 : 32, bottom: 120),
        children: [
          Grid(child: catalogueIntro(context)),
          SizedBox(height: wide ? 36 : 24),
          Grid(child: wide ? Row(children: [const SizedBox(width: 380, child: SearchBox()), const SizedBox(width: 16), Expanded(child: filterRow(context, all, f))]) : const SearchBox()),
          if (!wide) ...[const SizedBox(height: 12), filterRow(context, all, f)],
          const SizedBox(height: 18),
          Grid(
            child: Text(
              '${groups.length} balade${groups.length > 1 ? 's' : ''}, ${shown.length} date${shown.length > 1 ? 's' : ''}',
              style: c.uiFont(14, color: muted),
            ),
          ),
          SizedBox(height: wide ? 32 : 20),
          if (groups.isEmpty) Grid(child: emptyResults(context)),
          Grid(
            child: wide
                ? Wrap(
                    spacing: 40,
                    runSpacing: 64,
                    children: [
                      for (final g in groups) SizedBox(width: (MediaQuery.sizeOf(context).width.clamp(0, 1240) - 80 - 40) / 2, child: _GroupCard(g)),
                    ],
                  )
                : Column(children: [for (final g in groups) Padding(padding: const EdgeInsets.only(bottom: 44), child: _GroupCard(g))]),
          ),
          const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
        ],
      );
    },
  );
}

class _GroupCard extends StatelessWidget {
  const _GroupCard(this.dates);
  final List<Ramble> dates;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final first = dates.firstWhere((r) => !isFull(r), orElse: () => dates.first);
    final more = dates.length - 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tappable(
          Stack(
            clipBehavior: Clip.none,
            children: [
              AspectRatio(aspectRatio: 16 / 10, child: cover(first, radius: BorderRadius.circular(20))),
              Positioned(right: 16, bottom: -30, child: ovalFrom(first, width: wide ? 108 : 96)),
            ],
          ),
          () => context.go('/balades/${first.id}'),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.only(right: 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              overline('${areaOf(first)} · ${duration(first)}'),
              const SizedBox(height: 6),
              tappable(Text(first.title, style: c.titleFont(wide ? 26 : 22)), () => context.go('/balades/${first.id}')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          (first.description ?? '').split(RegExp(r'(?<=[.!?])\s')).first,
          style: c.bodyFont(wide ? 15.5 : 14.5, color: muted),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        guidesLine(first),
        const SizedBox(height: 16),
        Text(dates.length == 1 ? 'Une seule date' : '${dates.length} dates', style: c.uiFont(13, weight: FontWeight.w800, color: muted, spacing: 0.4)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in dates.take(4)) dateChip(context, r),
            if (more > 0)
              tappable(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Text('+ $more autre${more > 1 ? 's' : ''}', style: c.uiFont(14, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow)),
                ),
                () => context.go('/balades/${first.id}'),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------

class FicheB extends StatelessWidget {
  const FicheB({super.key, required this.r, required this.sessions});
  final Ramble r;
  final List<Ramble> sessions;

  Widget _title(double size) => Text(r.title, style: c.titleFont(size, weight: FontWeight.w900));

  Widget _dates(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      subHeading('Les dates', sessions.length > 1 ? 'Choisissez votre date' : 'Une seule date'),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final s in sessions) dateChip(context, s, selected: s.id == r.id)]),
    ],
  );

  /// Bandeau tarifs façon ticket : crème, pointillés, ovale et bouton d'appel.
  Widget _ticket(BuildContext context, bool wide) => Container(
    color: cream,
    child: Column(
      children: [
        const DashedLine(),
        Padding(
          padding: EdgeInsets.symmetric(vertical: wide ? 40 : 28),
          child: Grid(
            child: Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: wide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    overline('Votre date'),
                    const SizedBox(height: 6),
                    Text('${dayLong(r)}, ${hourOf(r)}', style: c.titleFont(wide ? 26 : 21)),
                    const SizedBox(height: 8),
                    placesBadge(r),
                  ],
                ),
                SizedBox(width: wide ? 56 : 0, height: wide ? 0 : 20),
                if (wide)
                  Expanded(child: _priceRow())
                else
                  _priceRow(),
                SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 22),
                Padding(padding: const EdgeInsets.only(bottom: 4, right: 4), child: reserveCta(context, r)),
              ],
            ),
          ),
        ),
        const DashedLine(),
      ],
    ),
  );

  Widget _priceRow() => Wrap(
    spacing: 22,
    runSpacing: 14,
    children: [
      for (final p in r.prices)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            oval(euros(p.amount), width: 84),
            const SizedBox(height: 6),
            SizedBox(width: 130, child: Text(p.label, style: c.bodyFont(13.5, color: muted))),
          ],
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final width = MediaQuery.sizeOf(context).width;
    final lead = (r.description ?? '').split(RegExp(r'(?<=[.!?])\s')).first;
    final rest = (r.description ?? '').substring(lead.length).trim();

    final hero = wide
        ? SizedBox(
            height: 520,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: width * 0.5,
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: ClipRRect(borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40)), child: cover(r)),
                ),
                Grid(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: width * 0.5 - ((width > 1240 ? (width - 1240) / 2 : 0) + 40) - 48,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          backLink(context),
                          const SizedBox(height: 28),
                          overline('${rambleTypeLabel(r)} · ${areaOf(r)} · ${duration(r)}'),
                          const SizedBox(height: 14),
                          _title(48),
                          const SizedBox(height: 16),
                          Text(lead, style: c.bodyFont(18, color: muted)),
                          const SizedBox(height: 22),
                          guidesLine(r, size: 40, fontSize: 16, fullName: true),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(height: 280, width: double.infinity, child: cover(r)),
              Container(
                margin: const EdgeInsets.only(top: 230, right: 28),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topRight: Radius.circular(28), bottomRight: Radius.circular(28)),
                  boxShadow: [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 8))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    overline('${rambleTypeLabel(r)} · ${areaOf(r)} · ${duration(r)}'),
                    const SizedBox(height: 10),
                    _title(28),
                    const SizedBox(height: 10),
                    Text(lead, style: c.bodyFont(15, color: muted)),
                    const SizedBox(height: 14),
                    guidesLine(r, size: 32, fontSize: 14.5, fullName: true),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: tappable(
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back, color: Pdf.shadow, size: 22),
                  ),
                  () => context.go('/balades'),
                ),
              ),
            ],
          );

    final content = <Widget>[
      hero,
      SizedBox(height: wide ? 64 : 36),
      Grid(child: _dates(context)),
      SizedBox(height: wide ? 56 : 36),
      _ticket(context, wide),
      SizedBox(height: wide ? 72 : 44),
      Grid(
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [subHeading('La balade', 'Ce que vous allez vivre'), const SizedBox(height: 14), Text(rest, style: c.bodyFont(17).copyWith(height: 1.7))],
                    ),
                  ),
                  const SizedBox(width: 64),
                  Expanded(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [subHeading('Infos pratiques', 'Avant de partir'), practicalInfo(r)])),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rest.isNotEmpty) ...[subHeading('La balade', 'Ce que vous allez vivre'), const SizedBox(height: 12), Text(rest, style: c.bodyFont(16).copyWith(height: 1.65)), const SizedBox(height: 36)],
                  subHeading('Infos pratiques', 'Avant de partir'),
                  practicalInfo(r),
                ],
              ),
      ),
      SizedBox(height: wide ? 80 : 44),
      for (final g in r.guides) Padding(padding: const EdgeInsets.only(bottom: 40), child: Grid(child: guideBlock(context, g, wide: wide))),
      Grid(child: giftNudge(context)),
      const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
    ];

    return Column(
      children: [
        Expanded(child: ListView(children: content)),
        stickyReserveBar(context, r, caption: '${dayShort(r)}, ${hourOf(r)} · ${placesText(r).toLowerCase()}'),
      ],
    );
  }
}
