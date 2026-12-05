import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _basket = 'assets/illustrations/femme-panier.webp';
const _binoculars = 'assets/illustrations/homme-jumelles.webp';
const _creator = 'assets/illustrations/creatrice.webp';

/// The banner of the gift voucher page: « Offrez une balade nature, ils choisiront la date », « Composer mon bon »
/// down to the form and « J'ai reçu un bon » down to the balance, beside a sample voucher, askew, with the woman with
/// the basket.
class GiftHero extends StatelessWidget {
  const GiftHero({super.key, required this.onCompose, required this.onBalance});

  final VoidCallback onCompose;
  final VoidCallback onBalance;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final style = text.displayLarge?.copyWith(fontSize: wide ? 46 : 30);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Bon cadeau'),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Offrez une balade nature, ils choisiront '),
              highlighted('la date', style),
            ],
          ),
          style: style,
        ),
        const SizedBox(height: 14),
        Text(
          'Un bon du montant de votre choix, valable 12 mois sur toutes les balades avec paiement en ligne, quel que soit le guide.',
          style: text.bodyLarge?.copyWith(fontSize: wide ? 18 : 16, color: Charte.muted),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 18,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CallToActionButton(label: 'Composer mon bon', icon: Icons.card_giftcard, onPressed: onCompose),
            ArrowLink(label: 'J\'ai reçu un bon', onTap: onBalance),
          ],
        ),
      ],
    );
    final sample = Transform.rotate(
      angle: -0.035,
      child: const VoucherPreview(amount: 40, fromLine: 'Pour Camille, de la part de Jules', message: 'Pour de belles balades nature !'),
    );

    if (wide) {
      return PublicGrid(
        child: Padding(
          padding: const EdgeInsets.only(top: 56),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: words),
              const SizedBox(width: 56),
              Expanded(
                flex: 6,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Left of the ticket, the basket (141 px wide at -40) never covers it
                    Padding(padding: const EdgeInsets.only(top: 30, bottom: 90, left: 115), child: sample),
                    Positioned(left: -40, bottom: -30, child: ExcludeSemantics(child: Image.asset(_basket, height: 190))),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return PublicGrid(
      child: Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            words,
            const SizedBox(height: 32),
            sample,
            // Below the ticket, the basket never covers it nor its « À OFFRIR »
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: ExcludeSemantics(child: Image.asset(_basket, height: 110)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The perks of the voucher on one line (in a column on a phone).
class GiftPerks extends StatelessWidget {
  const GiftPerks({super.key});

  static const _perks = [
    (Icons.euro, 'Le montant de votre choix', 'De 10\u00a0€ à 300\u00a0€.'),
    (Icons.event_available, 'Valable 12 mois', 'Sur toutes les balades avec paiement en ligne, quel que soit le guide.'),
    (Icons.picture_as_pdf_outlined, 'Reçu tout de suite', 'Par email, avec le code et un PDF à imprimer.'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final items = [
      for (final (icon, title, detail) in _perks)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Charte.iconGreen, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(detail, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
    ];
    return PublicGrid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, item) in items.indexed) ...[if (i > 0) const SizedBox(width: 32), Expanded(child: item)],
              ],
            )
          : Column(
              children: [
                for (final (i, item) in items.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 16),
                    child: item,
                  ),
              ],
            ),
    );
  }
}

/// « Mode d'emploi, par nos guides »: the three steps of the PDF, each with its character and its green, cyan or red
/// disc, the only colours of the PDF outside the charter.
class GiftHowItWorks extends StatelessWidget {
  const GiftHowItWorks({super.key});

  static const _steps = [
    (_binoculars, Charte.accentTop, 'Choisissez une balade', 'Avec paiement en ligne sur balades.baladeecologique.com, et réservez.'),
    (_creator, pdfCyan, 'Saisissez le code', 'Au moment de payer, une fois votre réservation confirmée.'),
    (_basket, Charte.giftRed, 'Gardez le solde', 'Le bon paie tout ou partie de la réservation, son solde sert pour une prochaine balade.'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    Widget number(int n, Color color, double size) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        '$n',
        style: TextStyle(fontFamily: Charte.lato, fontSize: size * 0.5, fontWeight: FontWeight.w900, color: Colors.white),
      ),
    );

    final steps = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, (art, color, title, detail)) in _steps.indexed) ...[
                if (i > 0) const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(height: 200, child: ExcludeSemantics(child: Image.asset(art, height: 200))),
                      const SizedBox(height: 14),
                      number(i + 1, color, 34),
                      const SizedBox(height: 10),
                      Text(title, textAlign: TextAlign.center, style: text.titleLarge?.copyWith(fontSize: 19)),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: Charte.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          )
        : Column(
            children: [
              for (final (i, (art, color, title, detail)) in _steps.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                  child: Row(
                    children: [
                      SizedBox(width: 96, child: ExcludeSemantics(child: Image.asset(art, height: 120))),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                number(i + 1, color, 24),
                                const SizedBox(width: 8),
                                Flexible(child: Text(title, style: text.titleLarge?.copyWith(fontSize: 17.5))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(detail, style: text.bodyMedium?.copyWith(color: Charte.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );

    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(overline: 'Mode d\'emploi, par nos guides', title: 'Comment ça marche ?'),
          SizedBox(height: wide ? 36 : 24),
          steps,
        ],
      ),
    );
  }
}

/// « Quelques balades au programme »: three distinct balades with online payment, and « Tout le programme ».
class GiftProgramme extends StatelessWidget {
  const GiftProgramme({super.key, required this.payable});

  /// The balades a voucher pays, a single time per title; null while loading or when the loading failed.
  final List<Ramble>? payable;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final all = ArrowLink(label: 'Tout le programme', onTap: () => context.go('/balades'));
    final shown = (payable ?? const <Ramble>[]).take(3).toList();
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(overline: 'Ce qu\'ils pourront vivre', title: 'Quelques balades au programme', trailing: all),
          const SizedBox(height: 24),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 28),
                  Expanded(child: i < shown.length ? _ProgrammeItem(ramble: shown[i], wide: true) : const SizedBox.shrink()),
                ],
              ],
            )
          else ...[
            for (final ramble in shown) _ProgrammeItem(ramble: ramble, wide: false),
            const SizedBox(height: 12),
            all,
          ],
        ],
      ),
    );
  }
}

