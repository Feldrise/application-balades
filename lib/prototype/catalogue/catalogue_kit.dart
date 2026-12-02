// PROTOTYPE — throwaway (branche proto/catalogue-fiche). Briques communes aux variantes du catalogue et de la fiche.
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart' as tunnel_data;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

double gutter(BuildContext context) => isWide(context) ? 40 : 20;

/// Photo de couverture d'une balade (le repli `<img>` contourne l'absence d'en-tête CORS sur /uploads).
Widget cover(Ramble r, {BorderRadius? radius, double? height}) => ClipRRect(
  borderRadius: radius ?? BorderRadius.zero,
  child: SizedBox(
    height: height,
    width: double.infinity,
    child: r.coverImage == null || r.coverImage!.isEmpty
        ? const ColoredBox(color: Color(0xffdfe8df))
        : Image.network(
            coverUrl(r),
            fit: BoxFit.cover,
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xffdfe8df)),
          ),
  ),
);

/// Portrait du guide : la photo en dur pour les trois guides, l'avatar de l'API sinon.
Widget guideAvatar(Guide g, {double size = 32}) {
  final proto = protoGuideOf(g);
  final url = guideAvatarUrl(g);
  return ClipOval(
    child: SizedBox(
      width: size,
      height: size,
      child: proto != null
          ? photo(proto.photo)
          : url != null
          ? Image.network(url, fit: BoxFit.cover, webHtmlElementStrategy: WebHtmlElementStrategy.fallback)
          : const ColoredBox(
              color: Color(0xffdfe8df),
              child: Icon(Icons.person, color: Pdf.shadow),
            ),
    ),
  );
}

/// « Avec Vera » (+ « et Isabelle ») avec les portraits qui se chevauchent.
Widget guidesLine(Ramble r, {double size = 28, double fontSize = 14.5, bool fullName = false}) {
  final gs = r.guides;
  if (gs.isEmpty) return const SizedBox.shrink();
  final names = gs.map((g) => fullName ? guideName(g) : g.firstName).toList();
  final label = names.length == 1 ? 'Avec ${names.first}' : 'Avec ${names.sublist(0, names.length - 1).join(', ')} et ${names.last}';
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: size + (gs.length - 1) * size * 0.6,
        height: size,
        child: Stack(
          children: [
            for (final (i, g) in gs.indexed)
              Positioned(
                left: i * size * 0.6,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: guideAvatar(g, size: size - 4),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(label, style: c.uiFont(fontSize), overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}

Widget placesBadge(Ramble r) {
  if (isFull(r)) return c.badge(placesText(r), BadgeKind.full);
  if (isFew(r)) return c.badge(placesText(r), BadgeKind.few);
  return c.badge(placesText(r), BadgeKind.places);
}

/// « dès 15 € » en texte.
Widget priceFrom(Ramble r, {double size = 18}) => Text.rich(
  TextSpan(
    children: [
      if (r.prices.length > 1)
        TextSpan(
          text: 'dès ',
          style: c.bodyFont(size * 0.72, color: muted),
        ),
      TextSpan(
        text: euros(fromPrice(r)),
        style: c.uiFont(size, weight: FontWeight.w900, color: Pdf.shadow),
      ),
    ],
  ),
);

Widget ovalFrom(Ramble r, {double width = 92}) => oval(euros(fromPrice(r)), width: width, caption: r.prices.length > 1 ? 'DÈS' : null);

Widget metaLine(IconData icon, String text, {double size = 14.5}) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(icon, size: size + 3, color: Pdf.darkGreen),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(text, style: c.bodyFont(size, color: muted)),
      ),
    ],
  ),
);

String reserveLabel(Ramble r) => isFull(r) ? 'Liste d\'attente' : 'Réserver';

/// proto/tunnel-reservation : « Réserver » ouvre le tunnel factice, dans la variante choisie.
void reserveStub(BuildContext context, Ramble r) => tunnel_data.go(context, '/balades/${r.id}/reserver');

Widget reserveCta(BuildContext context, Ramble r, {String? label}) => tappable(c.ctaButton(label ?? reserveLabel(r)), () => reserveStub(context, r));

