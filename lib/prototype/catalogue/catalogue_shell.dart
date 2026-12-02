// PROTOTYPE — throwaway (branche proto/catalogue-fiche).
// Trois variantes du catalogue `/balades` et de la fiche `/balades/:id`, à choisir avec ?variant=A|B|C|D ou la barre
// flottante (← →). La variante choisie vaut pour le catalogue et la fiche. ?donnees=reelles|demo bascule les données.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/catalogue/variant_a.dart';
import 'package:balade/prototype/catalogue/variant_b.dart';
import 'package:balade/prototype/catalogue/variant_c.dart';
import 'package:balade/prototype/catalogue/variant_d.dart';
import 'package:balade/prototype/charte/prototype_switcher.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

const _keys = ['A', 'B', 'C', 'D'];
const _labels = ['A · Programme', 'B · Par balade', 'C · Calendrier', 'D · Calendrier + encart'];
const _pitches = [
  'Agenda par mois, une ligne par date, sans cartes. Fiche classique : photo, colonne de texte, encart de réservation collant (desktop) / barre fixe (mobile).',
  'Les dates d\'une même balade regroupées en une carte, dates en pastilles. Fiche éditoriale : bandeau de l\'accueil, choix de la date, tarifs en ticket.',
  'Calendrier du mois, toucher un jour filtre. Cartes larges photo à gauche. Fiche « billet d\'abord » : tout pour réserver sans défiler.',
  'Catalogue de C avec « aussi le… ». Fiche : tout pour réserver sans défiler, sans billet. Encart blanc avec toutes les dates (celle affichée reste sélectionnée), places, tarifs.',
];

final catalogueVariant = ValueNotifier<int>(3);

void _syncParams(GoRouterState state) {
  final v = _keys.indexOf(state.uri.queryParameters['variant'] ?? '');
  final d = state.uri.queryParameters['donnees'];
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (v >= 0) catalogueVariant.value = v;
    if (d != null) demoData.value = d != 'reelles';
  });
}

class ProtoCatalogue extends StatelessWidget {
  const ProtoCatalogue({super.key, required this.state});
  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    _syncParams(state);
    return ListenableBuilder(
      listenable: Listenable.merge([catalogueVariant, demoData]),
      builder: (context, _) => Loaded(
        key: ValueKey(demoData.value),
        future: upcomingRambles(),
        builder: (context, all) => switch (catalogueVariant.value) {
          0 => CatalogueA(all: all),
          1 => CatalogueB(all: all),
          2 => CatalogueC(all: all),
          _ => CatalogueC(all: all, otherDates: true), // D : le calendrier de C, avec « aussi le… »
        },
      ),
    );
  }
}

class ProtoFiche extends StatelessWidget {
  const ProtoFiche({super.key, required this.id, required this.state});
  final int id;
  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    _syncParams(state);
    return ListenableBuilder(
      listenable: Listenable.merge([catalogueVariant, demoData]),
      builder: (context, _) => Loaded(
        key: ValueKey('$id-${demoData.value}'),
        future: () async {
          final r = await rambleById(id);
          return (r, r == null ? <dynamic>[] : await sessionsOf(r));
        }(),
        builder: (context, data) {
          final (r, sessions) = data;
          if (r == null) {
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Balade introuvable dans ce mode de données.', style: c.bodyFont(16))));
          }
          return switch (catalogueVariant.value) {
            0 => FicheA(key: ValueKey(r.id), r: r),
            1 => FicheB(key: ValueKey(r.id), r: r, sessions: sessions.cast()),
            2 => FicheC(key: ValueKey(r.id), r: r, sessions: sessions.cast()),
            _ => FicheD(key: ValueKey(r.id), r: r, sessions: sessions.cast()),
          };
        },
      ),
    );
  }
}

/// Barre flottante du prototype : variante + données, pour les pages /balades.
class CatalogueSwitcher extends StatelessWidget {
  const CatalogueSwitcher({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([catalogueVariant, demoData]),
    builder: (context, _) {
      final i = catalogueVariant.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => context.go('$path?variant=${_keys[i]}&donnees=${demoData.value ? 'reelles' : 'demo'}'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xff111827), borderRadius: BorderRadius.circular(99), border: Border.all(color: const Color(0xfff472b6), width: 2)),
              child: Text(
                demoData.value ? 'Données : démo (passées décalées de 16 sem.) ›' : 'Données : réelles (API) ›',
                style: GoogleFonts.robotoMono(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 6),
          PrototypeSwitcher(
            labels: _labels,
            current: i,
            caption: _pitches[i],
            onChanged: (n) => context.go('$path?variant=${_keys[n]}&donnees=${demoData.value ? 'demo' : 'reelles'}'),
          ),
        ],
      );
    },
  );
}
