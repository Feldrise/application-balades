import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/reservations_management/admin_reservation_messages.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/euros_input.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks the guide how much of the use of a gift voucher to give back to the voucher, the whole net amount at most,
/// then recredits it. Pops with the amount recredited, in cents.
class RecreditDialog extends ConsumerStatefulWidget {
  const RecreditDialog({super.key, required this.reservation, required this.use});

  final Reservation reservation;
  final ReservationGiftVoucherUse use;

  @override
  ConsumerState<RecreditDialog> createState() => _RecreditDialogState();
}

class _RecreditDialogState extends ConsumerState<RecreditDialog> {
  late final _amount = TextEditingController(text: eurosInput(widget.use.netAmount));
  String? _invalid;
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _recredit() async {
    final amount = parseEuros(_amount.text);
    if (amount == null || amount <= 0 || amount > widget.use.netAmount) {
      setState(() => _invalid = 'Indiquez un montant de 0,01 € au plus ${formatMoney(widget.use.netAmount)}.');
      return;
    }
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _invalid = null;
      _error = null;
      _isSaving = true;
    });
    try {
      await ref.read(reservationsServiceProvider).recreditGiftVoucherUse(widget.reservation.id, widget.use.id, amount, token: token);
      if (mounted) Navigator.of(context).pop(amount);
    } catch (e) {
      if (mounted) setState(() => _error = adminReservationErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Recréditer le bon ?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Le montant est rendu sur le ${giftVoucherUseLabel(widget.use)}, ${formatMoney(widget.use.netAmount)} au plus, et la réservation le doit de nouveau. '
              'La date d\'expiration du bon n\'est pas prolongée.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ManagementField(
              label: 'Montant à recréditer',
              child: TextField(
                key: const Key('recredit-amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(suffixText: '€', errorText: _invalid),
              ),
            ),
            if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _isSaving ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: _isSaving ? null : _recredit, child: const Text('Recréditer')),
      ],
    );
  }
}
