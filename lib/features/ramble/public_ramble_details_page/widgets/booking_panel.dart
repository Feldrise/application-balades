import 'package:balade/core/widgets/focus_ring.dart';
import 'dart:math' as math;

import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The address of the booking page of [ramble].
String reserveLocation(Ramble ramble) => '/balades/${ramble.id}/reserver';

/// « Réserver », or « Liste d'attente » when the balade is full.
String reserveLabel(Ramble ramble) => ramble.isFull ? 'Liste d\'attente' : 'Réserver';

/// Whether [ramble] can still be booked from its page: neither cancelled nor past.
bool canReserve(Ramble ramble) => ramble.isUpcoming;

/// « Sam 19 déc ».
String _tileDay(DateTime date) => capitalized(DateFormat('EEE d MMM', 'fr').format(date).replaceAll('.', ''));

/// The booking panel of the balade page: every date of the balade (the one of the page selected), then when and
/// where, « dès N € », the exact places left, the tariffs, whether a gift voucher is accepted, the call to book
/// and the link to offer the balade.
class BookingPanel extends StatelessWidget {
  const BookingPanel({super.key, required this.ramble, required this.dates, required this.wide});

  final Ramble ramble;
  final List<Ramble> dates;

  /// On desktop, the dates wrap (6 at most, then « Voir les N dates »); on a phone, they scroll on one line.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;
    final adult = ramble.adultPrice;
    final muted = text.bodyMedium?.copyWith(color: Charte.muted);
    final bookable = canReserve(ramble);

    return Container(
      padding: EdgeInsets.fromLTRB(wide ? 24 : 18, 20, wide ? 24 : 18, 22),
      decoration: BoxDecoration(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Charte.panelShadow, blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Overline(dates.length > 1 ? 'Choisissez une date · ${dates.length} dates' : 'Une seule date'),
          const SizedBox(height: 12),
          _DatePicker(ramble: ramble, dates: dates, wraps: wide),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (date != null) Text(dayLong(date), style: text.titleLarge?.copyWith(fontSize: wide ? 21 : 19)),
                    const SizedBox(height: 4),
                    Text([ramble.hourText, ?ramble.durationText].where((part) => part.isNotEmpty).join(' · '), style: muted),
                    if (ramble.location?.isNotEmpty == true) Text(ramble.location!, style: muted),
                  ],
                ),
              ),
              if (from != null) ...[
                const SizedBox(width: 10),
                PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'DÈS' : null, width: wide ? 92 : 84),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: PlacesBadge(ramble: ramble, exact: true),
          ),
          if (ramble.prices.isNotEmpty) ...[const SizedBox(height: 8), _Tariffs(prices: ramble.prices)],
          const SizedBox(height: 12),
          if (bookable) ...[
            _GiftVoucherLine(accepted: ramble.paymentEnabled),
            const SizedBox(height: 16),
            CallToActionButton(label: reserveLabel(ramble), expand: true, onPressed: () => context.go(reserveLocation(ramble))),
            const SizedBox(height: 8),
            Text(
              bookingTiming(pays: ramble.paymentEnabled, rambleDate: ramble.date, full: ramble.isFull),
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (ramble.paymentEnabled && adult != null) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => context.go(offerBaladeLocation(rambleId: ramble.id, adultTariff: adult)),
                  icon: const Icon(Icons.card_giftcard, size: 18),
                  label: const Text('Offrir cette balade en bon cadeau'),
                ),
              ),
            ],
          ] else
            _Closed(ramble: ramble),
        ],
      ),
    );
  }
}

/// The dates of the balade, the one of the page selected; each other one opens its page.
class _DatePicker extends StatefulWidget {
  const _DatePicker({required this.ramble, required this.dates, required this.wraps});

  final Ramble ramble;
  final List<Ramble> dates;
  final bool wraps;

  @override
  State<_DatePicker> createState() => _DatePickerState();
}

class _DatePickerState extends State<_DatePicker> {
  static const _tileWidth = 104.0, _gap = 8.0, _shownWhenWrapped = 6;

  final _strip = ScrollController();
  bool _all = false;

  int get _selected => widget.dates.indexWhere((date) => date.id == widget.ramble.id);

  @override
  void initState() {
    super.initState();
    // On a phone, the strip opens on the date of the page, without scrolling the page itself
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_strip.hasClients || _selected <= 0) return;
      _strip.jumpTo(math.min(_selected * (_tileWidth + _gap) - 24, _strip.position.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dates = widget.dates;
    if (!widget.wraps) {
      return SingleChildScrollView(
        controller: _strip,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (final (i, date) in dates.indexed) ...[if (i > 0) const SizedBox(width: _gap), _tile(date)],
          ],
        ),
      );
    }