/// Barre de réservation fixe en bas sur mobile : prix, places, bouton d'appel.
Widget stickyReserveBar(BuildContext context, Ramble r, {String? caption}) => Container(
  decoration: const BoxDecoration(
    color: Colors.white,
    border: Border(top: BorderSide(color: lineColor)),
    boxShadow: [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 16, offset: Offset(0, -4))],
  ),
  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1160),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                priceFrom(r, size: 20),
                const SizedBox(height: 3),
                Text(
                  caption ?? placesText(r),
                  style: c.uiFont(12.5, color: isFull(r) ? const Color(0xffb3000c) : (isFew(r) ? Pdf.ink : muted)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.only(right: 4, bottom: 4), child: reserveCta(context, r)),
        ],
      ),
    ),
  ),
);

/// Lien discret « Offrir cette balade » vers le bon cadeau.
Widget offerLink(BuildContext context) => arrowLink('Offrir cette balade en bon cadeau', () => context.go('/bon-cadeau'));

Widget backLink(BuildContext context) => tappable(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.arrow_back, size: 18, color: Pdf.shadow),
      const SizedBox(width: 6),
      Text('Toutes les balades', style: c.uiFont(14.5, color: Pdf.shadow)),
    ],
  ),
  () => context.go('/balades'),
);

/// Bloc de chargement / erreur autour d'un Future.
class Loaded<T> extends StatelessWidget {
  const Loaded({super.key, required this.future, required this.builder});
  final Future<T> future;
  final Widget Function(BuildContext, T) builder;
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, s) {
      if (s.hasError)
        return Center(
          child: Padding(padding: const EdgeInsets.all(24), child: Text('Erreur : ${s.error}')),
        );
      if (!s.hasData) return const Center(child: CircularProgressIndicator(color: Pdf.shadow));
      return builder(context, s.data as T);
    },
  );
}

// --- Recherche et filtres, partagés par les variantes du catalogue.

class CatalogueFilters {
  const CatalogueFilters({this.search = '', this.month, this.area, this.guide, this.day});
  final String search;
  final String? month, area, guide;
  final DateTime? day;

  CatalogueFilters copy({String? search, String? month, String? area, String? guide, DateTime? day, bool clearMonth = false, bool clearArea = false, bool clearGuide = false, bool clearDay = false}) =>
      CatalogueFilters(
        search: search ?? this.search,
        month: clearMonth ? null : (month ?? this.month),
        area: clearArea ? null : (area ?? this.area),
        guide: clearGuide ? null : (guide ?? this.guide),
        day: clearDay ? null : (day ?? this.day),
      );

  bool get any => search.isNotEmpty || month != null || area != null || guide != null || day != null;

  bool matches(Ramble r) {
    if (search.isNotEmpty) {
      final hay = '${r.title} ${r.description} ${r.location} ${r.guides.map(guideName).join(' ')}'.toLowerCase();
      if (!search.toLowerCase().split(' ').where((w) => w.isNotEmpty).every(hay.contains)) return false;
    }
    if (month != null && monthOf(r) != month) return false;
    if (area != null && areaOf(r) != area) return false;
    if (guide != null && !r.guides.any((g) => g.firstName == guide)) return false;
    if (day != null) {
      final d = local(r);
      if (d.year != day!.year || d.month != day!.month || d.day != day!.day) return false;
    }
    return true;
  }
}

final catalogueFilters = ValueNotifier(const CatalogueFilters());

Widget filterChip(String label, bool on, VoidCallback onTap, {Widget? leading}) => tappable(
  AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    height: 38,
    padding: EdgeInsets.only(left: leading != null ? 5 : 14, right: 14),
    decoration: BoxDecoration(
      color: on ? Pdf.shadow : Colors.white,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: on ? Pdf.shadow : lineColor, width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: 7)],
        Text(label, style: c.uiFont(14, color: on ? Colors.white : ink)),
      ],
    ),
  ),
  onTap,
);

/// Champ de recherche rond, sobre.
class SearchBox extends StatefulWidget {
  const SearchBox({super.key, this.hint = 'Champignons, oiseaux, Paimpont…'});
  final String hint;
  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  late final _ctrl = TextEditingController(text: catalogueFilters.value.search);
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _ctrl,
    onChanged: (v) => catalogueFilters.value = catalogueFilters.value.copy(search: v),
    style: c.bodyFont(15.5),
    cursorColor: Pdf.shadow,
    decoration: InputDecoration(
      hintText: widget.hint,
      hintStyle: c.bodyFont(15.5, color: muted),
      prefixIcon: const Icon(Icons.search, color: Pdf.shadow),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(99),
        borderSide: const BorderSide(color: lineColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(99),
        borderSide: const BorderSide(color: Pdf.shadow, width: 2),
      ),
    ),
  );
}

