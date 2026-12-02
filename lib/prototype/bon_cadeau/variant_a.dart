// PROTOTYPE — throwaway (branche proto/bon-cadeau).
// A · Page de vente : une page longue qui raconte avant de vendre. Bandeau avec l'aperçu du bon, atouts, mode d'emploi
// du PDF avec les trois guides, quelques balades au programme, puis le formulaire dans un bandeau crème façon ticket,
// les questions fréquentes, et le solde en bas de page (« Vous avez reçu un bon ? »). Montants actuels : 20, 30, 50, 100.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _amounts = [20, 30, 50, 100];

class GiftA extends StatefulWidget {
  const GiftA({super.key});
  @override
  State<GiftA> createState() => _GiftAState();
}

class _GiftAState extends State<GiftA> {
  final _form = GlobalKey(), _balance = GlobalKey();

  void _goTo(GlobalKey k) => Scrollable.ensureVisible(k.currentContext!, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final gap = wide ? 112.0 : 64.0;
    return ListView(
      children: [
        giftHero(context, wide, onCompose: () => _goTo(_form), onBalance: () => _goTo(_balance)),
        Padding(
          padding: EdgeInsets.only(top: wide ? 72 : 48),
          child: Grid(child: perksRow(context)),
        ),
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: Grid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading(context, 'Mode d\'emploi, par nos guides', 'Comment ça marche ?'),
                SizedBox(height: wide ? 36 : 24),
                howItWorks(context),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: GiftProgramme(),
        ),
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: KeyedSubtree(key: _form, child: const _FormBand()),
        ),
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: Grid(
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
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: KeyedSubtree(key: _balance, child: GiftBalanceBand()),
        ),
        const Padding(padding: EdgeInsets.only(top: 96), child: SiteFooter()),
      ],
    );
  }
}

Widget giftHero(BuildContext context, bool wide, {required VoidCallback onCompose, required VoidCallback onBalance, String ctaLabel = 'Composer mon bon'}) {
  final title = Text.rich(
    TextSpan(
      style: c.titleFont(wide ? 46 : 30, weight: FontWeight.w900),
      children: [
        TextSpan(text: wide ? 'Offrez une balade nature,\nils choisiront ' : 'Offrez une balade nature, ils choisiront '),
        highlighted('la date', c.titleFont(wide ? 46 : 30, weight: FontWeight.w900)),
      ],
    ),
  );
  final text = Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline('Bon cadeau'),
      const SizedBox(height: 12),
      title,
      const SizedBox(height: 14),
      Text('Un bon du montant de votre choix, valable 12 mois sur toutes les balades avec paiement en ligne, quel que soit le guide.', style: c.bodyFont(wide ? 18 : 16, color: muted)),
      const SizedBox(height: 26),
      Wrap(
        spacing: 18,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          cta(ctaLabel, onCompose, icon: Icons.card_giftcard),
          arrowLink('J\'ai reçu un bon', onBalance),
        ],
      ),
    ],
  );
  final preview = Transform.rotate(angle: -0.035, child: liveVoucher());
  if (wide) {
    return Grid(
      child: Padding(
        padding: const EdgeInsets.only(top: 56),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 5, child: text),
            const SizedBox(width: 56),
            Expanded(
              flex: 6,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 30, bottom: 90, left: 70), child: preview),
                  Positioned(left: -40, bottom: -30, child: c.illustration(2, height: 190)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  return Grid(
    child: Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: 32),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(padding: const EdgeInsets.only(bottom: 70), child: preview),
              Positioned(right: -4, bottom: -10, child: c.illustration(2, height: 120)),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Ce que le bon permet de vivre : trois balades au programme, sans cartes.
class GiftProgramme extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Grid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading(context, 'Ce qu\'ils pourront vivre', 'Quelques balades au programme', trailing: arrowLink('Tout le programme', () => context.go('/balades'))),
          const SizedBox(height: 24),
          Loaded<List<Ramble>>(
            future: upcomingRambles(),
            builder: (context, all) {
              final seen = <String>{};
              final list = [
                for (final r in all)
                  if (seen.add(r.title)) r,
              ].take(3).toList();
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, r) in list.indexed) ...[if (i > 0) const SizedBox(width: 28), Expanded(child: _item(context, r, true))],
                  ],
                );
              }
              return Column(children: [for (final r in list) _item(context, r, false)]);
            },
          ),
          if (!wide) ...[const SizedBox(height: 12), arrowLink('Tout le programme', () => context.go('/balades'))],
        ],
      ),
    );
  }

  Widget _item(BuildContext context, Ramble r, bool wide) => tappable(
    wide
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: cover(r, radius: BorderRadius.circular(16)),
              ),
              const SizedBox(height: 12),
              Text(r.title, style: c.titleFont(19)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(areaOf(r), style: c.bodyFont(14.5, color: muted)),
                  const Text('  ·  '),
                  priceFrom(r, size: 16),
                ],
              ),
            ],
          )
        : Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: lineColor)),
            ),
            child: Row(
              children: [
                SizedBox(width: 104, height: 72, child: cover(r, radius: BorderRadius.circular(12))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: c.titleFont(16.5)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(areaOf(r), style: c.bodyFont(14, color: muted)),
                          const Text('  ·  '),
                          priceFrom(r, size: 15),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    () => context.go('/balades/${r.id}'),
  );
}

/// Le formulaire, dans un bandeau crème bordé de pointillés comme un ticket.
class _FormBand extends StatelessWidget {
  const _FormBand();

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final form = ListenableBuilder(
      listenable: draft,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          groupLabel('Le montant'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final a in _amounts) amountChip(euro(a), !draft.free && draft.suggested == a, () => draft.pick(a)), amountChip('Autre montant', draft.free, draft.pickFree, fontSize: 16)],
          ),
          if (draft.free) ...[const SizedBox(height: 14), freeAmountField()],
          if (!draft.free && draft.amountError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(draft.amountError!, style: c.bodyFont(13, color: darkRed)),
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
          const SizedBox(height: 28),
          Align(alignment: Alignment.centerLeft, child: cta('Continuer vers le paiement', draft.submit)),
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
                          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: form),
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

/// « Vous avez reçu un bon ? » : la consultation du solde, en bas de la page de vente.
class GiftBalanceBand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        overline('Vous avez reçu un bon ?'),
        const SizedBox(height: 8),
        Text('Consultez son solde', style: c.titleFont(wide ? 34 : 25)),
        const SizedBox(height: 10),
        Text('Le code est inscrit sur le bon. Le solde se garde d\'une balade à l\'autre, jusqu\'à la fin de validité.', style: c.bodyFont(15.5, color: muted)),
      ],
    );
    return Grid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                c.illustration(0, height: 210),
                const SizedBox(width: 32),
                Expanded(child: text),
                const SizedBox(width: 48),
                const SizedBox(width: 480, child: BalanceLookup()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: text),
                    c.illustration(0, height: 120),
                  ],
                ),
                const SizedBox(height: 18),
                const BalanceLookup(),
              ],
            ),
    );
  }
}
