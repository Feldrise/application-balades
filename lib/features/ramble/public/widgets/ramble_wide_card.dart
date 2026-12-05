import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/features/ramble/public/widgets/places_badge.dart';
import 'package:balade/features/ramble/public/widgets/price_oval.dart';
import 'package:balade/features/ramble/public/widgets/ramble_cover.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A balade of the catalogue: the cover on the left with the date in a pill, then the time, duration and zone, the
/// title, the guides, « Aussi le » with the [otherDates] of the same balade (each opening its page), and « dès N € ».
/// Touching it opens the page of the balade.
class RambleWideCard extends StatelessWidget {
  const RambleWideCard({super.key, required this.ramble, this.otherDates = const []});

  final Ramble ramble;
  final List<Ramble> otherDates;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [ramble.hourText, ?ramble.durationText, ?ramble.zoneLabel].where((part) => part.isNotEmpty).join(' · '),
          style: text.labelMedium?.copyWith(color: Charte.muted),
        ),
        const SizedBox(height: 4),
        Text(
          ramble.title,
          style: text.titleLarge?.copyWith(fontSize: wide ? 21 : 17),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        GuidesLine(
          guides: ramble.guides,
          size: wide ? 28 : 24,
          style: text.labelLarge?.copyWith(fontSize: wide ? 14.5 : 13),
        ),
        if (otherDates.isNotEmpty) ...[SizedBox(height: wide ? 10 : 8), _OtherDates(ramble: ramble, dates: otherDates, shown: wide ? 3 : 2)],
        const SizedBox(height: 12),
        const Spacer(),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (from != null) PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'DÈS' : null, width: wide ? 84 : 72),
            if (PlacesBadge.showsInCatalogue(ramble)) PlacesBadge(ramble: ramble),
          ],
        ),
      ],
    );

    return FocusRing(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        shadowColor: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/balades/${ramble.id}'),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Charte.line),
            ),
            child: IntrinsicHeight(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: wide ? 190 : 168),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: wide ? 260 : 112,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          RambleCover(ramble: ramble),
                          if (date != null) Positioned(left: 8, top: 8, child: DateStamp(date: date)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(padding: EdgeInsets.fromLTRB(wide ? 24 : 14, wide ? 18 : 12, wide ? 20 : 12, wide ? 16 : 12), child: details),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Aussi le 7 déc · 9 déc · +16 »: the first [shown] of [dates], each opening its page, and how many more. A day
/// held more than once, [ramble] included, comes with its time: « 2 janv 16h · 2 janv 18h ».
class _OtherDates extends StatelessWidget {
  const _OtherDates({required this.ramble, required this.dates, required this.shown});

  final Ramble ramble;
  final List<Ramble> dates;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    final link = style?.copyWith(color: Charte.shadowGreen, decoration: TextDecoration.underline, decorationColor: Charte.shadowGreen);
    final days = [ramble, ...dates].map((date) => date.localDate).nonNulls.map(dayShort).toList();
    String label(Ramble date) {
      final day = dayShort(date.localDate!);
      return days.where((other) => other == day).length > 1 ? '$day ${date.hourText}' : day;
    }

    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Aussi le',
          style: style?.copyWith(color: Charte.muted, fontWeight: FontWeight.w700),
        ),
        for (final (i, date) in dates.take(shown).indexed) ...[
          if (i > 0) Text('·', style: style?.copyWith(color: Charte.muted)),
          FocusRing(
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              onTap: () => context.go('/balades/${date.id}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('${label(date)}${date.isFull ? ' (complet)' : ''}', style: link),
              ),
            ),
          ),
        ],
        if (dates.length > shown) ...[
          Text('·', style: style?.copyWith(color: Charte.muted)),
          Text('+${dates.length - shown}', style: style?.copyWith(color: Charte.muted)),
        ],
      ],
    );
  }
}
