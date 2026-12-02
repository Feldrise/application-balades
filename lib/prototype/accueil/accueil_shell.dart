// PROTOTYPE — throwaway (branche proto/accueil-navigation).
// Trois variantes de la page d'accueil `/` et de la navigation publique, à choisir avec ?variant=A|B|C sur `/`
// ou la barre flottante (← →). La variante choisie habille aussi les vraies pages publiques (balades, bon cadeau,
// réservations, connexion) : la navigation se juge en cliquant, pas seulement sur l'accueil.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/accueil/variant_b.dart';
import 'package:balade/prototype/accueil/variant_c.dart';
import 'package:balade/prototype/catalogue/catalogue_shell.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_shell.dart';
import 'package:balade/prototype/charte/prototype_switcher.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:balade/prototype/tunnel/tunnel_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _keys = ['A', 'A2', 'B', 'C'];
const _labels = ['A · Vitrine', 'A2 · Vitrine éditoriale', 'B · Agenda d\'abord', 'C · Les guides d\'abord'];
const _pitches = [
  'Accueil long qui raconte : balades en carrousel, bon cadeau, avis, guides, valeurs. Burger → menu plein écran.',
  'A avec les recommandations validées, moins gabarit : grille unique, compositions asymétriques, bandeau ticket, pied vert.',
  'L\'accueil est le programme : filtres, agenda par mois, bon cadeau dans la liste. Onglets en bas sur mobile.',
  'On vend des personnes : histoire, chaque guide et sa prochaine balade. « Réserver » toujours visible, tiroir à droite, barre d\'appel collante.',
];

/// La variante courante, gardée en mémoire quand on navigue hors de l'accueil.
final protoVariant = ValueNotifier<int>(1);

class ProtoHome extends StatelessWidget {
  const ProtoHome({super.key, this.variant});
  final String? variant;

  @override
  Widget build(BuildContext context) {
    final fromUrl = _keys.indexOf(variant ?? '');
    if (fromUrl >= 0 && fromUrl != protoVariant.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => protoVariant.value = fromUrl);
    }
    final index = fromUrl >= 0 ? fromUrl : protoVariant.value;
    return ColoredBox(color: pageBg, child: [const HomeA(), const HomeA2(), const HomeB(), const HomeC()][index]);
  }
}

class ProtoPublicShell extends StatefulWidget {
  const ProtoPublicShell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  State<ProtoPublicShell> createState() => _ProtoPublicShellState();
}

class _ProtoPublicShellState extends State<ProtoPublicShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: protoVariant,
    builder: (context, index, _) {
      final path = widget.path;
      final wide = isWide(context);
      final home = path == '/';
      // proto/catalogue-fiche : sur /balades, la navigation A2 retenue et le sélecteur du catalogue.
      final catalogue = path == '/balades' || path.startsWith('/balades/');
      // proto/bon-cadeau : sur /bon-cadeau, la navigation A2 retenue et le sélecteur du bon cadeau.
      final gift = path == '/bon-cadeau' || path.startsWith('/bon-cadeau/');
      // proto/tunnel-reservation : fiche, réservation et Mes réservations, avec le sélecteur du tunnel.
      final tunnelPage = isTunnelPath(path);
      if (catalogue || gift || tunnelPage) index = 1;
      final Widget bar = switch (index) {
        0 => NavA(path: path),
        1 => NavA2(path: path),
        2 => NavB(path: path),
        _ => NavC(path: path, openDrawer: () => _scaffoldKey.currentState?.openEndDrawer()),
      };
      final bottomTabs = index == 2 && !wide;
      final stickyCta = index == 3 && !wide && home;
      return ValueListenableBuilder<int>(
        valueListenable: tunnelVariant,
        builder: (context, _, _) => Scaffold(
          key: _scaffoldKey,
          backgroundColor: pageBg,
          endDrawer: index == 3 && !wide ? DrawerC(path: path) : null,
          bottomNavigationBar: bottomTabs ? BottomTabsB(path: path) : null,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    bar,
                    Expanded(
                      child: ColoredBox(color: pageBg, child: widget.child),
                    ),
                  ],
                ),
                if (stickyCta) const Positioned(left: 0, right: 0, bottom: 0, child: StickyCtaC()),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: stickyCta || (!wide && (tunnelPage ? tunnelHasBottomBar(path) : (catalogue && path != '/balades'))) ? 90 : 12,
                  child: Center(
                    child: tunnelPage
                        ? TunnelSwitcher(path: path)
                        : gift
                        ? GiftSwitcher(path: path)
                        : catalogue
                        ? CatalogueSwitcher(path: path)
                        : PrototypeSwitcher(
                            labels: _labels,
                            current: index,
                            caption: _pitches[index],
                            onChanged: (i) {
                              protoVariant.value = i;
                              if (home) context.go('/?variant=${_keys[i]}');
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