    var shown = dates;
    if (!_all && dates.length > _shownWhenWrapped) {
      final start = (_selected - 1).clamp(0, dates.length - _shownWhenWrapped);
      shown = dates.sublist(start, start + _shownWhenWrapped);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: _gap, runSpacing: _gap, children: [for (final date in shown) _tile(date)]),
        if (dates.length > _shownWhenWrapped)
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? 'Moins de dates' : 'Voir les ${dates.length} dates'),
          ),
      ],
    );
  }

  /// A date: the day, the time, and a yellow dot (few places) or a red one (full).
  Widget _tile(Ramble date) {
    final text = Theme.of(context).textTheme;
    final selected = date.id == widget.ramble.id;
    final day = date.localDate!;
    final foreground = selected ? Colors.white : Charte.ink;
    final label = [_tileDay(day), date.hourText, if (date.isFull) 'complet' else if (date.isFew) 'peu de places'].join(', ');
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: FocusRing(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: selected ? Charte.shadowGreen : Charte.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: selected ? Charte.shadowGreen : Charte.line, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: selected ? null : () => context.go('/balades/${date.id}'),
            child: Container(
              width: _tileWidth,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tileDay(day),
                    style: text.labelLarge?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w800, color: foreground),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(date.hourText, style: text.labelMedium?.copyWith(color: selected ? Colors.white : Charte.muted)),
                      const Spacer(),
                      if (date.isFull || date.isFew)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: date.isFull ? Charte.darkRed : Charte.yellow,
                            border: Border.all(color: selected ? Colors.white : Colors.transparent),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tariffs in rows: the label on the left, the amount on the right.
class _Tariffs extends StatelessWidget {
  const _Tariffs({required this.prices});

  final List<RamblePrice> prices;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (i, price) in prices.indexed) ...[
          if (i > 0) const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(child: Text(price.label, style: text.bodyMedium)),
                const SizedBox(width: 12),
                Text(
                  euros(price.amount),
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// « Bon cadeau accepté » when the balade is paid online, « Bon cadeau non accepté sur cette balade » otherwise.
class _GiftVoucherLine extends StatelessWidget {
  const _GiftVoucherLine({required this.accepted});

  final bool accepted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(accepted ? Icons.card_giftcard : Icons.info_outline, size: 18, color: accepted ? Charte.iconGreen : Charte.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            accepted ? 'Bon cadeau accepté' : 'Bon cadeau non accepté sur cette balade',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: accepted ? Charte.shadowGreen : Charte.muted),
          ),
        ),
      ],
    );
  }
}

/// Why the balade cannot be booked any more: cancelled (with its reason) or past.
class _Closed extends StatelessWidget {
  const _Closed({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reason = ramble.cancellationReason?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ramble.isCancelled ? Charte.palePink : Charte.background, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ramble.isCancelled ? 'Balade annulée' : 'Cette balade est passée',
            style: text.titleSmall?.copyWith(color: ramble.isCancelled ? Charte.darkRed : Charte.ink),
          ),
          if (ramble.isCancelled && reason.isNotEmpty) ...[const SizedBox(height: 4), Text('Motif : $reason', style: text.bodyMedium)],
        ],
      ),
    );
  }
}

/// The booking bar fixed at the bottom of a phone screen, once the booking panel has left it: the price, the date and
/// the places, and the call to book.
class BookingBar extends StatelessWidget {
  const BookingBar({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final from = ramble.fromPrice;
    final date = ramble.localDate;
    return Container(
      decoration: const BoxDecoration(
        color: Charte.surface,
        border: Border(top: BorderSide(color: Charte.line)),
        boxShadow: [BoxShadow(color: Charte.panelShadow, blurRadius: 16, offset: Offset(0, -4))],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (from != null)
                    Text.rich(
                      TextSpan(
                        children: [
                          if (ramble.prices.length > 1) TextSpan(text: 'dès ', style: text.bodySmall),
                          TextSpan(text: euros(from)),
                        ],
                      ),
                      style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    [if (date != null) '${_tileDay(date)}, ${ramble.hourText}', ramble.placesText.toLowerCase()].join(' · '),
                    style: text.labelMedium?.copyWith(color: ramble.isFull ? Charte.darkRed : Charte.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CallToActionButton(label: reserveLabel(ramble), onPressed: () => context.go(reserveLocation(ramble))),
          ],
        ),
      ),
    );
  }
}
