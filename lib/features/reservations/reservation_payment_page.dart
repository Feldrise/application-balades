import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_voucher_payment_field.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservation_paid_page.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// « Plus qu'à payer » `/mes-reservations/:id/paiement`, on confirmation, after an addition of participants or from the
/// reservation: the gift voucher first, then the card for the rest. The recap, like a ticket, comes first on a phone and
/// on the right on desktop. Once paid, the booker lands on « Merci, c'est payé ! ».
class ReservationPaymentPage extends ConsumerStatefulWidget {
  const ReservationPaymentPage({super.key, required this.reservationId, this.payment});

  final int reservationId;

  /// The payment created by the confirmation or the addition. Without it (page reloaded, or opened from the
  /// reservation), the payment of what is still due is asked again to the API.
  final PaymentToMake? payment;

  @override
  ConsumerState<ReservationPaymentPage> createState() => _ReservationPaymentPageState();
}

class _ReservationPaymentPageState extends ConsumerState<ReservationPaymentPage> {
  late PaymentToMake? _payment = widget.payment;
  bool _isLoadingPayment = false;
  bool _isPaying = false;
  bool _cardComplete = false;
  String? _error;

  /// What each gift voucher used on this page paid.
  final List<GiftVoucherUse> _vouchersUsed = [];

  @override
  void initState() {
    super.initState();
    if (_payment == null) WidgetsBinding.instance.addPostFrameCallback((_) => _loadPayment());
  }

  Future<void> _loadPayment() async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null || !mounted) return;

    setState(() {
      _isLoadingPayment = true;
      _error = null;
    });
    try {
      final confirmed = await ref.read(reservationsServiceProvider).confirmReservation(widget.reservationId, token: token);
      if (!mounted) return;
      setState(() {
        _payment = confirmed.payment;
        if (confirmed.paymentUnavailable) {
          _error = 'Le paiement n\'a pas pu être préparé pour le moment. Réessayez un peu plus tard.';
        } else if (confirmed.payment == null) {
          _error = 'Il n\'y a rien à payer en ligne pour cette réservation.';
        }
      });
    } on ReservationException catch (e) {
      if (mounted) setState(() => _error = reservationErrorMessage(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Impossible de joindre le serveur. Réessayez dans un instant.');
    } finally {
      if (mounted) setState(() => _isLoadingPayment = false);
    }
  }

  Future<void> _pay(PaymentToMake payment) async {
    setState(() {
      _isPaying = true;
      _error = null;
    });

    try {
      final outcome = await ref.read(cardPaymentsProvider).pay(publishableKey: payment.publishableKey, clientSecret: payment.clientSecret);
      if (!mounted) return;

      if (outcome == CardPaymentOutcome.succeeded) {
        ref.invalidate(userReservationsProvider);
        ref.invalidate(reservationProvider);
        context.go(
          paidLocation(widget.reservationId),
          extra: PaymentMade(byCard: payment.amount, vouchers: _vouchersUsed),
        );
      } else {
        setState(() => _error = 'Le paiement n\'a pas abouti. Vous pouvez réessayer.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Le paiement a échoué : $e');
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  void _voucherUsed(ReservationPaidByGiftVoucher used) {
    ref.invalidate(userReservationsProvider);
    ref.invalidate(reservationProvider);
    _vouchersUsed.add(used.use);
    if (used.payment == null && used.use.amountDue == 0) {
      context.go(paidLocation(widget.reservationId), extra: PaymentMade(vouchers: _vouchersUsed));
      return;
    }
    setState(() {
      _payment = used.payment;
      _cardComplete = false;
      _error = used.paymentUnavailable ? kPaymentUnavailableMessage : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(authenticationProvider) == null) {
      return SignInInvite(
        title: 'Payer ma réservation',
        message: 'Connectez-vous pour payer votre réservation',
        redirection: '/mes-reservations/${widget.reservationId}/paiement',
      );
    }
    return ref
        .watch(reservationProvider(widget.reservationId))
        .when(
          loading: () => const TunnelPage(
            children: [SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))],
          ),
          error: (_, _) => TunnelPage(
            children: [
              BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
              const TunnelNotice('Impossible de charger cette réservation.', kind: NoticeKind.error),
            ],
          ),
          data: _buildContent,
        );
  }

  Widget _buildContent(Reservation reservation) {
    final text = Theme.of(context).textTheme;
    final wide = PublicLayout.isWide(context);
    final payment = _payment;
    final paymentEnabled = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull?.paymentEnabled ?? false;
    final vouchersAccepted = paymentEnabled && canPayBalance(reservation);
    final due = payment?.amount ?? reservation.amountDue;

    final main = <Widget>[
      for (final used in _vouchersUsed) ...[TunnelNotice(giftVoucherUsedText(used), kind: NoticeKind.done), const SizedBox(height: 10)],
      if (vouchersAccepted) ...[
        GiftVoucherPaymentField(reservationId: widget.reservationId, onUsed: _voucherUsed, enabled: !_isPaying),
        const SizedBox(height: 20),
      ],
      if (payment != null)
        TunnelPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_vouchersUsed.isEmpty ? 'Carte bancaire' : 'Le reste par carte', style: text.titleLarge?.copyWith(color: Charte.ink)),
              const SizedBox(height: 12),
              // A new payment (after a gift voucher) gets a new card field.
              Material(
                key: ValueKey(payment.clientSecret),
                type: MaterialType.transparency,
                child: ref
                    .read(cardPaymentsProvider)
                    .cardField(publishableKey: payment.publishableKey, onChanged: (complete) => setState(() => _cardComplete = complete)),
              ),
              const SizedBox(height: 16),
              CallToActionButton(
                label: 'Payer ${formatMoney(payment.amount)}',
                expand: !wide,
                onPressed: _cardComplete && !_isPaying ? () => _pay(payment) : null,
              ),
            ],
          ),
        ),
      if (_isLoadingPayment)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (_error != null) ...[const SizedBox(height: 12), TunnelNotice(_error!, kind: NoticeKind.error)],
      const SizedBox(height: 14),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ActionLink('Payer plus tard', onTap: _isPaying ? null : () => context.go('/mes-reservations/${widget.reservationId}')),
          Text(' depuis votre réservation, même après la balade.', style: text.bodyMedium?.copyWith(color: Charte.muted)),
        ],
      ),
    ];

    return TunnelPage(
      children: [
        BackLink(label: 'Ma réservation', onTap: () => context.go('/mes-reservations/${widget.reservationId}')),
        const TunnelTitle(overline: 'Paiement', title: 'Plus qu\'à payer'),
        SizedBox(height: wide ? 32 : 20),
        TwoColumns(
          asideFirst: true,
          main: main,
          aside: _Recap(reservation: reservation, due: due),
        ),
      ],
    );
  }
}

