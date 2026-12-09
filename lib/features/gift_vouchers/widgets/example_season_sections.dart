import 'package:balade/features/gift_vouchers/example_season.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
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
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final steps = [
      (Icons.card_giftcard, 'Aujourd\'hui', 'Vous offrez le bon. Il est valable 12 mois.'),
      (
        Icons.event_note_outlined,
        'Au fil de l\'année',
        'Les balades sont publiées au fur et à mesure, au moins un mois avant la date, souvent plus : le temps de choisir et de s\'organiser.',
      ),
      (
        Icons.forest_outlined,
        'Surtout de mars à novembre',
        'La belle saison. En $exampleYear : $exampleOutings sorties, dont $examplePayableOutings payables avec un bon.',
      ),
      (Icons.event_busy_outlined, voucherEndMonth(), 'Fin de validité. Le solde reste utilisable jusque-là.'),
    ];

    Widget dot(IconData icon, bool first) => Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: first ? Charte.yellow : Charte.surface,
        shape: BoxShape.circle,
        border: Border.all(color: Charte.shadowGreen, width: 2),
      ),
      child: Icon(icon, size: 22, color: Charte.shadowGreen),
    );
    Widget words(String when, String what) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          when,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen),
        ),
        const SizedBox(height: 4),
        Text(what, style: text.bodyMedium?.copyWith(color: Charte.muted)),
      ],
    );

    final frise = wide
        ? Stack(
            children: [
              Positioned(left: 22, right: 22, top: 21, child: Container(height: 2, color: Charte.line)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (icon, at, what)) in steps.indexed) ...[
                    if (i > 0) const SizedBox(width: 24),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [dot(icon, i == 0), const SizedBox(height: 12), words(at, what)]),
                    ),
                  ],
                ],
              ),
            ],
          )
        : Column(
            children: [
              for (final (i, (icon, at, what)) in steps.indexed)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          dot(icon, i == 0),
                          if (i < steps.length - 1) Expanded(child: Container(width: 2, color: Charte.line)),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(padding: const EdgeInsets.only(top: 6, bottom: 20), child: words(at, what)),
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
          const SectionHeading(title: 'Quand pourront-ils l\'utiliser ?'),
          SizedBox(height: wide ? 36 : 24),
          frise,
        ],
      ),
    );
  }
}

/// A photo of the example season, rounded, with an optional title over its bottom left.
class ExamplePhoto extends StatelessWidget {
  const ExamplePhoto(this.asset, {super.key, this.radius = 16, this.caption});

  final String asset;
  final double radius;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true),
          if (caption != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xcc0d1a10)]),
                ),
                child: Text(
                  caption!,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// « Ce que le bon leur ouvre »: a card by univers, its photo, its pitch and its balades of the example season, told
/// as examples.
class GiftUnivers extends StatelessWidget {
  const GiftUnivers({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Ce que le bon leur ouvre'),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.history, size: 16, color: Charte.muted),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  exampleNotice,
                  style: text.bodySmall?.copyWith(color: Charte.muted, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
          SizedBox(height: wide ? 32 : 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
              final width = (constraints.maxWidth - 24 * (columns - 1)) / columns;
              return Wrap(
                spacing: 24,
                runSpacing: 28,
                children: [for (final univers in Univers.values) SizedBox(width: width, child: _UniversCard(univers))],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UniversCard extends StatelessWidget {
  const _UniversCard(this.univers);

  final Univers univers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Charte.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: ExamplePhoto(univers.photo, radius: 19, caption: univers.title),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(univers.pitch, style: text.bodyMedium?.copyWith(color: Charte.muted)),
                const SizedBox(height: 12),
                Text('En $exampleYear', style: text.labelMedium?.copyWith(color: Charte.shadowGreen, letterSpacing: 1)),
                const SizedBox(height: 6),
                for (final balade in univers.balades)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(balade.title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                              Text('${balade.place} · ${balade.months}', style: text.bodySmall?.copyWith(color: Charte.muted)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${balade.adult}\u00a0€',
                          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen),
                        ),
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
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avec $amount\u00a0€, par exemple$tariffs', style: text.labelMedium?.copyWith(color: Charte.muted)),
          const SizedBox(height: 10),
          for (final idea in ideas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 48,
                    child: idea.example != null
                        ? ExamplePhoto(idea.example!.photoAsset, radius: 10)
                        : RambleCover(ramble: idea.ramble!, borderRadius: BorderRadius.circular(10)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(idea.title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        Text('${adultPlaces(idea.places)} à ${euros(idea.adult)}', style: text.bodySmall?.copyWith(color: Charte.muted)),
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
