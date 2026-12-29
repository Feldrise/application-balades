import 'package:balade/features/gift_vouchers/widgets/gift_sale_sections.dart';
import 'package:balade/features/gift_vouchers/example_season.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The month and year a voucher bought today ends: « Décembre 2027 ».
String voucherEndMonth() {
  final today = clock.now();
  return capitalized(DateFormat('MMMM y', 'fr').format(DateTime(today.year + 1, today.month)));
}

/// « Quand pourront-ils l'utiliser ? »: today, the balades published along the year, the fine season with the figures
/// of the past one, the end of validity. On a line on a large screen, in a column on a phone.
class GiftTimeline extends StatelessWidget {
  const GiftTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final steps = [
      ('Aujourd\'hui', 'Vous offrez le bon. Il est valable 12 mois.'),
      (
        'Au fil de l\'année',
        'Les balades sont publiées au fur et à mesure, au moins un mois avant la date, souvent plus : le temps de choisir et de s\'organiser.',
      ),
      ('Surtout de mars à novembre', 'La belle saison. En $exampleYear : $exampleOutings sorties, dont $examplePayableOutings payables avec un bon.'),
      (voucherEndMonth(), 'Fin de validité. Le solde reste utilisable jusque-là.'),
    ];
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Quand pourront-ils l\'utiliser ?'),
          const SizedBox(height: Valeurs.espace16),
          GiftColumns(
            children: [
              for (final (moment, what) in steps)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(moment, style: text.titleMedium),
                    Text(what, style: text.bodyLarge),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A photo of the example season, at the format of its box. Its title is written beside it, never over it.
class ExamplePhoto extends StatelessWidget {
  const ExamplePhoto(this.asset, {super.key, this.borderRadius = const BorderRadius.all(Radius.circular(Valeurs.coinVignette))});

  final String asset;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: borderRadius,
    child: SizedBox.expand(child: Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true)),
  );
}

/// « Ce que le bon leur ouvre »: a card by univers, its photo, its pitch and its balades of the example season, told
/// as examples.
class GiftUnivers extends StatelessWidget {
  const GiftUnivers({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Ce que le bon leur ouvre'),
        const SizedBox(height: Valeurs.espace8),
        Text(exampleNotice, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: Valeurs.espace16),
        LayoutBuilder(
          builder: (context, constraints) {
            final room = constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            final columns = room > 1000 ? 3 : (room > 600 ? 2 : 1);
            final width = (constraints.maxWidth - Valeurs.espace24 * (columns - 1)) / columns;
            return Wrap(
              spacing: Valeurs.espace24,
              runSpacing: Valeurs.espace24,
              children: [for (final univers in Univers.values) SizedBox(width: width, child: _UniversCard(univers))],
            );
          },
        ),
      ],
    );
  }
}

class _UniversCard extends StatelessWidget {
  const _UniversCard(this.univers);

  final Univers univers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PublicBlock(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ExamplePhoto(univers.photo, borderRadius: const BorderRadius.vertical(top: Radius.circular(Valeurs.coinBloc))),
          ),
          Padding(
            padding: const EdgeInsets.all(Valeurs.espace24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, headingLevel: 3, child: Text(univers.title, style: text.titleLarge)),
                const SizedBox(height: Valeurs.espace8),
                Text(univers.pitch, style: text.bodyLarge),
                const SizedBox(height: Valeurs.espace12),
                Text('En $exampleYear', style: text.bodySmall),
                for (final balade in univers.balades)
                  Padding(
                    padding: const EdgeInsets.only(top: Valeurs.espace8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(balade.title, style: text.titleSmall),
                              Text('${balade.place} · ${balade.months}', style: text.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: Valeurs.espace8),
                        Text('${balade.adult}\u00a0€', style: text.titleSmall),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Under the preview of the voucher: « Avec 40 €, par exemple », two balades with their photo and the adult places
/// the amount pays on them; on the example season when too few balades are upcoming, saying « (tarifs 2026) ».
class VoucherIdeas extends StatelessWidget {
  const VoucherIdeas({super.key, required this.payable, required this.amount});

  /// The balades a voucher pays (see [payableRambles]); null when they could not be loaded.
  final List<Ramble>? payable;
  final int amount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ideas = voucherIdeas(payable, amount);
    if (ideas.isEmpty) return const SizedBox.shrink();
    final tariffs = offersOnTheExamples(payable) ? ' (tarifs $exampleYear)' : '';
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avec $amount\u00a0€, par exemple$tariffs', style: text.titleMedium),
          for (final idea in ideas)
            Padding(
              padding: const EdgeInsets.only(top: Valeurs.espace12),
              child: Row(
                children: [
                  SizedBox(width: 64, height: 48, child: idea.example != null ? ExamplePhoto(idea.example!.photoAsset) : RambleCover(ramble: idea.ramble)),
                  const SizedBox(width: Valeurs.espace12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(idea.title, style: text.titleSmall),
                        Text('${adultPlaces(idea.places)} à ${euros(idea.adult)}', style: text.bodyLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
