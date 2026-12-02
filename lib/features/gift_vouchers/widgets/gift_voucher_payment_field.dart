import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// « Vous avez un bon cadeau ? », on the payment of a confirmed reservation: the booker types a code, sees what the voucher
/// would pay, then uses it. The use is final: [onUsed] gets the reservation with the payment by card of the rest.
class GiftVoucherPaymentField extends ConsumerStatefulWidget {
  const GiftVoucherPaymentField({super.key, required this.reservationId, required this.onUsed, this.enabled = true});

  final int reservationId;
  final ValueChanged<ReservationPaidByGiftVoucher> onUsed;

  /// False while the booker pays by card.
  final bool enabled;

  @override
  ConsumerState<GiftVoucherPaymentField> createState() => _GiftVoucherPaymentFieldState();
}

class _GiftVoucherPaymentFieldState extends ConsumerState<GiftVoucherPaymentField> {
  final _code = TextEditingController();
  GiftVoucherUse? _preview;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(ReservationsService service, String token) call) async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await call(ref.read(reservationsServiceProvider), token);
    } on ReservationException catch (e) {
      if (mounted) setState(() => _error = reservationErrorMessage(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Impossible de joindre le serveur. Réessayez dans un instant.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check() async {
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Saisissez le code de votre bon cadeau.');
      return;
    }
    setState(() => _preview = null);
    await _run((service, token) async {
      final preview = await service.previewGiftVoucher(widget.reservationId, code, token: token);
      if (mounted) setState(() => _preview = preview);
    });
  }

  Future<void> _use(GiftVoucherUse preview) => _run((service, token) async {
    final used = await service.useGiftVoucher(widget.reservationId, preview.code, token: token);
    if (!mounted) return;
    setState(() {
      _preview = null;
      _code.clear();
    });
    widget.onUsed(used);
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final wide = PublicLayout.isWide(context);
    final preview = _preview;
    final enabled = widget.enabled && !_busy;

    return TunnelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vous avez un bon cadeau ?', style: text.titleLarge?.copyWith(color: Charte.ink)),
                    const SizedBox(height: 6),
                    Text(
                      'Il paie tout ou partie de ce qu\'il reste à payer ; ce qu\'il lui reste est gardé pour une autre fois.',
                      style: text.bodyMedium?.copyWith(color: Charte.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(child: Image.asset('assets/illustrations/homme-jumelles.webp', height: wide ? 96 : 72)),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _code,
            enabled: enabled,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Code du bon cadeau', hintText: 'XXXX-XXXX-XXXX-XXXX'),
            onChanged: (_) {
              if (_preview != null || _error != null) {
                setState(() {
                  _preview = null;
                  _error = null;
                });
              }
            },
            onSubmitted: enabled ? (_) => _check() : null,
          ),
          const SizedBox(height: 10),
          if (preview == null)
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(onPressed: enabled ? _check : null, child: const Text('Vérifier')),
            )
          else ...[
            TunnelNotice(giftVoucherPreviewText(preview), icon: Icons.card_giftcard),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(onPressed: enabled ? () => setState(() => _preview = null) : null, child: const Text('Annuler')),
                FilledButton(onPressed: enabled ? () => _use(preview) : null, child: const Text('Utiliser ce bon')),
              ],
            ),
          ],
          if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          if (_error != null) ...[const SizedBox(height: 10), TunnelNotice(_error!, kind: NoticeKind.error)],
        ],
      ),
    );
  }
}

/// What the voucher would pay, before the booker uses it.
String giftVoucherPreviewText(GiftVoucherUse preview) {
  final rest = preview.amountDue > 0 ? 'et ${formatMoney(preview.amountDue)} à payer' : 'et votre réservation sera payée';
  return 'Ce bon paie ${formatMoney(preview.amount)}. Il restera ${formatMoney(preview.voucherBalance)} sur le bon $rest.';
}

/// What the voucher paid, once used.
String giftVoucherUsedText(GiftVoucherUse use) =>
    '${formatMoney(use.amount)} pris sur le bon ${use.code}. Solde restant sur le bon : ${formatMoney(use.voucherBalance)}.';
