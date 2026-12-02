// PROTOTYPE — throwaway (branche proto/accueil-navigation).
// A2 · Vitrine éditoriale : la structure de A, avec les recommandations validées (guides avec leur prochaine balade,
// sans valeurs, « Vous êtes guide ? » discret), mais moins « gabarit » : une seule grille, des compositions
// asymétriques (bandeau à fond perdu, balade à la une, guides en quinconce), moins de cartes identiques,
// des surtitres au lieu du même filet partout, un bandeau bon cadeau façon ticket, un pied de page vert ombre.
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _cream = Color(0xfffff6d6);

/// La grille unique : 1240 px max, 40 px de marge sur desktop, 20 sur mobile. Barre, sections et pied s'y alignent.
class Grid extends StatelessWidget {
  const Grid({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1240),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isWide(context) ? 40 : 20),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

Widget _overline(String text, {Color color = Pdf.shadow}) => Text(
  text.toUpperCase(),
  style: c.uiFont(12, weight: FontWeight.w800, color: color, spacing: 1.4),
);

/// Titre de section : surtitre en capitales espacées, puis le titre.
Widget _heading(BuildContext context, String overline, String title, {Widget? trailing}) {
  final wide = isWide(context);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _overline(overline),
            const SizedBox(height: 8),
            Text(title, style: c.titleFont(wide ? 34 : 25, weight: FontWeight.w800)),
          ],
        ),
      ),
      if (trailing != null && wide) trailing,
    ],
  );
}

Widget _arrowLink(String label, VoidCallback onTap) => tappable(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: c.uiFont(15, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow, decorationThickness: 1.5),
      ),
      const SizedBox(width: 6),
      const Icon(Icons.arrow_forward, size: 18, color: Pdf.shadow),
    ],
  ),
  onTap,
);

/// Bouton d'appel jaune compact, pour la barre : même dessin, ombre de 3 px qui ne déborde pas de la barre.
Widget _barCta(String label, {IconData? icon}) => Container(
  height: 44,
  padding: const EdgeInsets.symmetric(horizontal: 16),
  decoration: BoxDecoration(
    color: Pdf.yellow,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: Pdf.ink, width: 2),
    boxShadow: const [BoxShadow(color: Pdf.shadow, offset: Offset(3, 3))],
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[Icon(icon, size: 18, color: Pdf.ink), const SizedBox(width: 8)],
      Text(
        label,
        style: c.uiFont(15, weight: FontWeight.w900, color: Pdf.ink),
      ),
    ],
  ),
);

class _DashedLine extends StatelessWidget {
  const _DashedLine();
  static const color = Pdf.shadow;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final n = (constraints.maxWidth / 14).floor();
      return Row(
        children: [for (var i = 0; i < n; i++) Container(width: 8, height: 2, margin: const EdgeInsets.only(right: 6), color: color)],
      );
    },
  );
}

