// PROTOTYPE — throwaway (branche proto/catalogue-fiche).
// C · Calendrier : on part de « quand suis-je libre ? ». Un calendrier du mois marque les jours de balade ; toucher
// un jour filtre la liste. Les balades sont des cartes photo larges (photo à gauche).
// Fiche « ticket d'abord » : tout ce qu'il faut pour réserver tient dans un billet en haut de page, visible sans
// défiler ; la barre de réservation n'apparaît en bas qu'une fois le billet sorti de l'écran.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/catalogue/variant_a.dart' show rambleTypeLabel;
import 'package:balade/prototype/catalogue/variant_b.dart' show dateChip;
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

final _month = ValueNotifier<DateTime?>(null);

class CatalogueC extends StatelessWidget {
  const CatalogueC({super.key, required this.all, this.otherDates = false});
  final List<Ramble> all;
  /// D : chaque carte montre aussi les autres dates de la même balade.
  final bool otherDates;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: catalogueFilters,
    builder: (context, f, _) => ValueListenableBuilder(
      valueListenable: _month,
      builder: (context, m, _) {
        final wide = isWide(context);
        final first = all.isEmpty ? DateTime.now() : local(all.first);
        final month = m ?? DateTime(first.year, first.month);
        final noDay = f.copy(clearDay: true);
        final inMonth = all.where(noDay.matches).where((r) => local(r).year == month.year && local(r).month == month.month).toList();
        final shown = f.day != null ? all.where(f.matches).toList() : inMonth;
        final cal = _Calendar(month: month, rambles: all.where(noDay.matches).toList(), selected: f.day);
        final list = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    f.day != null ? cap(DateFormat('EEEE d MMMM', 'fr').format(f.day!)) : 'Tout ${DateFormat('MMMM', 'fr').format(month)}',
                    style: c.titleFont(wide ? 26 : 21),
                  ),
                ),
                if (f.day != null)
                  tappable(
                    Text('Tout le mois', style: c.uiFont(14, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow)),
                    () => catalogueFilters.value = f.copy(clearDay: true),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${shown.length} balade${shown.length > 1 ? 's' : ''}', style: c.uiFont(14, color: muted)),
            const SizedBox(height: 18),
            if (shown.isEmpty) emptyResults(context),
            for (final r in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _WideCard(r, others: otherDates ? all.where((o) => o.title == r.title && o.id != r.id).toList() : null),
              ),
          ],
        );
        return ListView(
          padding: EdgeInsets.only(top: wide ? 56 : 32, bottom: 120),
          children: [
            Grid(child: catalogueIntro(context)),
            SizedBox(height: wide ? 36 : 24),
            if (wide)
              Grid(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 380,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [const SearchBox(), const SizedBox(height: 20), cal, const SizedBox(height: 20), _areaAndGuides(context, f)],
                      ),
                    ),
                    const SizedBox(width: 56),
                    Expanded(child: list),
                  ],
                ),
              )
            else ...[
              Grid(child: cal),
              const SizedBox(height: 14),
              filterRow(context, all, f, months: false),
              const SizedBox(height: 28),
              Grid(child: list),
            ],
            const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
          ],
        );
      },
    ),
  );

  Widget _areaAndGuides(BuildContext context, CatalogueFilters f) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final a in ['Rennes', 'Brocéliande'])
        filterChip(a, f.area == a, () => catalogueFilters.value = f.area == a ? f.copy(clearArea: true) : f.copy(area: a)),
      for (final g in {for (final r in all) ...r.guides.map((g) => g.firstName)})
        filterChip('Avec $g', f.guide == g, () => catalogueFilters.value = f.guide == g ? f.copy(clearGuide: true) : f.copy(guide: g)),
    ],
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.month, required this.rambles, required this.selected});
  final DateTime month;
  final List<Ramble> rambles;
  final DateTime? selected;

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateTime(month.year, month.month).weekday - 1;
    final today = DateUtils.dateOnly(DateTime.now());
    Map<int, List<Ramble>> byDay = {};
    for (final r in rambles) {
      final d = local(r);
      if (d.year == month.year && d.month == month.month) byDay.putIfAbsent(d.day, () => []).add(r);
    }
    Widget nav(IconData icon, int delta) => tappable(
      Padding(padding: const EdgeInsets.all(6), child: Icon(icon, color: Pdf.shadow)),
      () {
        _month.value = DateTime(month.year, month.month + delta);
        catalogueFilters.value = catalogueFilters.value.copy(clearDay: true);
      },
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: lineColor)),
      child: Column(
        children: [
          Row(
            children: [
              nav(Icons.chevron_left, -1),
              Expanded(child: Text(cap(DateFormat('MMMM yyyy', 'fr').format(month)), textAlign: TextAlign.center, style: c.titleFont(18))),
              nav(Icons.chevron_right, 1),
            ],
          ),
          const SizedBox(height: 6),
          Row(children: [for (final l in ['L', 'M', 'M', 'J', 'V', 'S', 'D']) Expanded(child: Text(l, textAlign: TextAlign.center, style: c.uiFont(12, color: muted)))]),
          const SizedBox(height: 4),
          for (var w = 0; w * 7 < offset + days; w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final n = w * 7 + i - offset + 1;
                        if (n < 1 || n > days) return const SizedBox(height: 44);
                        final date = DateTime(month.year, month.month, n);
                        final has = byDay[n] ?? const [];
                        final on = selected != null && DateUtils.isSameDay(selected, date);
                        final past = date.isBefore(today);
                        final cell = Container(
                          height: 44,
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: on ? Pdf.shadow : (has.isNotEmpty ? const Color(0xffe2f5e4) : null),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$n',
                                style: c.uiFont(15, weight: has.isNotEmpty ? FontWeight.w900 : FontWeight.w500, color: on ? Colors.white : (past ? lineColor : (has.isNotEmpty ? Pdf.shadow : muted))),
                              ),
                              if (has.isNotEmpty)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (final r in has.take(3))
                                      Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: on ? Colors.white : (isFull(r) ? const Color(0xffb3000c) : Pdf.darkGreen),
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        );
                        if (has.isEmpty) return cell;
                        return tappable(cell, () {
                          final f = catalogueFilters.value;
                          catalogueFilters.value = on ? f.copy(clearDay: true) : f.copy(day: date);
                        });
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Carte large : photo à gauche, texte à droite, prix et places en bas.
class _WideCard extends StatelessWidget {
  const _WideCard(this.r, {this.others});
  final Ramble r;
  final List<Ramble>? others;

  /// « Aussi le 7 déc., 9 déc. +12 » : les dates suivantes de la même balade, chacune ouvre sa fiche.
  Widget _also(BuildContext context, bool wide) {
    final next = others!.where((o) => o.date!.isAfter(r.date!)).toList();
    final list = next.isNotEmpty ? next : others!;
    final take = wide ? 3 : 2;
    final link = c.uiFont(wide ? 13.5 : 12.5, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow);
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Aussi le', style: c.uiFont(wide ? 13.5 : 12.5, weight: FontWeight.w600, color: muted)),
        for (final o in list.take(take)) tappable(Text('${dayNumber(o)} ${monthAbbr(o)}${isFull(o) ? ' (complet)' : ''}', style: link), () => context.go('/balades/${o.id}')),
        if (list.length > take) Text('+${others!.length - take}', style: c.uiFont(wide ? 13.5 : 12.5, color: muted)),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return tappable(
      Container(
        height: (wide ? 190 : 168) + (others?.isNotEmpty == true && !wide ? 22 : 0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x140b2a10), blurRadius: 16, offset: Offset(0, 5))]),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: wide ? 260 : 118,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  cover(r),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: Text('${cap(weekdayAbbr(r))} ${dayNumber(r)} ${monthAbbr(r)}'.toUpperCase(), style: c.uiFont(11, weight: FontWeight.w900, color: Pdf.shadow, spacing: 0.4)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(wide ? 24 : 14, wide ? 18 : 12, wide ? 20 : 12, wide ? 16 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${hourOf(r)} · ${duration(r)} · ${areaOf(r)}', style: c.uiFont(12.5, color: muted)),
                    const SizedBox(height: 4),
                    Text(r.title, style: c.titleFont(wide ? 21 : 16.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    guidesLine(r, size: wide ? 28 : 22, fontSize: wide ? 14.5 : 13),
                    if (others?.isNotEmpty == true) ...[SizedBox(height: wide ? 8 : 6), _also(context, wide)],
                    const Spacer(),
                    Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [priceFrom(r, size: wide ? 20 : 17), if (isFull(r) || isFew(r) || wide) placesBadge(r)]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      () => context.go('/balades/${r.id}'),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------

class FicheC extends StatefulWidget {
  const FicheC({super.key, required this.r, required this.sessions});
  final Ramble r;
  final List<Ramble> sessions;
  @override
  State<FicheC> createState() => _FicheCState();
}

class _FicheCState extends State<FicheC> {
  final _scroll = ScrollController();
  final _ticketKey = GlobalKey();
  bool _barVisible = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final box = _ticketKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) return;
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      final visible = bottom < 80;
      if (visible != _barVisible) setState(() => _barVisible = visible);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Ramble get r => widget.r;

  /// Le billet : talon photo + date, perforation, puis tout ce qu'il faut pour réserver.
  Widget _ticket(BuildContext context, bool wide) {
    final stub = Stack(
      fit: StackFit.expand,
      children: [
        cover(r),
        Positioned(
          left: 14,
          bottom: 14,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                Text(weekdayAbbr(r).toUpperCase(), style: c.uiFont(12, weight: FontWeight.w800, color: muted, spacing: 1)),
                Text(dayNumber(r), style: c.titleFont(36, weight: FontWeight.w900, color: Pdf.shadow).copyWith(height: 1)),
                Text(monthAbbr(r).toUpperCase(), style: c.uiFont(12, weight: FontWeight.w800, color: muted, spacing: 1)),
              ],
            ),
          ),
        ),
      ],
    );
    final info = Padding(
      padding: EdgeInsets.fromLTRB(wide ? 32 : 20, wide ? 28 : 20, wide ? 32 : 20, wide ? 28 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          overline('${rambleTypeLabel(r)} · ${areaOf(r)}'),
          const SizedBox(height: 8),
          Text(r.title, style: c.titleFont(wide ? 34 : 25, weight: FontWeight.w900)),
          const SizedBox(height: 14),
          metaLine(Icons.event, '${dayLong(r)}, ${hourOf(r)} · ${duration(r)}', size: 15.5),
          metaLine(Icons.place_outlined, r.location ?? '', size: 15.5),
          const SizedBox(height: 6),
          guidesLine(r, size: 32, fullName: true),
          const SizedBox(height: 16),
          const DashedLine(),
          const SizedBox(height: 14),
          pricesList(r, size: 15),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: Align(alignment: Alignment.centerLeft, child: placesBadge(r))),
              Padding(padding: const EdgeInsets.only(right: 4, bottom: 4), child: reserveCta(context, r)),
            ],
          ),
        ],
      ),
    );
    return Container(
      key: _ticketKey,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Pdf.shadow, width: 2),
        boxShadow: const [BoxShadow(color: Pdf.shadow, offset: Offset(5, 5))],
      ),
      clipBehavior: Clip.antiAlias,
      child: wide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 420, child: stub),
                  Container(width: 2, color: Pdf.shadow),
                  Expanded(child: info),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 190, child: stub),
                Container(height: 2, color: Pdf.shadow),
                info,
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final others = widget.sessions.where((s) => s.id != r.id).toList();
    final content = ListView(
      controller: _scroll,
      padding: EdgeInsets.only(top: wide ? 32 : 16),
      children: [
        Grid(child: backLink(context)),
        SizedBox(height: wide ? 24 : 14),
        Grid(child: _ticket(context, wide)),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 22),
          Grid(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Autres dates :', style: c.uiFont(14, color: muted)),
                for (final s in others.take(wide ? 8 : 4)) dateChip(context, s),
              ],
            ),
          ),
        ],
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
                        children: [
                          subHeading('La balade', 'Ce que vous allez découvrir'),
                          const SizedBox(height: 14),
                          Text(r.description ?? '', style: c.bodyFont(17).copyWith(height: 1.7)),
                          const SizedBox(height: 48),
                          for (final g in r.guides) Padding(padding: const EdgeInsets.only(bottom: 32), child: guideBlock(context, g, wide: true)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 64),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [subHeading('Infos pratiques', 'Avant de partir'), practicalInfo(r), const SizedBox(height: 24), giftNudge(context)],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    subHeading('La balade', 'Ce que vous allez découvrir'),
                    const SizedBox(height: 12),
                    Text(r.description ?? '', style: c.bodyFont(16).copyWith(height: 1.65)),
                    const SizedBox(height: 36),
                    subHeading('Infos pratiques', 'Avant de partir'),
                    practicalInfo(r),
                    const SizedBox(height: 36),
                    for (final g in r.guides) Padding(padding: const EdgeInsets.only(bottom: 28), child: guideBlock(context, g)),
                    giftNudge(context),
                  ],
                ),
        ),
        const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
      ],
    );
    return Column(
      children: [
        Expanded(child: content),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _barVisible ? stickyReserveBar(context, r, caption: '${dayShort(r)}, ${hourOf(r)} · ${placesText(r).toLowerCase()}') : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
