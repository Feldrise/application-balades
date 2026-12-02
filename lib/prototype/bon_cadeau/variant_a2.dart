// PROTOTYPE — throwaway (branche proto/bon-cadeau).
// A2 · Page de vente resserrée : A, avec les recommandations.
// - Montants en formules « 20 € · une personne », « 40 € · un duo », « 70 € · une famille », « Autre montant ».
//   Les tarifs changent d'une balade à l'autre : la formule n'est jamais une promesse. Une ligne, calculée sur le vrai
//   programme (balades avec paiement en ligne), dit sur combien de balades elle suffit, et ce qui se passe sinon.
// - 40 € présélectionné : l'aperçu est complet dès l'arrivée.
// - Sur mobile, le formulaire vient juste après les atouts ; mode d'emploi, programme et FAQ ensuite. Un aperçu du bon
//   juste au-dessus du bouton. Sur desktop, l'ordre de A.
// - Solde : lien sous le bouton d'appel, bandeau en bas, pied de page, et la page /bon-cadeau/solde (adresse du PDF).
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/bon_cadeau/variant_a.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';

class Formula {
  const Formula(this.amount, this.who, this.detail, this.adults, this.children);
  final int amount, adults, children;
  final String who, detail;
}

const formulas = [Formula(20, 'une personne', '1 adulte', 1, 0), Formula(40, 'un duo', '2 adultes', 2, 0), Formula(70, 'une famille', '2 adultes et 2 enfants', 2, 2)];

/// Les balades où le bon peut servir : paiement en ligne, une seule fois par titre.
Future<List<Ramble>> payableRambles() async {
  final seen = <String>{};
  return [
    for (final r in await upcomingRambles())
      if (r.paymentEnabled && r.prices.isNotEmpty && seen.add(r.title)) r,
  ];
}

double _adult(Ramble r) => r.prices.map((p) => p.amount).reduce((a, b) => a > b ? a : b);
double _child(Ramble r) => r.prices.map((p) => p.amount).reduce((a, b) => a < b ? a : b);

/// Ce que dit la ligne sous les montants, calculé sur le programme.
String coverageText(List<Ramble> rambles, int amount) {
  if (rambles.isEmpty) return 'Les tarifs changent d\'une balade à l\'autre.';
  final adults = rambles.map(_adult).toList()..sort();
  final range = 'Les tarifs vont de ${euros(adults.first)} à ${euros(adults.last)} par adulte selon la balade';
  final f = formulas.where((f) => f.amount == amount).firstOrNull;
  if (f == null) {
    final median = adults[adults.length ~/ 2];
    final places = (amount / median).floor();
    final what = places == 0 ? 'une partie d\'une balade' : (places == 1 ? 'une place adulte' : '$places places adultes');
    return 'Avec ${euro(amount)}, de quoi offrir environ $what au tarif le plus courant (${euros(median)}). $range.';
  }
  final covered = rambles.where((r) => _adult(r) * f.adults + _child(r) * f.children <= amount).length;
  final share = covered == rambles.length ? 'sur toutes les balades au programme' : 'sur $covered des ${rambles.length} balades au programme';
  return 'Avec ${euro(amount)}, de quoi offrir ${f.who} (${f.detail}) $share. $range : si elle coûte plus, le reste se paie par carte ; si elle coûte moins, le solde reste sur le bon.';
}

class GiftA2 extends StatefulWidget {
  const GiftA2({super.key});
  @override
  State<GiftA2> createState() => _GiftA2State();
}

