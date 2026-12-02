// PROTOTYPE — throwaway (branche proto/bon-cadeau).
// B · Atelier du bon : la page est le formulaire. Un onglet en haut, « Offrir un bon » / « J'ai reçu un bon » (le solde
// devient l'autre face de la même page). Sur desktop, le bon s'affiche en grand à gauche, sur une table crème, et se met
// à jour à chaque frappe ; le formulaire est à droite. Montant au curseur (10 à 300 €), avec des raccourcis et
// l'équivalent en balades. Sur mobile, l'aperçu en haut, et une barre fixe « Bon de 40 € · Continuer ».
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _shortcuts = [20, 40, 60, 100];

/// L'équivalent en balades, au tarif le plus courant (20 € l'adulte, 15 € l'enfant).
String equivalent(int a) {
  if (a < 15) return 'Une partie d\'une balade';
  if (a < 20) return 'Une balade enfant';
  if (a < 35) return 'Une balade adulte';
  if (a < 40) return 'Un adulte et un enfant';
  if (a < 50) return 'Deux adultes';
  if (a < 70) return 'Un parent et deux enfants, ou deux balades';
  if (a < 100) return 'Une famille de quatre';
  return 'Plusieurs balades, toute l\'année';
}

/// L'onglet du haut : bon à offrir ou solde d'un bon reçu.
Widget giftTabs(BuildContext context, {required bool balance}) {
  Widget tab(String label, IconData icon, bool on, String route) => Expanded(
    child: tappable(
      AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: on ? const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 8, offset: Offset(0, 2))] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: on ? Pdf.shadow : muted),
            const SizedBox(width: 8),
            Text(
              label,
              style: c.uiFont(15, weight: FontWeight.w800, color: on ? Pdf.shadow : muted),
            ),
          ],
        ),
      ),
      () => context.go('$route?variant=B'),
    ),
  );
  return Container(
    constraints: const BoxConstraints(maxWidth: 460),
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: const Color(0xffe6ece6), borderRadius: BorderRadius.circular(14)),
    child: Row(children: [tab('Offrir un bon', Icons.card_giftcard, !balance, '/bon-cadeau'), tab('J\'ai reçu un bon', Icons.search, balance, '/bon-cadeau/solde')]),
  );
}

Widget giftHeaderB(BuildContext context, {required bool balance}) {
  final wide = isWide(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline('Bon cadeau'),
      const SizedBox(height: 8),
      Text(balance ? 'Le solde de votre bon' : 'Offrez une balade, ils choisiront la date', style: c.titleFont(wide ? 40 : 27, weight: FontWeight.w900)),
      const SizedBox(height: 18),
      giftTabs(context, balance: balance),
    ],
  );
}

class GiftB extends StatelessWidget {
  const GiftB({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final page = ListView(
      padding: EdgeInsets.only(top: wide ? 48 : 24, bottom: wide ? 0 : 80),
      children: [
        Grid(child: giftHeaderB(context, balance: false)),
        SizedBox(height: wide ? 36 : 24),
        if (wide) Grid(child: _desktop(context)) else _mobile(context),
        Padding(
          padding: EdgeInsets.only(top: wide ? 104 : 64),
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
    if (wide) return page;
    return Stack(
      children: [
        page,
        const Positioned(left: 0, right: 0, bottom: 0, child: _StickyBar()),
      ],
    );
  }

  Widget _desktop(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.fromLTRB(40, 44, 40, 36),
          decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Transform.rotate(angle: -0.02, child: liveVoucher(fallback: 40))),
              const SizedBox(height: 18),
              Center(
                child: Text('Votre bon, tel qu\'il arrive par email, en PDF à imprimer', style: c.bodyFont(14, color: muted)),
              ),
              const SizedBox(height: 36),
              Text('Et ensuite ?', style: c.titleFont(19)),
              const SizedBox(height: 14),
              howItWorks(context, compact: true),
            ],
          ),
        ),
      ),
      const SizedBox(width: 48),
      const SizedBox(width: 440, child: _Form()),
    ],
  );

  Widget _mobile(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        color: cream,
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
        child: Column(
          children: [
            liveVoucher(fallback: 40),
            const SizedBox(height: 10),
            Text('Votre bon, tel qu\'il arrive en PDF', style: c.bodyFont(13, color: muted)),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const Grid(child: _Form()),
      const SizedBox(height: 48),
      Grid(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Et ensuite ?', style: c.titleFont(19)),
            const SizedBox(height: 14),
            howItWorks(context, compact: true),
          ],
        ),
      ),
    ],
  );
}

class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final a = draft.amountValid ? draft.amount! : (draft.suggested ?? 40);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: groupLabel('Le montant')),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  euro(a),
                  style: c.titleFont(30, weight: FontWeight.w900, color: Pdf.shadow),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Pdf.shadow,
              inactiveTrackColor: lineColor,
              thumbColor: Pdf.yellow,
              overlayColor: Pdf.yellow.withValues(alpha: 0.2),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13),
            ),
            child: Slider(
              value: a.clamp(minAmount, maxAmount).toDouble(),
              min: minAmount.toDouble(),
              max: maxAmount.toDouble(),
              divisions: (maxAmount - minAmount) ~/ 5,
              onChanged: (v) => draft.pick(v.round()),
            ),
          ),
          Text(
            equivalent(a),
            style: c.bodyFont(15, color: muted, style: FontStyle.italic),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, s) in _shortcuts.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: amountChip(euro(s), draft.suggested == s, () => draft.pick(s), height: 44, fontSize: 16, padding: 4)),
              ],
            ],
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
          if (isWide(context)) ...[
            const SizedBox(height: 28),
            Align(
              alignment: Alignment.centerLeft,
              child: cta('Offrir ${euro(a)} · Payer', () => _submit(a), icon: Icons.card_giftcard),
            ),
            const SizedBox(height: 10),
            Text('Paiement par carte. Le bon arrive par email dans la minute.', style: c.bodyFont(13.5, color: muted)),
          ],
        ],
      );
    },
  );
}

/// Le curseur choisit toujours un montant : on le fixe avant de valider.
void _submit(int a) {
  if (draft.suggested == null) draft.suggested = a;
  draft.submit();
}

class _StickyBar extends StatelessWidget {
  const _StickyBar();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final a = draft.amountValid ? draft.amount! : (draft.suggested ?? 40);
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x260b2a10), blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bon de ${euro(a)}', style: c.titleFont(18, weight: FontWeight.w900)),
                  Text(
                    draft.beneficiary.trim().isEmpty ? 'valable 12 mois' : 'pour ${draft.beneficiary.trim()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: c.bodyFont(13, color: muted),
                  ),
                ],
              ),
            ),
            cta('Continuer', () => _submit(a)),
          ],
        ),
      );
    },
  );
}