/// The recap like a ticket: the participants and their tariffs, the total, a line per use of a gift voucher, what the
/// card paid already, and what is left to pay in the oval.
class _Recap extends ConsumerWidget {
  const _Recap({required this.reservation, required this.due});

  final Reservation reservation;
  final int due;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final date = (reservation.ramble?.date ?? ramble?.date)?.toLocal();
    final vouchers = reservation.giftVoucherUses.fold(0, (sum, use) => sum + use.netAmount);
    final card = reservation.amountPaidByCard > 0 ? reservation.amountPaidByCard : reservation.amountPaid - vouchers;

    return TicketBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(reservation.ramble?.title ?? ramble?.title ?? 'Votre balade', style: text.titleLarge),
          if (date != null) Text(dateAndHour(date), style: text.bodyMedium?.copyWith(color: Charte.muted)),
          const Filet(vertical: 12),
          for (final participant in reservation.participants)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text('${participant.firstName} ${participant.lastName}', style: text.bodyMedium)),
                  const SizedBox(width: 8),
                  Text(participant.priceMissing ? 'Tarif à préciser' : formatEuros(participant.priceAmount), style: text.bodyMedium),
                ],
              ),
            ),
          const Filet(vertical: 12),
          AmountLine(label: 'Total', amount: formatReservationAmount(reservation)),
          for (final use in reservation.giftVoucherUses)
            AmountLine(label: giftVoucherUseLabel(use), amount: '-${formatMoney(use.netAmount)}', color: Charte.shadowGreen),
          if (card > 0) AmountLine(label: 'Déjà payé par carte', amount: '-${formatMoney(card)}'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text('Reste à payer', style: text.titleMedium?.copyWith(color: Charte.ink)),
              ),
              PriceOval(amount: due / 100),
            ],
          ),
        ],
      ),
    );
  }
}
