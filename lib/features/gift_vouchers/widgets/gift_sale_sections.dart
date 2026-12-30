import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Lays [children] side by side on desktop, one under the other on a phone.
class GiftColumns extends StatelessWidget {
  const GiftColumns({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PublicLayout.isWide(context)
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(width: Valeurs.espace32), Expanded(child: child)],
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: Valeurs.espace24), child],
          ],
        );
}

/// The perks of the voucher side by side (in a column on a phone).
class GiftPerks extends StatelessWidget {
  const GiftPerks({super.key});

  static const _perks = [
    (LucideIcons.euro, 'Le montant de votre choix', 'De 10\u00a0€ à 300\u00a0€.'),
    (LucideIcons.calendarDays, 'Valable 12 mois', 'Sur toutes les balades avec paiement en ligne, quel que soit le guide.'),
    (LucideIcons.mail, 'Reçu tout de suite', 'Par email, avec le code et un PDF à imprimer.'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GiftColumns(
      children: [
        for (final (icon, title, detail) in _perks)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(width: Valeurs.espace8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    CleanBreaks(child: Text(detail, style: text.bodyLarge)),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// « Comment ça marche ? »: the three steps of the directions of the PDF, each with the character it has there.
class GiftHowItWorks extends StatelessWidget {
  const GiftHowItWorks({super.key});

  static const _steps = [
    ('homme-jumelles', 'Choisissez une balade', 'Avec paiement en ligne sur balades.baladeecologique.com, et réservez.'),
    ('creatrice', 'Saisissez le code', 'Au moment de payer, une fois votre réservation confirmée.'),
    ('femme-panier', 'Gardez le solde', 'Le bon paie tout ou partie de la réservation, son solde sert pour une prochaine balade.'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Comment ça marche ?'),
          const SizedBox(height: Valeurs.espace24),
          GiftColumns(
            children: [
              for (final (i, (art, title, detail)) in _steps.indexed)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(child: Image.asset('assets/illustrations/$art.webp', height: 160)),
                    const SizedBox(height: Valeurs.espace12),
                    Text('${i + 1}. $title', style: text.titleLarge),
                    const SizedBox(height: Valeurs.espace4),
                    CleanBreaks(child: Text(detail, style: text.bodyLarge)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// « Quelques balades au programme »: three distinct balades with online payment, and « Tout le programme ».
class GiftProgramme extends StatelessWidget {
  const GiftProgramme({super.key, required this.payable});

  /// The balades a voucher pays, a single time per title.
  final List<Ramble> payable;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeading(
        title: 'Quelques balades au programme',
        trailing: UnderlinedLink(label: 'Tout le programme', onTap: () => context.go('/balades')),
      ),
      const SizedBox(height: Valeurs.espace16),
      Landscapes(
        rambles: [
          for (final ramble in payable.take(3)) (sessions: [ramble], otherDates: const []),
        ],
      ),
    ],
  );
}

/// The frequently asked questions, each opening its answer.
class GiftFaq extends StatefulWidget {
  const GiftFaq({super.key});

  static const _questions = [
    ('Combien de temps est-il valable ?', '12 mois à partir de l\'achat. La date est écrite sur le bon.'),
    (
      'Quand les balades sont-elles annoncées ?',
      'Au fil de l\'année, au moins un mois avant leur date. Le bon est valable 12 mois : il couvre une saison entière.',
    ),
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
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeading(title: 'Questions fréquentes'),
        const SizedBox(height: Valeurs.espace16),
        PublicBlock(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (question, answer)) in GiftFaq._questions.indexed) ...[
                if (i > 0) const Divider(height: 1),
                Semantics(
                  button: true,
                  expanded: _open.contains(i),
                  child: FocusRing(
                    borderRadius: BorderRadius.circular(Valeurs.coinBloc),
                    gap: -3,
                    child: InkWell(
                      onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                      borderRadius: BorderRadius.circular(Valeurs.coinBloc),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace24, vertical: Valeurs.espace16),
                        child: Row(
                          children: [
                            Expanded(child: Text(question, style: text.titleMedium)),
                            const SizedBox(width: Valeurs.espace12),
                            Icon(_open.contains(i) ? LucideIcons.minus : LucideIcons.plus),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_open.contains(i))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Valeurs.espace24, 0, Valeurs.espace24, Valeurs.espace16),
                    child: Text(answer, style: text.bodyLarge),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