class HomeA2 extends StatelessWidget {
  const HomeA2({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return ListView(
      children: [
        const _Hero(),
        Padding(
          padding: EdgeInsets.only(top: wide ? 96 : 56),
          child: const _NextBalades(),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 120 : 72),
          child: const _GiftBand(),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 110 : 64),
          child: const _Reviews(),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 110 : 64),
          child: const _Guides(),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 120 : 80),
          child: const _Footer(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Bandeau : photo à fond perdu à droite (desktop) ou en haut (mobile), carte de texte qui la chevauche,
// la créatrice à cheval entre les deux. Les faits pratiques en une ligne dessous, sans tuiles.

class _Hero extends StatelessWidget {
  const _Hero();

  Widget _title(double size) => Text.rich(
    TextSpan(
      style: c.titleFont(size, weight: FontWeight.w900),
      children: [
        const TextSpan(text: 'Sortez observer '),
        TextSpan(
          text: 'le vivant',
          style: c.bodyFont(size, weight: FontWeight.w600, style: FontStyle.italic, color: Pdf.shadow).copyWith(height: 1.15),
        ),
        const TextSpan(text: ', tout près de chez vous'),
      ],
    ),
  );

  Widget _facts(BuildContext context) {
    final items = ['Dès 6 ans', '8 à 10 personnes', '1h30 à 2h', 'Rennes et Brocéliande', 'Guides naturalistes diplômés'];
    if (!isWide(context)) {
      return Text.rich(
        TextSpan(
          children: [
            for (final (i, f) in items.indexed) ...[
              if (i > 0)
                TextSpan(
                  text: '  •\u00a0',
                  style: c.uiFont(14.5, color: Pdf.darkGreen),
                ),
              TextSpan(
                text: f.replaceAll(' ', '\u00a0'),
                style: c.uiFont(14.5, weight: FontWeight.w700, color: muted),
              ),
            ],
          ],
        ),
        style: const TextStyle(height: 1.7),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, f) in items.indexed) ...[
          if (i > 0)
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(gradient: c.accentGradient, shape: BoxShape.circle),
            ),
          Text(
            f,
            style: c.uiFont(14.5, weight: FontWeight.w700, color: muted),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final width = MediaQuery.sizeOf(context).width;
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(height: 300, width: double.infinity, child: photo(heroG4)),
              Container(
                margin: const EdgeInsets.only(top: 250, right: 28),
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topRight: Radius.circular(28), bottomRight: Radius.circular(28)),
                  boxShadow: [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 8))],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(right: -14, bottom: -24, child: c.illustration(1, height: 128)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _overline('Balades nature guidées'),
                        const SizedBox(height: 10),
                        _title(31),
                        const SizedBox(height: 12),
                        Text(
                          'Des guides passionnés vous montrent la nature qui vous entoure : champignons, oiseaux, plantes sauvages…',
                          style: c.bodyFont(15.5, color: muted),
                        ),
                        const SizedBox(height: 22),
                        tappable(c.ctaButton('Voir les balades'), () => context.go('/balades')),
                        const SizedBox(height: 14),
                        _arrowLink('Offrir une balade', () => context.go('/bon-cadeau')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 0), child: _facts(context)),
        ],
      );
    }
    final photoLeft = width * 0.52;
    final gridLeft = (width > 1240 ? (width - 1240) / 2 : 0) + 40;
    final textWidth = photoLeft - gridLeft - 40;
    final titleSize = width >= 1280 ? 58.0 : 46.0;
    return Column(
      children: [
        SizedBox(
          height: 580,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: photoLeft,
                right: 0,
                top: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40)),
                  child: photo(heroG4),
                ),
              ),
              Grid(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: textWidth,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _overline('Balades nature guidées · Rennes et Brocéliande'),
                        const SizedBox(height: 18),
                        _title(titleSize),
                        const SizedBox(height: 20),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 470),
                          child: Text(
                            'Des guides passionnés vous montrent la nature qui vous entoure : champignons, oiseaux, plantes sauvages… Partout, même juste à côté de chez vous.',
                            style: c.bodyFont(18, color: muted),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Row(
                          children: [
                            tappable(c.ctaButton('Voir les balades'), () => context.go('/balades')),
                            const SizedBox(width: 28),
                            _arrowLink('Offrir une balade', () => context.go('/bon-cadeau')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(left: photoLeft - 175, bottom: -40, child: c.illustration(1, height: 205)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 56),
          child: Grid(child: _facts(context)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Prochaines balades : sur desktop, la plus proche à la une et les suivantes en liste à côté ; sur mobile, le carrousel
// de cartes de la charte.

class _NextBalades extends StatelessWidget {
  const _NextBalades();

  Widget _featured(BuildContext context, ProtoBalade b) => tappable(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AspectRatio(
              aspectRatio: 3 / 2,
              child: photo(b.photo, radius: BorderRadius.circular(20)),
            ),
            Positioned(
              left: 18,
              top: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  b.date.toUpperCase(),
                  style: c.uiFont(13, weight: FontWeight.w900, color: Pdf.shadow, spacing: 0.5),
                ),
              ),
            ),
            Positioned(right: 22, bottom: -34, child: oval('${b.fromPrice} €', width: 110, caption: 'DÈS')),
          ],
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.only(right: 140),
          child: Text(b.title, style: c.titleFont(28)),
        ),
        const SizedBox(height: 10),
        Text('${b.time} · ${b.place}', style: c.bodyFont(16, color: muted)),
        const SizedBox(height: 14),
        Row(
          children: [
            guidePortrait(b.g, size: 32),
            const SizedBox(width: 10),
            Text('Avec ${b.g.firstName}', style: c.uiFont(15)),
            const SizedBox(width: 14),
            c.badge('Plus que ${b.remaining} places', BadgeKind.few),
          ],
        ),
      ],
    ),
    () => context.go('/balades'),
  );

  Widget _row(BuildContext context, ProtoBalade b) => tappable(
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 128, height: 96, child: photo(b.photo, radius: BorderRadius.circular(14))),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _overline(b.date),
                const SizedBox(height: 6),
                Text(b.title, style: c.titleFont(19)),
                const SizedBox(height: 4),
                Text('${b.place} · avec ${b.g.firstName}', style: c.bodyFont(14, color: muted)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'dès ',
                            style: c.bodyFont(13, color: muted),
                          ),
                          TextSpan(
                            text: '${b.fromPrice} €',
                            style: c.uiFont(17, weight: FontWeight.w900, color: Pdf.shadow),
                          ),
                        ],
                      ),
                    ),
                    if (b.full) ...[const SizedBox(width: 12), c.badge('Complet · liste d\'attente', BadgeKind.full)],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    () => context.go('/balades'),
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final all = _arrowLink('Tout le programme', () => context.go('/balades'));
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Grid(child: _heading(context, 'Au programme', 'Les prochaines balades')),
          const SizedBox(height: 22),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, b) in protoBalades.indexed) ...[if (i > 0) const SizedBox(width: 14), SizedBox(width: 300, child: c.rambleCard(b))],
              ],
            ),
          ),
          Grid(child: all),
        ],
      );
    }
    final rest = protoBalades.skip(1).take(3).toList();
    return Grid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(context, 'Au programme', 'Les prochaines balades', trailing: all),
          const SizedBox(height: 36),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: _featured(context, protoBalades.first)),
              const SizedBox(width: 56),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final (i, b) in rest.indexed) ...[if (i > 0) const Divider(color: lineColor, height: 1), _row(context, b)],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Bon cadeau : un bandeau crème à fond perdu, bordé de pointillés comme un ticket, la femme au panier qui en déborde.