class _ProgrammeItem extends StatelessWidget {
  const _ProgrammeItem({required this.ramble, required this.wide});

  final Ramble ramble;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final from = ramble.fromPrice;
    final facts = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: ramble.zoneLabel ?? ramble.location ?? ''),
          if (from != null) ...[
            const TextSpan(text: '  ·  dès '),
            TextSpan(
              text: euros(from),
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen),
            ),
          ],
        ],
      ),
      style: text.bodySmall,
    );
    return FocusRing(
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.go('/balades/${ramble.id}'),
        borderRadius: BorderRadius.circular(16),
        child: wide
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(16)),
                  ),
                  const SizedBox(height: 12),
                  Text(ramble.title, style: text.titleLarge?.copyWith(fontSize: 19)),
                  const SizedBox(height: 4),
                  facts,
                ],
              )
            : Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Charte.line)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 72,
                      child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(12)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ramble.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleLarge?.copyWith(fontSize: 16.5)),
                          const SizedBox(height: 4),
                          facts,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The frequently asked questions, in an accordion.
class GiftFaq extends StatefulWidget {
  const GiftFaq({super.key});

  static const _questions = [
    ('Combien de temps est-il valable ?', '12 mois à partir de l\'achat. La date est écrite sur le bon.'),
    (
      'Sur quelles balades ?',
      'Toutes les balades avec paiement en ligne, quel que soit le guide. C\'est indiqué dans l\'encart de réservation de chaque balade.',
    ),
    ('Et si la balade coûte moins cher que le bon ?', 'Le solde reste sur le bon, pour une prochaine balade. On peut le consulter à tout moment avec le code.'),
    ('Et si elle coûte plus cher ?', 'Le bon paie une partie de la réservation, le reste se paie par carte.'),
    ('Comment le bon arrive-t-il ?', 'Par email, dans les minutes qui suivent le paiement : le code, et un PDF à imprimer ou à transférer.'),
    ('Peut-on se le faire rembourser ?', 'Non, un bon cadeau n\'est jamais remboursé.'),
  ];

  @override
  State<GiftFaq> createState() => _GiftFaqState();
}

class _GiftFaqState extends State<GiftFaq> {
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    const heading = SectionHeading(overline: 'Bon à savoir', title: 'Questions fréquentes');
    final list = Column(
      children: [
        for (final (i, (question, answer)) in GiftFaq._questions.indexed)
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Charte.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  expanded: _open.contains(i),
                  child: FocusRing(
                    child: InkWell(
                      onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(question, style: text.titleMedium?.copyWith(fontSize: 16.5, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 12),
                            Icon(_open.contains(i) ? Icons.remove : Icons.add, color: Charte.shadowGreen),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_open.contains(i))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16, right: 32),
                    child: Text(answer, style: text.bodyMedium?.copyWith(color: Charte.muted)),
                  ),
              ],
            ),
          ),
      ],
    );
    return PublicGrid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 360, child: heading),
                const SizedBox(width: 64),
                Expanded(child: list),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [heading, const SizedBox(height: 16), list]),
    );
  }
}
