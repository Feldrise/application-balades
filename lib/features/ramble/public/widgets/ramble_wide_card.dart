import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/features/ramble/public/widgets/price_oval.dart';
import 'package:balade/features/ramble/public/widgets/ramble_cover.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A balade of the catalogue as a tear-off ticket: the cover, then the date and place as the headline, the title, the
/// guides and « Aussi le » with the [otherDates] of the same balade (each opening its page); behind a dashed
/// perforation with two notches, a cream stub with the time, the duration, the places when few are left, and « dès
/// N € ». On a
/// phone, the stub goes under the ticket. Touching it opens the page of the balade.
class RambleWideCard extends StatelessWidget {
  const RambleWideCard({super.key, required this.ramble, this.otherDates = const []});

  final Ramble ramble;
  final List<Ramble> otherDates;

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final place = ramble.location?.trim() ?? '';
    final headline = [if (date != null) dayLong(date), if (place.isNotEmpty) place].join(', ');

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headline.isNotEmpty) Text(headline, style: text.headlineSmall?.copyWith(fontSize: wide ? 21 : 19)),
        const SizedBox(height: 4),
        Text(
          ramble.title,
          style: text.titleLarge?.copyWith(fontSize: wide ? 19 : 17, color: Charte.shadowGreen),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        GuidesLine(guides: ramble.guides, size: wide ? 28 : 24, style: text.labelLarge?.copyWith(fontSize: wide ? 14.5 : 13.5)),
        if (otherDates.isNotEmpty) ...[SizedBox(height: wide ? 10 : 8), _OtherDates(ramble: ramble, dates: otherDates, shown: wide ? 3 : 2)],
      ],
    );

    final card = wide
        ? IntrinsicHeight(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 190),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 180, child: RambleCover(ramble: ramble)),
                  Expanded(
                    child: Padding(padding: const EdgeInsets.fromLTRB(24, 20, 20, 20), child: details),
                  ),
                  const _Perforation(vertical: true),
                  SizedBox(width: 172, child: _Stub(ramble: ramble, wide: true)),
                ],
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 104, child: RambleCover(ramble: ramble)),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.fromLTRB(14, 12, 12, 14), child: details),
                    ),
                  ],
                ),
              ),
              const _Perforation(vertical: false),
              _Stub(ramble: ramble, wide: false),
            ],
          );

    return FocusRing(
      borderRadius: BorderRadius.circular(_radius),
      child: Material(
        color: Charte.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: const BorderSide(color: Charte.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: () => context.go('/balades/${ramble.id}'), child: card),
      ),
    );
  }
}

/// The dashed ochre perforation between the ticket and its stub, with a notch at each end, cut out of the card.
class _Perforation extends StatelessWidget {
  const _Perforation({required this.vertical});

  final bool vertical;

  static const _notch = 20.0;

  @override
  Widget build(BuildContext context) {
    // A disc of the page background edged with the hairline of the card; the card clips its outer half.
    final notch = Container(
      width: _notch,
      height: _notch,
      decoration: BoxDecoration(
        color: Charte.background,
        shape: BoxShape.circle,
        border: Border.all(color: Charte.line),
      ),
    );
    const half = -_notch / 2;
    return SizedBox(
      width: vertical ? _notch : null,
      height: vertical ? null : _notch,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Padding(
              padding: vertical ? const EdgeInsets.symmetric(vertical: 14) : const EdgeInsets.symmetric(horizontal: 14),
              child: Center(child: vertical ? const VerticalDashedLine(color: Charte.ochre) : const DashedLine(color: Charte.ochre)),
            ),
          ),
          if (vertical) ...[
            Positioned(top: half, left: 0, child: notch),
            Positioned(bottom: half, left: 0, child: notch),
          ] else ...[
            Positioned(left: half, top: 0, child: notch),
            Positioned(right: half, top: 0, child: notch),
          ],
        ],
      ),
    );
  }
}

/// The cream stub of a ticket: the time in large, the duration, the places when few are left, and « dès N € » in the
/// oval.
class _Stub extends StatelessWidget {
  const _Stub({required this.ramble, required this.wide});

  final Ramble ramble;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final from = ramble.fromPrice;
    final duration = ramble.durationText;
    final placesColor = ramble.isFull
        ? Charte.darkRed
        : ramble.isFew
        ? Charte.ochreText
        : Charte.ink;
    final time = Text(ramble.hourText, style: text.headlineLarge?.copyWith(fontSize: wide ? 32 : 26, height: 1));
    final facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (duration != null) Text('$duration de balade', style: text.bodyMedium?.copyWith(color: Charte.ochreText)),
        const SizedBox(height: 4),
        // The places show only when few are left or none, so that they keep their urgency
        if (ramble.isFew || ramble.isFull) Text(ramble.placesText, style: text.labelLarge?.copyWith(fontSize: 14.5, color: placesColor)),
      ],
    );
    final price = from == null ? null : PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'dès' : null, width: wide ? 80 : 72);

    return ColoredBox(
      color: Charte.cream,
      child: Padding(
        padding: wide ? const EdgeInsets.fromLTRB(18, 20, 18, 18) : const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: wide
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ramble.hourText.isNotEmpty) ...[time, const SizedBox(height: 10)],
                  facts,
                  const Spacer(),
                  if (price != null) ...[const SizedBox(height: 12), Align(alignment: Alignment.centerRight, child: price)],
                ],
              )
            : Row(
                children: [
                  if (ramble.hourText.isNotEmpty) ...[time, const SizedBox(width: 14)],
                  Expanded(child: facts),
                  ?price,
                ],
              ),
      ),
    );
  }
}

/// « Aussi le 7 déc, le 9 déc et 16 autres dates »: the first [shown] of [dates], each opening its page, and how many
/// more. A day held more than once, [ramble] included, comes with its time: « le 2 janv à 16h, le 2 janv à 18h ».
class _OtherDates extends StatelessWidget {
  const _OtherDates({required this.ramble, required this.dates, required this.shown});

  final Ramble ramble;
  final List<Ramble> dates;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    final muted = style?.copyWith(color: Charte.muted, fontWeight: FontWeight.w700);
    final link = style?.copyWith(color: Charte.shadowGreen, decoration: TextDecoration.underline, decorationColor: Charte.shadowGreen);
    final days = [ramble, ...dates].map((date) => date.localDate).nonNulls.map(dayShort).toList();
    String label(Ramble date) {
      final day = dayShort(date.localDate!);
      return days.where((other) => other == day).length > 1 ? 'le $day à ${date.hourText}' : 'le $day';
    }

    final listed = dates.take(shown).toList();
    final more = dates.length - listed.length;
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Aussi', style: muted),
        for (final (i, date) in listed.indexed) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: FocusRing(
                  borderRadius: BorderRadius.circular(4),
                  child: InkWell(
                    onTap: () => context.go('/balades/${date.id}'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('${label(date)}${date.isFull ? ' (complet)' : ''}', style: link),
                    ),
                  ),
                ),
              ),
              // A comma sticks to its date; « et » before the last one
              if (i < listed.length - 1 && !(i == listed.length - 2 && more == 0)) Text(',', style: muted),
            ],
          ),
          if (i == listed.length - 2 && more == 0) Text('et', style: muted),
        ],
        if (more > 0) Text('et ${more == 1 ? 'une autre date' : '$more autres dates'}', style: muted),
      ],
    );
  }
}