class _GiftBand extends StatelessWidget {
  const _GiftBand();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final title = Text.rich(
      TextSpan(
        style: c.titleFont(wide ? 40 : 28, weight: FontWeight.w900),
        children: [
          const TextSpan(text: 'Offrez une balade,\nils choisiront '),
          TextSpan(
            text: 'la date',
            style: c.titleFont(wide ? 40 : 28, weight: FontWeight.w900).copyWith(background: Paint()..color = Pdf.yellow),
          ),
        ],
      ),
    );
    final perks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in ['Le montant de votre choix', 'Valable 12 mois, sur toutes les balades', 'Reçu en PDF, prêt à imprimer'])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, size: 18, color: Pdf.shadow),
                const SizedBox(width: 8),
                Flexible(child: Text(p, style: c.bodyFont(15.5))),
              ],
            ),
          ),
      ],
    );
    final cta = tappable(c.ctaButton('Offrir un bon cadeau', icon: Icons.card_giftcard), () => context.go('/bon-cadeau'));
    return Container(
      color: _cream,
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.only(top: 14), child: _DashedLine()),
          Grid(
            child: wide
                ? SizedBox(
                    height: 380,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(left: -10, bottom: -14, child: c.illustration(2, height: 330)),
                        Padding(
                          padding: const EdgeInsets.only(left: 300),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Transform.rotate(angle: -0.05, alignment: Alignment.centerLeft, child: ticket.sticker('À OFFRIR')),
                                    const SizedBox(height: 16),
                                    title,
                                    const SizedBox(height: 28),
                                    cta,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 40),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Transform.rotate(angle: 0.08, child: oval('40 €', width: 150)),
                                  const SizedBox(height: 30),
                                  perks,
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 36),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.rotate(angle: -0.05, alignment: Alignment.centerLeft, child: ticket.sticker('À OFFRIR')),
                            const SizedBox(height: 14),
                            title,
                            const SizedBox(height: 22),
                            perks,
                            const SizedBox(height: 18),
                            cta,
                            const SizedBox(height: 150),
                          ],
                        ),
                        Positioned(right: 0, top: 0, child: Transform.rotate(angle: 0.1, child: oval('40 €', width: 96))),
                        Positioned(right: -6, bottom: -14, child: c.illustration(2, height: 170)),
                      ],
                    ),
                  ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 14), child: _DashedLine()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Avis : une grande citation, les autres en texte courant séparé par des filets, sans cartes.

