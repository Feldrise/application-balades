// PROTOTYPE — throwaway (branche proto/bon-cadeau).
// C · Offrir une balade : on n'achète pas un montant, on offre une sortie. Un court bandeau avec la créatrice, puis un
// assistant en trois étapes, une question à la fois : 1. Pour qui ? (une personne, un duo, une famille, ou un montant
// libre, chiffrés au tarif le plus courant), 2. Votre mot (aperçu du bon en direct), 3. Vos coordonnées. Le solde est un
// lien discret en haut à droite. Le mode d'emploi du PDF vient sous l'assistant.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Les formules, au tarif le plus courant des balades (20 € l'adulte, 15 € l'enfant).
const _options = [(0, 20, 'Une personne', 'Une balade adulte'), (1, 40, 'Un duo', 'Deux adultes, pour la partager'), (2, 70, 'Une famille', 'Deux adultes et deux enfants')];

class GiftC extends StatefulWidget {
  const GiftC({super.key});
  @override
  State<GiftC> createState() => _GiftCState();
}

class _GiftCState extends State<GiftC> {
  int _step = 0;

  bool _canLeave(int step) {
    if (step == 0) {
      draft.submitted = true;
      final ok = draft.amountValid;
      draft.update(() => draft.submitted = ok ? false : true);
      return ok;
    }
    return true;
  }

  void _next() {
    if (!_canLeave(_step)) return;
    if (_step < 2) {
      setState(() => _step++);
    } else {
      draft.submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return ListView(
      padding: EdgeInsets.only(top: wide ? 40 : 20),
      children: [
        Grid(child: _hero(context, wide)),
        SizedBox(height: wide ? 36 : 20),
        Grid(
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: _wizard(context, wide)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 104 : 64),
          child: Grid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading(context, 'Mode d\'emploi, par nos guides', 'Et pour l\'utiliser ?'),
                SizedBox(height: wide ? 36 : 24),
                howItWorks(context),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: wide ? 96 : 56),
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
        const Padding(padding: EdgeInsets.only(top: 96), child: SiteFooter()),
      ],
    );
  }

  Widget _hero(BuildContext context, bool wide) {
    final balanceLink = arrowLink('Vous avez reçu un bon ? Son solde', () => context.go('/bon-cadeau/solde?variant=C'));
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        overline('Bon cadeau'),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            style: c.titleFont(wide ? 44 : 30, weight: FontWeight.w900),
            children: [
              const TextSpan(text: 'Offrez une '),
              highlighted('balade', c.titleFont(wide ? 44 : 30, weight: FontWeight.w900)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text('Ils choisiront la balade, la date et le guide. Valable 12 mois.', style: c.bodyFont(wide ? 18 : 16, color: muted)),
      ],
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: text),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [balanceLink, const SizedBox(height: 8), c.illustration(1, height: 150)]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: text),
            c.illustration(1, height: 120),
          ],
        ),
        const SizedBox(height: 10),
        balanceLink,
      ],
    );
  }

  Widget _wizard(BuildContext context, bool wide) {
    const titles = ['Pour qui ?', 'Votre mot', 'Vos coordonnées'];
    final progress = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: tappable(
                  Container(
                    height: 6,
                    decoration: BoxDecoration(color: i <= _step ? Pdf.shadow : lineColor, borderRadius: BorderRadius.circular(3)),
                  ),
                  () => i < _step ? setState(() => _step = i) : null,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'ÉTAPE ${_step + 1} SUR 3',
          style: c.uiFont(12, weight: FontWeight.w800, color: Pdf.shadow, spacing: 1.4),
        ),
        const SizedBox(height: 6),
        Text(titles[_step], style: c.titleFont(wide ? 30 : 24, weight: FontWeight.w900)),
      ],
    );
    final body = switch (_step) {
      0 => _who(context),
      1 => _words(context, wide),
      _ => _contact(context),
    };
    final nav = Row(
      children: [
        if (_step > 0)
          tappable(
            Row(
              children: [
                const Icon(Icons.arrow_back, size: 18, color: Pdf.shadow),
                const SizedBox(width: 6),
                Text('Retour', style: c.uiFont(15, color: Pdf.shadow)),
              ],
            ),
            () => setState(() => _step--),
          ),
        const Spacer(),
        if (_step < 2) greenButton('Suivant', _next, icon: Icons.arrow_forward) else cta('Continuer vers le paiement', _next),
      ],
    );
    return Container(
      padding: EdgeInsets.all(wide ? 40 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [progress, const SizedBox(height: 24), body, const SizedBox(height: 28), nav]),
    );
  }

  Widget _who(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (art, amount, title, sub) in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _option(art: art, amount: amount, title: title, sub: sub, on: !draft.free && draft.suggested == amount, onTap: () => draft.pick(amount)),
          ),
        _option(art: null, amount: null, title: 'Le montant de votre choix', sub: 'De 10 € à 300 €', on: draft.free, onTap: draft.pickFree),
        if (draft.free) ...[const SizedBox(height: 14), freeAmountField()],
        if (!draft.free && draft.amountError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(draft.amountError!, style: c.bodyFont(13, color: darkRed)),
          ),
        const SizedBox(height: 14),
        Text(
          'Chiffré au tarif le plus courant : 20 € l\'adulte, 15 € l\'enfant. Le tarif varie selon la balade ; s\'il reste un solde, il sert pour une prochaine fois.',
          style: c.bodyFont(13.5, color: muted),
        ),
      ],
    ),
  );

  Widget _option({required int? art, required int? amount, required String title, required String sub, required bool on, required VoidCallback onTap}) => tappable(
    AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
      decoration: BoxDecoration(
        color: on ? lightGreen : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: on ? Pdf.shadow : lineColor, width: on ? 2 : 1.5),
      ),
      child: Row(
        children: [
          SizedBox(width: 60, height: 64, child: art == null ? const Icon(Icons.edit_outlined, color: Pdf.darkGreen, size: 28) : c.illustration(art, height: 64)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: c.titleFont(18)),
                const SizedBox(height: 2),
                Text(sub, style: c.bodyFont(14.5, color: muted)),
              ],
            ),
          ),
          if (amount != null) oval(euro(amount), width: 84),
        ],
      ),
    ),
    onTap,
  );

  Widget _words(BuildContext context, bool wide) {
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Facultatif : le nom et le message sont imprimés sur le bon.', style: c.bodyFont(15, color: muted)),
        const SizedBox(height: 16),
        beneficiaryField(),
        const SizedBox(height: 6),
        messageField(label: 'Un petit mot'),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fields,
        const SizedBox(height: 16),
        Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: liveVoucher()),
        ),
      ],
    );
  }

  Widget _contact(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              oval(euro(draft.amount ?? 0), width: 76),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  draft.beneficiary.trim().isEmpty
                      ? 'Un bon cadeau de ${euro(draft.amount ?? 0)}, valable 12 mois'
                      : 'Un bon cadeau de ${euro(draft.amount ?? 0)} pour ${draft.beneficiary.trim()}, valable 12 mois',
                  style: c.bodyFont(15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        nameField(),
        const SizedBox(height: 14),
        emailField(),
      ],
    ),
  );
}
