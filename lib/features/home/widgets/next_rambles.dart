import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// How many balades the home page shows: the soonest, then three more.
const _shown = 4;

/// « Les prochaines balades », from the API: on desktop, the soonest featured and the next three in a list beside it;
/// on a phone, a carousel of cards. « Tout le programme » leads to the catalogue.
class NextRambles extends StatelessWidget {
  const NextRambles({super.key, required this.upcoming, required this.onRetry});

  /// The balades to come, soonest first; loading or failed as told.
  final AsyncValue<List<Ramble>> upcoming;

  /// Loads the programme again, after it failed.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final all = ArrowLink(label: 'Tout le programme', onTap: () => context.go('/balades'));
    final heading = SectionHeading(overline: 'Au programme', title: 'Les prochaines balades', trailing: all);

    final Widget content = upcoming.when(
      loading: () => const PublicGrid(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => PublicGrid(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Message('Le programme n\'a pas pu être chargé.'),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
      data: (rambles) {
        final shown = rambles.take(_shown).toList();
        if (shown.isEmpty) return const PublicGrid(child: _Message('Les prochaines dates arrivent bientôt.'));
        if (!wide) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.symmetric(horizontal: PublicLayout.margin(context)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, ramble) in shown.indexed) ...[if (i > 0) const SizedBox(width: 14), SizedBox(width: 280, child: _RambleTile(ramble: ramble))],
              ],
            ),
          );
        }
        return PublicGrid(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: _Featured(ramble: shown.first)),
              const SizedBox(width: 56),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final (i, ramble) in shown.skip(1).indexed) ...[if (i > 0) const Divider(height: 1), _RambleRow(ramble: ramble)],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PublicGrid(child: heading),
        SizedBox(height: wide ? 36 : 22),
        content,
        if (!wide) ...[
          const SizedBox(height: 12),
          PublicGrid(
            child: Align(alignment: Alignment.centerLeft, child: all),
          ),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Text(message, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Charte.muted));
}

/// « 10h · Paimpont », the hour and the place of a balade.
String _when(Ramble ramble) => [ramble.hourText, ?ramble.location].where((part) => part.isNotEmpty).join(' · ');

/// The soonest balade, featured: a large cover with its date and price, then its title, hour, place and guides.
class _Featured extends StatelessWidget {
  const _Featured({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;
    return FocusRing(
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => context.go('/balades/${ramble.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AspectRatio(
                  aspectRatio: 3 / 2,
                  child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(20)),
                ),
                if (date != null) Positioned(left: 18, top: 18, child: DateStamp(date: date)),
                if (from != null)
                  Positioned(
                    right: 22,
                    bottom: -34,
                    child: PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'DÈS' : null, width: 110),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.only(right: 140),
              child: Text(ramble.title, style: text.headlineMedium?.copyWith(fontSize: 28)),
            ),
            const SizedBox(height: 10),
            Text(_when(ramble), style: text.bodyLarge?.copyWith(color: Charte.muted)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GuidesLine(guides: ramble.guides, size: 32),
                if (PlacesBadge.showsInCatalogue(ramble)) PlacesBadge(ramble: ramble),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A balade in the list beside the featured one, without a frame.
class _RambleRow extends StatelessWidget {
  const _RambleRow({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;
    final guides = ramble.guides.map((guide) => guide.firstName).join(' et ');
    return FocusRing(
      child: InkWell(
        onTap: () => context.go('/balades/${ramble.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 128,
                height: 96,
                child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(14)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (date != null) Overline(dayStamp(date)),
                    const SizedBox(height: 6),
                    Text(ramble.title, style: text.titleLarge?.copyWith(fontSize: 19)),
                    const SizedBox(height: 4),
                    Text([?ramble.location, if (guides.isNotEmpty) 'avec $guides'].join(' · '), style: text.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (from != null)
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: 'dès ', style: text.bodySmall),
                                TextSpan(
                                  text: euros(from),
                                  style: text.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w900, color: Charte.shadowGreen),
                                ),
                              ],
                            ),
                          ),
                        if (PlacesBadge.showsInCatalogue(ramble)) PlacesBadge(ramble: ramble),
                      ],
                    ),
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

/// A card of the carousel of a phone: the cover with the date, the title, the hour and place, the guides, the price.
class _RambleTile extends StatelessWidget {
  const _RambleTile({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;
    return FocusRing(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/balades/${ramble.id}'),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Charte.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 170,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RambleCover(ramble: ramble),
                      // The badge goes under the date when both do not fit side by side.
                      Positioned(
                        left: 10,
                        top: 10,
                        right: 10,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (date != null) DateStamp(date: date),
                            if (PlacesBadge.showsInCatalogue(ramble)) PlacesBadge(ramble: ramble),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _when(ramble),
                        style: text.labelMedium?.copyWith(color: Charte.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Two lines kept for the title, whatever the text size, so that the cards line up.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 2 * MediaQuery.textScalerOf(context).scale(text.titleLarge?.fontSize ?? 18) * (text.titleLarge?.height ?? 1.25),
                        ),
                        child: Text(ramble.title, style: text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: GuidesLine(guides: ramble.guides, size: 26, style: text.labelMedium),
                          ),
                          if (from != null) ...[const SizedBox(width: 8), PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'DÈS' : null, width: 72)],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
