// PROTOTYPE — throwaway (branche proto/catalogue-fiche).
// D · Le meilleur des trois : le catalogue calendrier de C, et une fiche qui garde l'idée de C (tout pour réserver
// sans défiler) dans le style sobre de la charte, sans billet : un encart de réservation blanc où l'on choisit la date
// parmi toutes les dates de la balade (la date affichée reste sélectionnée), puis horaire, places, tarifs et bouton
// d'appel. Mobile : l'encart suit le titre, la barre fixe apparaît quand il sort de l'écran. Desktop : l'encart
// reste collé à droite.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/catalogue/variant_a.dart' show rambleTypeLabel;
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Pastille de date de l'encart : jour sur deux lignes, l'heure, et l'état des places.
Widget _dateTile(BuildContext context, Ramble s, {required bool selected}) {
  final full = isFull(s), few = isFew(s);
  final fg = selected ? Colors.white : ink;
  return tappable(
    Container(
      width: 104,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
      decoration: BoxDecoration(
        color: selected ? Pdf.shadow : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selected ? Pdf.shadow : lineColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${cap(weekdayAbbr(s))} ${dayNumber(s)} ${monthAbbr(s)}', style: c.uiFont(13.5, weight: FontWeight.w800, color: fg), maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(hourOf(s), style: c.uiFont(12.5, weight: FontWeight.w600, color: selected ? Colors.white70 : muted)),
              const Spacer(),
              if (full || few)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: full ? const Color(0xffd92d20) : Pdf.yellow, border: Border.all(color: selected ? Colors.white : Colors.transparent)),
                ),
            ],
          ),
        ],
      ),
    ),
    () {
      if (!selected) context.go('/balades/${s.id}');
    },
  );
}

/// Le choix de la date : toutes les dates de la balade, celle de la page sélectionnée.
class _DatePicker extends StatefulWidget {
  const _DatePicker({required this.r, required this.sessions, required this.scroll});
  final Ramble r;
  final List<Ramble> sessions;
  final bool scroll;
  @override
  State<_DatePicker> createState() => _DatePickerState();
}

class _DatePickerState extends State<_DatePicker> {
  bool _all = false;
  late final ScrollController _strip;

  @override
  void initState() {
    super.initState();
    // Sur mobile, la bande de dates s'ouvre sur la date de la page (sans faire défiler la page elle-même).
    final i = widget.sessions.indexWhere((s) => s.id == widget.r.id);
    _strip = ScrollController(initialScrollOffset: i <= 0 ? 0 : i * 112.0 - 40);
  }

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = widget.sessions.isEmpty ? [widget.r] : widget.sessions;
    Widget tile(Ramble s) => _dateTile(context, s, selected: s.id == widget.r.id);
    if (widget.scroll) {
      return SingleChildScrollView(
        controller: _strip,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(children: [for (final (i, s) in sessions.indexed) ...[if (i > 0) const SizedBox(width: 8), tile(s)]]),
      );
    }
    // Desktop : 6 dates, la date de la page toujours dedans, puis « voir les autres ».
    const limit = 6;
    var shown = sessions;
    if (!_all && sessions.length > limit) {
      final i = sessions.indexWhere((s) => s.id == widget.r.id);
      final start = (i - 1).clamp(0, sessions.length - limit);
      shown = sessions.sublist(start, start + limit);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final s in shown) tile(s)]),
        if (sessions.length > limit) ...[
          const SizedBox(height: 10),
          tappable(
            Text(
              _all ? 'Moins de dates' : 'Voir les ${sessions.length} dates',
              style: c.uiFont(14, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow),
            ),
            () => setState(() => _all = !_all),
          ),
        ],
      ],
    );
  }
}

