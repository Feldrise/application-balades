// PROTOTYPE — throwaway (branche proto/bon-cadeau).
// Trois variantes de la page bon cadeau `/bon-cadeau` et de son solde `/bon-cadeau/solde`, à choisir avec ?variant=A|A2|B|C
// ou la barre flottante (← →). Rien n'est envoyé à l'API : paiement et solde sont factices.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/bon_cadeau/variant_a.dart';
import 'package:balade/prototype/bon_cadeau/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/variant_b.dart';
import 'package:balade/prototype/bon_cadeau/variant_c.dart';
import 'package:balade/prototype/charte/prototype_switcher.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _keys = ['A', 'A2', 'B', 'C'];
const _labels = ['A · Page de vente', 'A2 · Page de vente resserrée', 'B · Atelier du bon', 'C · Offrir une balade'];
const _pitches = [
  'Page longue qui raconte : bon en aperçu, atouts, mode d\'emploi du PDF, balades au programme, puis le formulaire (20/30/50/100 €), FAQ, solde en bas.',
  'A avec les recommandations : formules (une personne 20 €, un duo 40 €, une famille 70 €) chiffrées sur le vrai programme, 40 € présélectionné, formulaire tout de suite sur mobile, aperçu au-dessus du bouton.',
  'La page est le formulaire : bon en grand qui se met à jour, montant au curseur avec son équivalent en balades. Onglet « J\'ai reçu un bon » en haut.',
  'Assistant en 3 étapes : pour qui (une personne 20 €, un duo 40 €, une famille 70 €, ou libre), votre mot, vos coordonnées. Solde en lien discret.',
];

final giftVariant = ValueNotifier<int>(1);

void _sync(GoRouterState state) {
  final v = _keys.indexOf(state.uri.queryParameters['variant'] ?? '');
  if (v >= 0 && v != giftVariant.value) WidgetsBinding.instance.addPostFrameCallback((_) => giftVariant.value = v);
}

class ProtoBonCadeau extends StatelessWidget {
  const ProtoBonCadeau({super.key, required this.state});
  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    _sync(state);
    return ListenableBuilder(
      listenable: Listenable.merge([giftVariant, draft]),
      builder: (context, _) {
        if (draft.stage != GiftStage.form) return const CheckoutView();
        return switch (giftVariant.value) {
          0 => const GiftA(),
          1 => const GiftA2(),
          2 => const GiftB(),
          _ => const GiftC(),
        };
      },
    );
  }
}

class ProtoSolde extends StatelessWidget {
  const ProtoSolde({super.key, required this.state});
  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    _sync(state);
    return ValueListenableBuilder<int>(
      valueListenable: giftVariant,
      builder: (context, v, _) {
        final wide = isWide(context);
        final intro = Text('Saisissez le code inscrit sur le bon : vous verrez ce qu\'il reste à utiliser, et jusqu\'à quand.', style: c.bodyFont(wide ? 17 : 15.5, color: muted));
        final content = v == 2
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  giftHeaderB(context, balance: true),
                  const SizedBox(height: 28),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [intro, const SizedBox(height: 20), const BalanceLookup()]),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        overline('Bon cadeau'),
                        const SizedBox(height: 8),
                        Text('Le solde de votre bon', style: c.titleFont(wide ? 40 : 27, weight: FontWeight.w900)),
                        const SizedBox(height: 12),
                        intro,
                        const SizedBox(height: 24),
                        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: const BalanceLookup()),
                        const SizedBox(height: 28),
                        arrowLink('Offrir un bon cadeau', () => context.go('/bon-cadeau?variant=${_keys[v]}')),
                      ],
                    ),
                  ),
                  if (wide) ...[const SizedBox(width: 48), Padding(padding: const EdgeInsets.only(top: 40), child: c.illustration(0, height: 280))],
                ],
              );
        return ListView(
          padding: EdgeInsets.only(top: wide ? 48 : 24),
          children: [
            Grid(child: content),
            const Padding(padding: EdgeInsets.only(top: 120), child: SiteFooter()),
          ],
        );
      },
    );
  }
}

/// Barre flottante du prototype, pour les pages /bon-cadeau.
class GiftSwitcher extends StatelessWidget {
  const GiftSwitcher({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([giftVariant, draft]),
    builder: (context, _) => Padding(
      padding: EdgeInsets.only(bottom: giftHasStickyBar(context, path) ? 78 : 0),
      child: PrototypeSwitcher(
        labels: _labels,
        current: giftVariant.value,
        caption: _pitches[giftVariant.value],
        onChanged: (n) {
          draft.reset();
          context.go('$path?variant=${_keys[n]}');
        },
      ),
    ),
  );
}

/// La barre fixe de B sur mobile : le sélecteur remonte au-dessus.
bool giftHasStickyBar(BuildContext context, String path) => path == '/bon-cadeau' && giftVariant.value == 2 && !isWide(context) && draft.stage == GiftStage.form;
