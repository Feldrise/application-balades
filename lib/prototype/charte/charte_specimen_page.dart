// PROTOTYPE — throwaway (branche proto/charte-graphique).
// Quatre chartes sur la route /prototype/charte, à choisir avec ?variant=0|A|B|C ou la barre flottante (← →).
import 'package:balade/prototype/charte/chart_foret2.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/charte/prototype_switcher.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

const _keys = ['0', 'A', 'A2', 'B', 'C'];

class CharteSpecimenPage extends StatelessWidget {
  const CharteSpecimenPage({super.key, required this.variant});

  final String? variant;

  @override
  Widget build(BuildContext context) {
    final index = _keys.indexOf(variant ?? 'A2').clamp(0, _keys.length - 1);
    final c = chartes[index];
    protoParams = GoRouterState.of(context).uri.queryParameters;
    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              return c.pageBackground(
                CustomScrollView(
                  key: ValueKey(index),
                  slivers: [
                    SliverToBoxAdapter(child: c.appBar(context)),
                    SliverToBoxAdapter(child: _Centered(maxWidth: wide ? 1200 : double.infinity, padding: 0, child: c.hero(context, wide: wide))),
                    SliverToBoxAdapter(child: _Centered(child: _Specimen(charte: c, wide: wide))),
                    const SliverToBoxAdapter(child: SizedBox(height: 140)),
                  ],
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: PrototypeSwitcher(
                labels: chartes.map((c) => c.name).toList(),
                current: index,
                caption: c.pitch,
                onChanged: (i) => context.go('/prototype/charte?variant=${_keys[i]}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child, this.maxWidth = 1120, this.padding = 16});
  final Widget child;
  final double maxWidth, padding;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(padding: EdgeInsets.symmetric(horizontal: padding), child: child),
    ),
  );
}

class _Specimen extends StatelessWidget {
  const _Specimen({required this.charte, required this.wide});
  final Charte charte;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = charte;
    Widget section(String title, Widget body) => Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [c.sectionTitle(title), const SizedBox(height: 16), body]),
    );

    Widget columns(List<Widget> children) => wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (i, w) in children.indexed) ...[if (i > 0) const SizedBox(width: 24), Expanded(child: w)]])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final (i, w) in children.indexed) ...[if (i > 0) const SizedBox(height: 20), w]]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section('Nos prochaines balades', columns([c.rambleCard(mushrooms), c.rambleCard(dusk), if (wide) c.giftBlock(context)])),
        if (!wide) section('Faire plaisir', c.giftBlock(context)),
        const SizedBox(height: 32),
        const _SpecDivider(),
        columns([
          section('Palette', _Palette(charte: c)),
          section('Typographie', _TypeScale(charte: c)),
        ]),
        columns([
          section(
            'Boutons et badges',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                c.ctaButton('Réserver'),
                const SizedBox(height: 14),
                c.primaryButton('Continuer'),
                const SizedBox(height: 14),
                c.secondaryButton('Offrir une balade', icon: Icons.card_giftcard),
                const SizedBox(height: 14),
                c.textButton('Voir le détail de la balade'),
                const SizedBox(height: 14),
                c.primaryButton('Complet', enabled: false),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    c.badge('7 places restantes', BadgeKind.places),
                    c.badge('Plus que 3 places', BadgeKind.few),
                    c.badge('Complet', BadgeKind.full),
                    c.badge('Confirmée', BadgeKind.confirmed),
                  ],
                ),
              ],
            ),
          ),
          section(
            'Champs',
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(c.radius + 4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  c.field('Prénom', value: 'Camille'),
                  const SizedBox(height: 16),
                  c.field('Email', value: 'camille@exemple', focused: true),
                  const SizedBox(height: 16),
                  c.field('Code du bon cadeau', value: 'K7P2', error: 'Ce code n\'existe pas'),
                  const SizedBox(height: 16),
                  c.field('Téléphone', hint: '06 12 34 56 78'),
                ],
              ),
            ),
          ),
        ]),
        section('Illustrations', _Illustrations(charte: c, wide: wide)),
      ],
    );
  }
}

