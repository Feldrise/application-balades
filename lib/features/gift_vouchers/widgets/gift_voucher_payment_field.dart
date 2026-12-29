import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/themes/valeurs.dart';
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
    final preview = _preview;
    final enabled = widget.enabled && !_busy;

    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Vous avez un bon cadeau ?'),
          const SizedBox(height: Valeurs.espace8),
          Text('Il paie tout ou partie de ce qu\'il reste à payer ; ce qu\'il lui reste est gardé pour une autre fois.', style: text.bodyLarge),
          const SizedBox(height: Valeurs.espace16),
          LabelledField(
            label: 'Code du bon cadeau',
            controller: _code,
            enabled: enabled,
            hint: 'XXXX-XXXX-XXXX-XXXX',
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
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
          const SizedBox(height: Valeurs.espace12),
          if (preview == null)
            OutlinedButton(onPressed: enabled ? _check : null, child: Text(_busy ? 'Vérification en cours…' : 'Vérifier le code'))
          else ...[
            Message(giftVoucherPreviewText(preview)),
            const SizedBox(height: Valeurs.espace12),
            Wrap(
              spacing: Valeurs.espace24,
              runSpacing: Valeurs.espace8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(onPressed: enabled ? () => _use(preview) : null, child: const Text('Utiliser ce bon')),
                UnderlinedLink(label: 'Annuler', onTap: enabled ? () => setState(() => _preview = null) : null, acts: true),
              ],
            ),
          ],
          if (_error != null) ...[const SizedBox(height: Valeurs.espace12), Message(_error!, kind: MessageKind.error)],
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