class _GiftA2State extends State<GiftA2> {
  final _form = GlobalKey(), _balance = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (draft.suggested == null && !draft.free) draft.suggested = 40;
  }

  void _goTo(GlobalKey k) => Scrollable.ensureVisible(k.currentContext!, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final gap = wide ? 112.0 : 64.0;
    Widget spaced(Widget child, {double? top}) => Padding(
      padding: EdgeInsets.only(top: top ?? gap),
      child: child,
    );
    final how = Grid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading(context, 'Mode d\'emploi, par nos guides', 'Comment ça marche ?'),
          SizedBox(height: wide ? 36 : 24),
          howItWorks(context),
        ],
      ),
    );
    final form = KeyedSubtree(key: _form, child: const _FormBandA2());
    final faq = Grid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 360, child: heading(context, 'Bon à savoir', 'Questions fréquentes')),
                const SizedBox(width: 64),
                const Expanded(child: FaqList()),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [heading(context, 'Bon à savoir', 'Questions fréquentes'), const SizedBox(height: 16), const FaqList()]),
    );
    return ListView(
      children: [
        giftHero(context, wide, onCompose: () => _goTo(_form), onBalance: () => _goTo(_balance)),
        spaced(Grid(child: perksRow(context)), top: wide ? 72 : 40),
        if (wide) ...[spaced(how), spaced(GiftProgramme()), spaced(form)] else ...[spaced(form, top: 48), spaced(how), spaced(GiftProgramme())],
        spaced(faq),
        spaced(KeyedSubtree(key: _balance, child: GiftBalanceBand())),
        const Padding(padding: EdgeInsets.only(top: 96), child: SiteFooter()),
      ],
    );
  }
}

Widget formulaChip(String amount, String label, bool on, VoidCallback onTap, double width) => tappable(
  AnimatedContainer(
    duration: const Duration(milliseconds: 120),
    width: width,
    height: 68,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: on ? Pdf.shadow : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: on ? Pdf.shadow : lineColor, width: 1.5),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          amount,
          style: c.uiFont(20, weight: FontWeight.w900, color: on ? Colors.white : ink),
        ),
        const SizedBox(height: 2),
        Text(label, style: c.bodyFont(13.5, color: on ? Colors.white : muted)),
      ],
    ),
  ),
  onTap,
);

class _FormBandA2 extends StatelessWidget {
  const _FormBandA2();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final form = ListenableBuilder(
      listenable: draft,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          groupLabel('Le montant'),
          LayoutBuilder(
            builder: (context, cons) {
              final cols = cons.maxWidth > 500 ? 4 : 2;
              final w = (cons.maxWidth - 10 * (cols - 1)) / cols;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final f in formulas) formulaChip(euro(f.amount), f.who, !draft.free && draft.suggested == f.amount, () => draft.pick(f.amount), w),
                  formulaChip('Autre', 'de 10 € à 300 €', draft.free, draft.pickFree, w),
                ],
              );
            },
          ),
          if (draft.free) ...[const SizedBox(height: 14), freeAmountField()],
          if (!draft.free && draft.amountError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(draft.amountError!, style: c.bodyFont(13, color: darkRed)),
            ),
          if (draft.amountValid)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FutureBuilder<List<Ramble>>(
                future: payableRambles(),
                builder: (context, s) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.info_outline, size: 18, color: Pdf.darkGreen),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s.hasData ? coverageText(s.data!, draft.amount!) : '…', style: c.bodyFont(14.5, color: muted)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 28),
          groupLabel('Sur le bon (facultatif)'),
          beneficiaryField(),
          const SizedBox(height: 6),
          messageField(),
          const SizedBox(height: 20),
          groupLabel('Vos coordonnées'),
          nameField(),
          const SizedBox(height: 14),
          emailField(),
          if (!wide) ...[const SizedBox(height: 28), Text('Votre bon, tel qu\'il sera imprimé', style: c.uiFont(14, color: muted)), const SizedBox(height: 10), liveVoucher()],
          const SizedBox(height: 28),
          Align(alignment: Alignment.centerLeft, child: cta(draft.amountValid ? 'Payer ${euro(draft.amount!)}' : 'Continuer vers le paiement', draft.submit)),
          const SizedBox(height: 10),
          Text('Paiement par carte. Le bon arrive par email dans les minutes qui suivent.', style: c.bodyFont(13.5, color: muted)),
        ],
      ),
    );
    return Container(
      color: cream,
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.only(top: 14), child: DashedLine()),
          Grid(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: wide ? 64 : 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading(context, 'Votre bon', 'Composez votre bon cadeau'),
                  const SizedBox(height: 28),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 580), child: form),
                        ),
                        const SizedBox(width: 64),
                        SizedBox(
                          width: 460,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Votre bon, tel qu\'il sera imprimé', style: c.uiFont(14, color: muted)),
                              const SizedBox(height: 12),
                              liveVoucher(),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    form,
                ],
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 14), child: DashedLine()),
        ],
      ),
    );
  }
}