/// L'encart de réservation : date, horaire et lieu, places, tarifs, bouton d'appel.
Widget _bookingPanel(BuildContext context, Ramble r, List<Ramble> sessions, {required bool wide}) {
  final count = sessions.length;
  return Container(
    padding: EdgeInsets.fromLTRB(wide ? 24 : 18, 20, wide ? 24 : 18, 22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 8))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: overline(count > 1 ? 'Choisissez une date · $count dates' : 'Une seule date')),
          ],
        ),
        const SizedBox(height: 12),
        _DatePicker(r: r, sessions: sessions, scroll: !wide),
        const SizedBox(height: 18),
        const Divider(color: lineColor, height: 1),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dayLong(r), style: c.titleFont(wide ? 21 : 19)),
                  const SizedBox(height: 4),
                  Text('${hourOf(r)} · ${duration(r)}', style: c.bodyFont(15, color: muted)),
                  Text(r.location ?? '', style: c.bodyFont(15, color: muted)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ovalFrom(r, width: wide ? 92 : 84),
          ],
        ),
        const SizedBox(height: 12),
        placesBadge(r),
        const SizedBox(height: 8),
        pricesList(r, size: 15),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Text('Vous confirmez 3 jours avant, et payez à ce moment-là.', style: c.bodyFont(13, color: muted))),
            const SizedBox(width: 12),
            Padding(padding: const EdgeInsets.only(right: 4, bottom: 4), child: reserveCta(context, r)),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(color: lineColor, height: 1),
        const SizedBox(height: 12),
        offerLink(context),
      ],
    ),
  );
}

Widget _head(Ramble r, {required bool wide}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    overline('${rambleTypeLabel(r)} · ${areaOf(r)} · ${duration(r)}'),
    const SizedBox(height: 10),
    Text(r.title, style: c.titleFont(wide ? 42 : 27, weight: FontWeight.w900)),
    const SizedBox(height: 14),
    guidesLine(r, size: wide ? 40 : 34, fontSize: wide ? 16 : 15, fullName: true),
  ],
);

Widget _body(BuildContext context, Ramble r, {required bool wide}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (r.description?.isNotEmpty == true) ...[
      subHeading('La balade', 'Ce que vous allez découvrir'),
      const SizedBox(height: 12),
      Text(r.description!, style: c.bodyFont(wide ? 17 : 16).copyWith(height: 1.65)),
      const SizedBox(height: 40),
    ],
    subHeading('Infos pratiques', 'Avant de partir'),
    const SizedBox(height: 4),
    practicalInfo(r),
    const SizedBox(height: 40),
    subHeading(r.guides.length > 1 ? 'Vos guides' : 'Votre guide', 'Qui vous accompagne'),
    const SizedBox(height: 18),
    for (final g in r.guides) Padding(padding: const EdgeInsets.only(bottom: 24), child: guideBlock(context, g, wide: wide)),
    if (!wide) giftNudge(context),
  ],
);

class FicheD extends StatefulWidget {
  const FicheD({super.key, required this.r, required this.sessions});
  final Ramble r;
  final List<Ramble> sessions;
  @override
  State<FicheD> createState() => _FicheDState();
}

class _FicheDState extends State<FicheD> {
  final _scroll = ScrollController();
  final _panelKey = GlobalKey();
  bool _barVisible = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) return;
      final visible = box.localToGlobal(Offset(0, box.size.height)).dy < 120;
      if (visible != _barVisible) setState(() => _barVisible = visible);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final wide = isWide(context);
    if (wide) {
      return StickyAsidePage(
        top: [Grid(child: backLink(context)), const SizedBox(height: 20)],
        asideWidth: 400,
        main: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _head(r, wide: true),
            const SizedBox(height: 28),
            AspectRatio(aspectRatio: 16 / 10, child: cover(r, radius: BorderRadius.circular(24))),
            const SizedBox(height: 48),
            _body(context, r, wide: true),
          ],
        ),
        aside: _bookingPanel(context, r, widget.sessions, wide: true),
      );
    }
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            children: [
              Stack(
                children: [
                  AspectRatio(aspectRatio: 16 / 10, child: cover(r)),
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
              ),
              const SizedBox(height: 20),
              Grid(child: _head(r, wide: false)),
              const SizedBox(height: 20),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: KeyedSubtree(key: _panelKey, child: _bookingPanel(context, r, widget.sessions, wide: false))),
              const SizedBox(height: 44),
              Grid(child: _body(context, r, wide: false)),
              const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _barVisible ? stickyReserveBar(context, r, caption: '${dayShort(r)}, ${hourOf(r)} · ${placesText(r).toLowerCase()}') : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
