import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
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
String _shortDay(DateTime date) => capitalized(DateFormat('EEE d MMM', 'fr').format(date).replaceAll('.', ''));

/// What is beside the balade: its ticket (when and where, the places left, « dès N € », the tariffs, the call to book),
/// then when one pays and whether a gift voucher is accepted, the other dates of the balade, and the link to offer it.
/// A balade that can no longer be booked has no ticket: it says why.
class BookingPanel extends StatelessWidget {
  const BookingPanel({super.key, required this.ramble, required this.dates});

  final Ramble ramble;

  /// Every date of the balade, the one of the page included.
  final List<Ramble> dates;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final adult = ramble.adultPrice;
    final others = [
      for (final date in dates)
        if (date.id != ramble.id && date.localDate != null) date,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canReserve(ramble)) ...[
          _RambleTicket(ramble: ramble),
          const SizedBox(height: Valeurs.espace12),
          Text(
            bookingTiming(pays: ramble.paymentEnabled, rambleDate: ramble.date, full: ramble.isFull),
            style: text.bodySmall,
          ),
          Text(ramble.paymentEnabled ? 'Bon cadeau accepté' : 'Bon cadeau non accepté sur cette balade', style: text.bodySmall),
        ] else
          _Closed(ramble: ramble),
        if (others.isNotEmpty) ...[const SizedBox(height: Valeurs.espace12), _OtherDates(ramble: ramble, dates: others)],
        if (canReserve(ramble) && ramble.paymentEnabled && adult != null)
          Align(
            alignment: Alignment.centerLeft,
            child: UnderlinedLink(
              label: 'Offrir cette balade en bon cadeau',
              onTap: () => context.go(offerBaladeLocation(rambleId: ramble.id, adultTariff: adult)),
            ),
          ),
      ],
    );
  }
}

/// The ticket of a balade to book: the date first, the time, the place and the places left, beside the price that
/// catches the eye; on the stub, the tariffs in ink and the call to book.
class _RambleTicket extends StatelessWidget {
  const _RambleTicket({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final from = ramble.fromPrice;
    final facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (date != null) TicketDate(dayLong(date)),
        Text(ramble.durationText == null ? ramble.hourText : '${ramble.hourText}, pendant ${ramble.durationText}', style: text.bodyLarge),
        if (ramble.location?.isNotEmpty == true) Text(ramble.location!, style: text.bodyLarge),
        if (ramble.isFull || ramble.isFew) PlacesText(ramble: ramble) else Text(ramble.placesText, style: text.bodyLarge),
      ],
    );
    // A free balade has no oval: it is written, on the stub
    final oval = from == null || from == 0 ? null : PriceOval(amount: from, caption: ramble.prices.length > 1 ? 'dès' : null);

    return Ticket(
      top: LayoutBuilder(
        builder: (context, constraints) {
          if (oval == null) return facts;
          // With a large text, the oval goes under the words rather than squeezing them
          if (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 230) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                facts,
                const SizedBox(height: Valeurs.espace16),
                oval,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: facts),
              const SizedBox(width: Valeurs.espace8),
              oval,
            ],
          );
        },
      ),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final price in ramble.prices) AmountLine(label: price.label, amount: price.amount == 0 ? 'Gratuit' : euros(price.amount)),
          if (ramble.prices.isNotEmpty) const SizedBox(height: Valeurs.espace16),
          CallToActionButton(label: reserveLabel(ramble), expand: true, onPressed: () => context.go(reserveLocation(ramble))),
        ],
      ),
    );
  }
}

/// « Aussi le »: the other dates of the balade, each opening its page, told when they are full or nearly so; the first
/// ones around the date of the page, then « Voir les N dates ».
class _OtherDates extends StatefulWidget {
  const _OtherDates({required this.ramble, required this.dates});

  final Ramble ramble;
  final List<Ramble> dates;

  @override
  State<_OtherDates> createState() => _OtherDatesState();
}

class _OtherDatesState extends State<_OtherDates> {
  static const _shownAtFirst = 5;

  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final dates = widget.dates;
    var shown = dates;
    if (!_all && dates.length > _shownAtFirst) {
      final page = widget.ramble.localDate;
      final after = page == null ? 0 : dates.where((date) => date.localDate!.isBefore(page)).length;
      final start = (after - 1).clamp(0, dates.length - _shownAtFirst);
      shown = dates.sublist(start, start + _shownAtFirst);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, headingLevel: 2, child: Text('Aussi le', style: Theme.of(context).textTheme.titleMedium)),
        for (final date in shown)
          UnderlinedLink(
            isDate: true,
            label: [
              '${dayInSentence(date.localDate!)} à ${date.hourText}',
              if (date.isFull) 'complet' else if (date.isFew) date.placesText.toLowerCase(),
            ].join(', '),
            onTap: () => context.go('/balades/${date.id}'),
          ),
        if (dates.length > _shownAtFirst)
          UnderlinedLink(label: _all ? 'Moins de dates' : 'Voir les ${dates.length + 1} dates', onTap: () => setState(() => _all = !_all), acts: true),
      ],
    );
  }
}

/// Why the balade cannot be booked any more: cancelled (with its reason, and the places and tariffs it had) or past.
class _Closed extends StatelessWidget {
  const _Closed({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reason = ramble.cancellationReason?.trim() ?? '';
    // Plain facts: nothing is left to hurry for, nor any waiting list
    final left = ramble.placesLeft;
    final places = left == null
        ? 'Places illimitées'
        : left <= 0
        ? 'Complet'
        : '$left place${left > 1 ? 's' : ''} restante${left > 1 ? 's' : ''}';
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusText(ramble.isCancelled ? 'Balade annulée' : 'Cette balade est passée', tone: ramble.isCancelled ? StatusTone.over : StatusTone.plain),
          if (ramble.isCancelled && reason.isNotEmpty) Text('Motif : $reason', style: text.bodyMedium),
          if (ramble.isCancelled) ...[
            const SizedBox(height: Valeurs.espace12),
            Text(places, style: text.bodyLarge),
            for (final price in ramble.prices) AmountLine(label: price.label, amount: price.amount == 0 ? 'Gratuit' : euros(price.amount)),
          ],
        ],
      ),
    );
  }
}

/// The booking bar fixed at the bottom of a phone screen, once the ticket has left it: the price, the date and the
/// places, and the call to book.
class BookingBar extends StatelessWidget {
  const BookingBar({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final from = ramble.fromPrice;
    final date = ramble.localDate;
    return PublicBottomBar(
      amount: from == null ? null : (from == 0 ? 'Gratuit' : '${ramble.prices.length > 1 ? 'dès ' : ''}${euros(from)}'),
      caption: [if (date != null) '${_shortDay(date)} à ${ramble.hourText}', ramble.placesText.toLowerCase()].join(', '),
      button: CallToActionButton(label: reserveLabel(ramble), onPressed: () => context.go(reserveLocation(ramble))),
    );
  }
}