class _Reviews extends StatelessWidget {
  const _Reviews();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final main = protoReviews.first;
    final big = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: wide ? -14 : -6,
              top: wide ? -62 : -44,
              child: Text(
                '“',
                style: c.bodyFont(wide ? 190 : 130, weight: FontWeight.w700, color: Pdf.darkGreen.withValues(alpha: 0.16)).copyWith(height: 1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(main.$2, style: c.bodyFont(wide ? 26 : 20, style: FontStyle.italic).copyWith(height: 1.45)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            stars(size: 18),
            const SizedBox(width: 10),
            Text('${main.$1}, avis Google', style: c.uiFont(14, color: muted)),
          ],
        ),
      ],
    );
    final small = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, r) in protoReviews.skip(1).take(3).indexed) ...[
          if (i > 0) const Divider(color: lineColor, height: 40),
          Text('« ${r.$2} »', style: c.bodyFont(15.5)),
          const SizedBox(height: 8),
          Text(r.$1, style: c.uiFont(13, color: muted)),
        ],
      ],
    );
    return Grid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _overline('Ils sont venus'),
          SizedBox(height: wide ? 24 : 12),
          wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: big),
                    const SizedBox(width: 80),
                    Expanded(
                      flex: 4,
                      child: Padding(padding: const EdgeInsets.only(top: 40), child: small),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    big,
                    const Divider(color: lineColor, height: 56),
                    small,
                  ],
                ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Guides : en quinconce, photo d'un côté puis de l'autre, chacun avec sa prochaine balade.

class _Guides extends StatelessWidget {
  const _Guides();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Grid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(context, 'Vos guides', 'Trois guides, trois façons de raconter le vivant'),
          SizedBox(height: wide ? 56 : 32),
          for (final (i, g) in protoGuides.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: wide ? 72 : 48),
              child: _GuideRow(g, flip: i.isOdd),
            ),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow(this.g, {required this.flip});
  final ProtoGuide g;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final next = protoBalades.firstWhere((b) => b.g == g && !b.full);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _overline(g.topics.join(' · ')),
        const SizedBox(height: 10),
        Text(g.name, style: c.titleFont(wide ? 32 : 24)),
        const SizedBox(height: 12),
        Text(g.pitch, style: c.bodyFont(wide ? 17 : 15.5, color: muted)),
        const SizedBox(height: 22),
        tappable(
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: lineColor),
            ),
            child: Row(
              children: [
                SizedBox(width: 64, height: 64, child: photo(next.photo, radius: BorderRadius.circular(10))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sa prochaine balade · ${next.date}', style: c.uiFont(12.5, color: muted)),
                      const SizedBox(height: 4),
                      Text(next.title, style: c.titleFont(16), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Pdf.shadow),
              ],
            ),
          ),
          () => context.go('/balades'),
        ),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: flip ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          FractionallySizedBox(
            widthFactor: 0.78,
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: photo(g.photo, radius: BorderRadius.circular(20)),
            ),
          ),
          const SizedBox(height: 20),
          text,
        ],
      );
    }
    final pic = SizedBox(width: 380, height: 460, child: photo(g.photo, radius: BorderRadius.circular(24)));
    return Padding(
      padding: EdgeInsets.only(right: flip ? 60 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: flip
            ? [const SizedBox(width: 90), Expanded(child: text), const SizedBox(width: 72), pic]
            : [pic, const SizedBox(width: 72), Expanded(child: text), const SizedBox(width: 90)],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Pied de page vert ombre, l'homme aux jumelles posé dessus.

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final white = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.75);
    Widget footLink(String label, String route) => tappable(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(label, style: c.uiFont(15, color: white)),
      ),
      () => context.go(route),
    );
    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: pdfLogoImage(height: 34),
        ),
        const SizedBox(height: 16),
        Text('Des guides nature indépendants, passionnés par le vivant sous toutes ses formes.', style: c.bodyFont(15, color: soft)),
      ],
    );
    final group = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _overline('Pour les groupes', color: Pdf.yellow),
        const SizedBox(height: 10),
        Text('École, entreprise, centre de loisirs : balades, ateliers et conférences sur devis.', style: c.bodyFont(15, color: soft)),
        const SizedBox(height: 10),
        Text(
          'contact@baladeecologique.com',
          style: c.uiFont(15, color: white).copyWith(decoration: TextDecoration.underline, decorationColor: white),
        ),
      ],
    );
    final links = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _overline('Balade EcoLogique', color: Pdf.yellow),
        const SizedBox(height: 6),
        footLink('Les balades', '/balades'),
        footLink('Offrir un bon cadeau', '/bon-cadeau'),
        footLink('Solde d\'un bon cadeau', '/bon-cadeau/solde'),
        footLink('Mes réservations', '/mes-reservations'),
      ],
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          color: Pdf.shadow,
          padding: EdgeInsets.fromLTRB(0, wide ? 64 : 48, 0, 28),
          child: Grid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: brand),
                          const SizedBox(width: 64),
                          Expanded(flex: 4, child: group),
                          const SizedBox(width: 64),
                          Expanded(flex: 3, child: links),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [brand, const SizedBox(height: 32), group, const SizedBox(height: 32), links],
                      ),
                const SizedBox(height: 40),
                Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    Text('© 2026 Balade EcoLogique', style: c.uiFont(13, color: soft)),
                    Text('Instagram', style: c.uiFont(13, color: soft)),
                    Text('Facebook', style: c.uiFont(13, color: soft)),
                    tappable(Text('Vous êtes guide ? Espace guide', style: c.uiFont(13, color: soft)), () => context.go('/admin')),
                  ],
                ),
                SizedBox(height: wide ? 70 : 110),
              ],
            ),
          ),
        ),
        Positioned(
          right: wide ? 80 : 12,
          top: wide ? -150 : -112,
          child: c.illustration(0, height: wide ? 170 : 128),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------
// Navigation A2 : barre alignée sur la grille, liens à plat, « Vous êtes guide ? » discret et bouton jaune compact ;
// burger et menu plein écran sur mobile.

class NavA2 extends ConsumerWidget {
  const NavA2({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = isWide(context);
    if (wide) {
      Widget navLink(NavEntry e) {
        final on = isOn(path, e.route);
        return tappable(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 7),
                Text(
                  e.label,
                  style: c.uiFont(16, weight: on ? FontWeight.w800 : FontWeight.w600, color: on ? Pdf.shadow : ink),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 20,
                  height: 3,
                  decoration: BoxDecoration(gradient: on ? c.accentGradient : null, borderRadius: BorderRadius.circular(2)),
                ),
              ],
            ),
          ),
          () => context.go(e.route),
        );
      }

      return topBarFrame(
        height: 80,
        child: Grid(
          child: Row(
            children: [
              tappable(pdfLogoImage(height: 42), () => context.go('/')),
              const SizedBox(width: 36),
              navLink(navBalades),
              navLink(navReservations),
              const Spacer(),
              tappable(
                Text(
                  'Vous êtes guide ?',
                  style: c.uiFont(14, weight: FontWeight.w600, color: muted),
                ),
                () => context.go('/admin'),
              ),
              const SizedBox(width: 24),
              tappable(_barCta('Offrir un bon cadeau', icon: Icons.card_giftcard), () => context.go('/bon-cadeau')),
            ],
          ),
        ),
      );
    }
    return topBarFrame(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Row(
          children: [
            tappable(pdfLogoImage(height: 32), () => context.go('/')),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.menu, color: ink, size: 28),
              tooltip: 'Menu',
              onPressed: () => _openMenu(context),
            ),
          ],
        ),
      ),
    );
  }

  void _openMenu(BuildContext context) => showGeneralDialog(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, _) => _MenuA2(
      path: path,
      go: (route) {
        Navigator.of(dialogContext).pop();
        context.go(route);
      },
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -0.03), end: Offset.zero).animate(animation),
        child: child,
      ),
    ),
  );
}

