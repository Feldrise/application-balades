// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Variante A « Rétrospective 2026 » : un bandeau de
// chiffres et de photos sous la bannière, puis le journal de la saison (printemps, été, automne) à la place de
// « Quelques balades au programme ».
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/prototype/hors_saison/hors_saison_kit.dart';
import 'package:balade/prototype/hors_saison/saison_2026.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// « La saison 2026 en quelques chiffres » et une bande de photos, juste sous la bannière.
class RetroBand extends StatelessWidget {
  const RetroBand({super.key});

  static const _photos = [62, 93, 30, 118, 116, 43, 91];

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final stats = [('$sorties2026', 'sorties'), ('$balades2026', 'balades différentes'), ('2', 'forêts : Rennes et Brocéliande')];
    return Container(
      color: Charte.shadowGreen,
      padding: EdgeInsets.symmetric(vertical: wide ? 48 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PublicGrid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('En 2026, avec nos guides', style: text.labelLarge?.copyWith(color: Charte.yellow, letterSpacing: 1.2)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: wide ? 56 : 28,
                  runSpacing: 16,
                  children: [
                    for (final (n, label) in stats)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n, style: text.displayLarge?.copyWith(color: Colors.white, fontSize: wide ? 56 : 40)),
                          Text(label, style: text.bodyMedium?.copyWith(color: Colors.white70)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: wide ? 200 : 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: PublicLayout.margin(context)),
              itemCount: _photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => AspectRatio(aspectRatio: 4 / 3, child: Photo2026(photoAsset(_photos[i]), radius: 14)),
            ),
          ),
          const SizedBox(height: 16),
          PublicGrid(
            child: Text(
              'Les balades 2027 arrivent au fil de l\'eau. Votre bon sera valable toute la saison.',
              style: text.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// « Ce que vous auriez pu vivre en 2026 » : la saison, saison par saison, une ligne par balade.
class RetroJournal extends StatelessWidget {
  const RetroJournal({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Ce qu\'ils auraient pu vivre en 2026'),
          const SizedBox(height: 10),
          const ExampleNotice(),
          for (final saison in Saison.values) ...[
            SizedBox(height: wide ? 48 : 32),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(saison.title, style: text.displaySmall?.copyWith(fontSize: wide ? 34 : 26)),
                const SizedBox(width: 12),
                Text(saison.months, style: text.bodyMedium?.copyWith(color: Charte.muted)),
              ],
            ),
            const SizedBox(height: 16),
            for (final b in saison2026.where((b) => b.saison == saison && b.outings > 0)) _JournalEntry(b, wide: wide),
          ],
        ],
      ),
    );
  }
}

class _JournalEntry extends StatelessWidget {
  const _JournalEntry(this.b, {required this.wide});

  final Balade2026 b;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(b.title, style: text.titleLarge?.copyWith(fontSize: wide ? 22 : 18)),
        const SizedBox(height: 4),
        Text('${b.place} · ${b.months} · ${b.duration}', style: text.bodySmall?.copyWith(color: Charte.muted)),
        const SizedBox(height: 8),
        Text(b.hook, style: text.bodyMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(b.price, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen)),
            Text(b.outings == 1 ? '1 sortie' : '${b.outings} sorties', style: text.bodySmall),
            OnlineBadge(online: b.online),
          ],
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Charte.line))),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 280, height: 180, child: Photo2026(b.asset)),
                const SizedBox(width: 28),
                Expanded(child: words),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: Photo2026(b.asset)),
                const SizedBox(height: 12),
                words,
              ],
            ),
    );
  }
}