/// Pastilles de filtre sur une ligne qui défile : mois, Rennes / Brocéliande, guides.
Widget filterRow(BuildContext context, List<Ramble> all, CatalogueFilters f, {bool months = true}) {
  final monthsList = <String>[];
  for (final r in all) {
    if (!monthsList.contains(monthOf(r))) monthsList.add(monthOf(r));
  }
  final guides = <Guide>[];
  for (final r in all) {
    for (final g in r.guides) {
      if (!guides.any((o) => o.firstName == g.firstName)) guides.add(g);
    }
  }
  void set(CatalogueFilters n) => catalogueFilters.value = n;
  final sep = Container(width: 1.5, height: 22, margin: const EdgeInsets.symmetric(horizontal: 6), color: lineColor);
  final chips = <Widget>[
    if (months) ...[for (final m in monthsList.take(4)) filterChip(m.split(' ').first, f.month == m, () => set(f.month == m ? f.copy(clearMonth: true) : f.copy(month: m))), sep],
    for (final a in ['Rennes', 'Brocéliande']) filterChip(a, f.area == a, () => set(f.area == a ? f.copy(clearArea: true) : f.copy(area: a))),
    sep,
    for (final g in guides)
      filterChip('Avec ${g.firstName}', f.guide == g.firstName, () => set(f.guide == g.firstName ? f.copy(clearGuide: true) : f.copy(guide: g.firstName)), leading: guideAvatar(g, size: 28)),
  ];
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: EdgeInsets.symmetric(horizontal: isWide(context) ? 0 : 20),
    child: Row(
      children: [
        for (final (i, w) in chips.indexed) ...[if (i > 0) const SizedBox(width: 8), w],
      ],
    ),
  );
}

Widget resultsLine(List<Ramble> shown, CatalogueFilters f) => Row(
  children: [
    Text('${shown.length} balade${shown.length > 1 ? 's' : ''}${f.any ? ' trouvée${shown.length > 1 ? 's' : ''}' : ' au programme'}', style: c.uiFont(14, color: muted)),
    if (f.any) ...[
      const SizedBox(width: 14),
      tappable(
        Text(
          'Tout effacer',
          style: c.uiFont(14, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow),
        ),
        () => catalogueFilters.value = const CatalogueFilters(),
      ),
    ],
  ],
);

Widget emptyResults(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 40),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aucune balade ne correspond', style: c.titleFont(20)),
            const SizedBox(height: 8),
            Text('Essayez un autre mois ou un autre guide, ou offrez une balade : ils choisiront la date.', style: c.bodyFont(15, color: muted)),
            const SizedBox(height: 14),
            arrowLink('Offrir un bon cadeau', () => context.go('/bon-cadeau')),
          ],
        ),
      ),
      c.illustration(0, height: 120),
    ],
  ),
);

/// En-tête du catalogue : surtitre, titre, une phrase. Commun aux variantes pour ne juger que la liste.
Widget catalogueIntro(BuildContext context) {
  final wide = isWide(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline('Rennes et Brocéliande · toute l\'année'),
      const SizedBox(height: 10),
      Text('Le programme des balades', style: c.titleFont(wide ? 44 : 30, weight: FontWeight.w900)),
      const SizedBox(height: 10),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Text('Petits groupes de 8 à 10 personnes, dès 6 ans, avec un guide naturaliste. Choisissez une date, on s\'occupe du reste.', style: c.bodyFont(wide ? 17 : 15.5, color: muted)),
      ),
    ],
  );
}

/// Section titrée sur la fiche : surtitre et titre, plus petits que sur l'accueil.
Widget subHeading(String over, String title) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    overline(over),
    const SizedBox(height: 6),
    Text(title, style: c.titleFont(22)),
  ],
);

/// Infos pratiques de la fiche, en liste sans cadre.
Widget practicalInfo(Ramble r) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (r.meetingPoint?.isNotEmpty == true) _info('Rendez-vous', r.meetingPoint!, Icons.place_outlined),
    if (r.equipmentNeeded?.isNotEmpty == true) _info('À prévoir', r.equipmentNeeded!, Icons.backpack_outlined),
    if (r.prerequisites?.isNotEmpty == true) _info('Bon à savoir', r.prerequisites!, Icons.info_outline),
  ],
);

Widget _info(String label, String text, IconData icon) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 12),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: Pdf.darkGreen, size: 22),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: c.uiFont(15, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(text, style: c.bodyFont(15, color: muted)),
          ],
        ),
      ),
    ],
  ),
);