class _MenuA2 extends ConsumerWidget {
  const _MenuA2({required this.path, required this.go});
  final String path;
  final ValueChanged<String> go;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget entry(String label, String route) {
      final on = route == '/' ? path == '/' : isOn(path, route);
      return InkWell(
        onTap: () => go(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                style: c.titleFont(32, weight: FontWeight.w900, color: on ? Pdf.shadow : ink),
              ),
              if (on) ...[
                const SizedBox(width: 12),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(gradient: c.accentGradient, shape: BoxShape.circle),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            topBarFrame(
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 8),
                child: Row(
                  children: [
                    pdfLogoImage(height: 32),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: ink, size: 28),
                      tooltip: 'Fermer',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned(right: -10, bottom: 0, child: c.illustration(1, height: 210)),
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    children: [
                      entry('Accueil', '/'),
                      entry('Les balades', '/balades'),
                      entry('Mes réservations', '/mes-reservations'),
                      const SizedBox(height: 22),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: tappable(c.ctaButton('Offrir un bon cadeau', icon: Icons.card_giftcard), () => go('/bon-cadeau')),
                      ),
                      const SizedBox(height: 40),
                      tappable(
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text('Vous êtes guide ? ${managementLabel(ref)}', style: c.uiFont(15, color: Pdf.shadow)),
                        ),
                        () => go('/admin'),
                      ),
                      if (isSignedIn(ref))
                        tappable(
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('Se déconnecter', style: c.uiFont(15, color: muted)),
                          ),
                          () async {
                            await signOut(ref);
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        )
                      else
                        tappable(
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('Se connecter', style: c.uiFont(15, color: muted)),
                          ),
                          () => go('/connexion'),
                        ),
                      const SizedBox(height: 6),
                      Text('contact@baladeecologique.com', style: c.bodyFont(14, color: muted)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