class _SpecDivider extends StatelessWidget {
  const _SpecDivider();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: Color(0xfff472b6), thickness: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text('PLANCHE DE LA CHARTE', style: GoogleFonts.robotoMono(fontSize: 11, color: const Color(0xffdb2777), fontWeight: FontWeight.w700)),
      ),
      const Expanded(child: Divider(color: Color(0xfff472b6), thickness: 1)),
    ],
  );
}

String _rating(double r) => r >= 7
    ? 'AAA'
    : r >= 4.5
    ? 'AA'
    : r >= 3
    ? 'gros texte'
    : '✗';

String _ratio(double r) => r.toStringAsFixed(1).replaceAll('.', ',');

class _Palette extends StatelessWidget {
  const _Palette({required this.charte});
  final Charte charte;

  @override
  Widget build(BuildContext context) {
    final c = charte;
    final mono = GoogleFonts.robotoMono(fontSize: 11, color: c.muted);
    return Column(
      children: [
        for (final s in c.palette)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 92,
                  height: 56,
                  decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0x22000000))),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _onSwatch('Aa', Colors.white, s.color),
                      _onSwatch('Aa', Pdf.ink, s.color),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(TextSpan(children: [
                        TextSpan(text: s.name, style: c.uiFont(14, color: c.ink)),
                        TextSpan(text: '  ${hex(s.color)}${s.derived ? '  (dérivée, hors PDF)' : ''}', style: mono),
                      ])),
                      Text(s.role, style: c.uiFont(13, weight: FontWeight.w400, color: c.muted)),
                      Text('en texte sur blanc ${_ratio(contrast(s.color, Colors.white))} ${_rating(contrast(s.color, Colors.white))} · sur fond de page ${_ratio(contrast(s.color, c.background))}', style: mono),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _onSwatch(String text, Color fg, Color bg) {
    final r = contrast(fg, bg);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w800, color: fg, height: 1)),
        Text(_ratio(r), style: GoogleFonts.robotoMono(fontSize: 10, color: fg, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale({required this.charte});
  final Charte charte;

  @override
  Widget build(BuildContext context) {
    final mono = GoogleFonts.robotoMono(fontSize: 11, color: charte.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, style, sample) in charte.typeScale)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$label · ${style.fontFamily?.split('_').first} ${style.fontWeight?.value}', style: mono),
                const SizedBox(height: 2),
                Text(sample, style: style),
              ],
            ),
          ),
      ],
    );
  }
}

class _Illustrations extends StatelessWidget {
  const _Illustrations({required this.charte, required this.wide});
  final Charte charte;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = charte;
    final mono = GoogleFonts.robotoMono(fontSize: 11, color: c.muted);
    const steps = ['Choisissez une balade', 'Saisissez le code', 'Gardez le solde'];
    Widget strip(String title, Widget Function(int i) build) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: mono),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.end, children: [for (var i = 0; i < 3; i++) build(i)]),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Traitement de cette charte', style: mono),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 3; i++)
              Flexible(
                child: Column(
                  children: [
                    SizedBox(height: wide ? 190 : 120, child: Align(alignment: Alignment.bottomCenter, child: c.illustration(i, height: wide ? 180 : 110))),
                    const SizedBox(height: 8),
                    Text(steps[i], style: c.uiFont(14, color: c.ink), textAlign: TextAlign.center),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: const Color(0xfff472b6)), borderRadius: BorderRadius.circular(8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              strip('Telles quelles', (i) => lineArt(i, height: 90)),
              const SizedBox(height: 16),
              strip('Teintées vert ombre #0B6D14', (i) => lineArt(i, height: 90, tint: Pdf.shadow)),
              const SizedBox(height: 16),
              strip('Teintées vert foncé #0E8C19', (i) => lineArt(i, height: 90, tint: Pdf.darkGreen)),
              const SizedBox(height: 16),
              strip('Sur pastilles', (i) => onPastille(i, [Pdf.pink, Pdf.cyan, Pdf.yellow][i], size: 90)),
              const SizedBox(height: 16),
              strip('Blanches sur vert ombre', (i) => Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Pdf.shadow, borderRadius: BorderRadius.circular(12)),
                child: lineArt(i, height: 80, tint: Colors.white),
              )),
            ],
          ),
        ),
      ],
    );
  }
}