/// Les tarifs en lignes : libellé à gauche, montant à droite.
Widget pricesList(Ramble r, {double size = 16}) => Column(
  children: [
    for (final (i, p) in r.prices.indexed) ...[
      if (i > 0) const Divider(color: lineColor, height: 1),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(p.label, style: c.bodyFont(size))),
            const SizedBox(width: 12),
            Text(
              euros(p.amount),
              style: c.uiFont(size + 2, weight: FontWeight.w900, color: Pdf.shadow),
            ),
          ],
        ),
      ),
    ],
  ],
);

/// Le guide en grand : portrait, spécialités, nom, présentation.
Widget guideBlock(BuildContext context, Guide g, {bool wide = false}) {
  final proto = protoGuideOf(g);
  final pic = SizedBox(
    width: wide ? 200 : 110,
    height: wide ? 240 : 130,
    child: proto != null
        ? photo(proto.photo, radius: BorderRadius.circular(18))
        : ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: guideAvatarUrl(g) != null
                ? Image.network(guideAvatarUrl(g)!, fit: BoxFit.cover, webHtmlElementStrategy: WebHtmlElementStrategy.fallback)
                : const ColoredBox(color: Color(0xffdfe8df)),
          ),
  );
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      pic,
      SizedBox(width: wide ? 32 : 18),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            overline(guideTopics(g)),
            const SizedBox(height: 6),
            Text(guideName(g), style: c.titleFont(wide ? 26 : 20)),
            const SizedBox(height: 8),
            Text(guidePitch(g), style: c.bodyFont(wide ? 16 : 14.5, color: muted)),
          ],
        ),
      ),
    ],
  );
}

/// Petit encart bon cadeau sur la fiche, façon ticket.
Widget giftNudge(BuildContext context) => Container(
  padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
  decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(16)),
  child: Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pour offrir ?', style: c.titleFont(18)),
            const SizedBox(height: 4),
            Text('Un bon cadeau du montant de votre choix, valable 12 mois : ils choisiront la date.', style: c.bodyFont(14, color: muted)),
            const SizedBox(height: 10),
            arrowLink('Offrir un bon cadeau', () => context.go('/bon-cadeau')),
          ],
        ),
      ),
      const SizedBox(width: 8),
      c.illustration(2, height: 96),
    ],
  ),
);

/// Page desktop avec un encart collant à droite, aligné sur la grille : il suit le défilement et s'arrête au pied de page.
class StickyAsidePage extends StatefulWidget {
  const StickyAsidePage({super.key, required this.top, required this.main, required this.aside, this.asideWidth = 380, this.asideTop = 0, this.gap = 56});
  final List<Widget> top;
  final Widget main, aside;
  final double asideWidth, asideTop, gap;
  @override
  State<StickyAsidePage> createState() => _StickyAsidePageState();
}

class _StickyAsidePageState extends State<StickyAsidePage> {
  final _scroll = ScrollController();
  final _stack = GlobalKey(), _anchor = GlobalKey(), _footer = GlobalKey(), _card = GlobalKey();
  double _top = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_place);
    WidgetsBinding.instance.addPostFrameCallback((_) => _place());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double? _y(GlobalKey k) {
    final box = k.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null || !box.attached) return null;
    return box.localToGlobal(Offset.zero, ancestor: stack).dy;
  }

  void _place() {
    final anchor = _y(_anchor), footer = _y(_footer);
    final h = (_card.currentContext?.findRenderObject() as RenderBox?)?.size.height ?? 0;
    if (anchor == null) return;
    var top = anchor + widget.asideTop;
    if (top < 24) top = 24;
    if (footer != null && top + h + 48 > footer) top = footer - h - 48;
    if (top != _top || !_ready)
      setState(() {
        _top = top;
        _ready = true;
      });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final double right = (width > 1240 ? (width - 1240) / 2 : 0) + 40;
    return Stack(
      key: _stack,
      children: [
        ListView(
          controller: _scroll,
          padding: const EdgeInsets.only(top: 32),
          children: [
            ...widget.top,
            Grid(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(key: _anchor, crossAxisAlignment: CrossAxisAlignment.start, children: [widget.main]),
                  ),
                  SizedBox(width: widget.gap + widget.asideWidth),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 100),
              child: SiteFooter(key: _footer),
            ),
          ],
        ),
        Positioned(
          right: right,
          top: _top,
          width: widget.asideWidth,
          child: Opacity(
            opacity: _ready ? 1 : 0,
            child: KeyedSubtree(key: _card, child: widget.aside),
          ),
        ),
      ],
    );
  }
}
