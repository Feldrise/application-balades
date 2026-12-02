import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Looks up a gift voucher from its code, without account: its amounts, expiry and status.
class GiftVoucherBalancePage extends ConsumerStatefulWidget {
  const GiftVoucherBalancePage({super.key});

  @override
  ConsumerState<GiftVoucherBalancePage> createState() => _GiftVoucherBalancePageState();
}

class _GiftVoucherBalancePageState extends ConsumerState<GiftVoucherBalancePage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  bool _isLoading = false;
  GiftVoucherBalance? _voucher;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _lookUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _voucher = null;
    });
    try {
      // Sent as typed: the API ignores case, spaces and dashes.
      final voucher = await ref.read(giftVouchersServiceProvider).lookup(_code.text);
      if (mounted) setState(() => _voucher = voucher);
    } on GiftVoucherException catch (e) {
      if (mounted) setState(() => _error = giftVoucherErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucher = _voucher;

    return Theme(
      data: managementTheme(Theme.of(context)),
      child: Scaffold(
        body: Column(
          children: [
            const ManagementPageHeader(title: 'Solde d\'un bon cadeau', linkToPublicSite: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(ManagementBreakpoints.gutter(context)),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Saisissez le code inscrit sur le bon cadeau pour connaître son solde et sa date de validité.'),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _code,
                            textCapitalization: TextCapitalization.characters,
                            autocorrect: false,
                            decoration: const InputDecoration(labelText: 'Code du bon *', hintText: 'XXXX-XXXX-XXXX-XXXX'),
                            validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez le code du bon' : null,
                            onFieldSubmitted: (_) => _lookUp(),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _isLoading ? null : _lookUp,
                            child: _isLoading ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Consulter'),
                          ),
                          if (_error != null) ...[const SizedBox(height: 16), ReservationNotice(icon: Icons.info_outline, color: Theme.of(context).colorScheme.error, message: _error!)],
                          if (voucher != null) ...[const SizedBox(height: 20), _VoucherBalance(voucher: voucher)],
                          const SizedBox(height: 16),
                          TextButton(onPressed: () => context.go('/bon-cadeau'), child: const Text('Offrir un bon cadeau')),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An amount of a voucher, 0 € included (not « Gratuit »).
String _amount(int cents) => cents == 0 ? '0 €' : formatCents(cents);

class _VoucherBalance extends StatelessWidget {
  const _VoucherBalance({required this.voucher});

  final GiftVoucherBalance voucher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiry = DateFormat('d MMMM y', 'fr').format(voucher.expiresAt.toLocal());
    final (label, color, explanation) = switch (voucher.status) {
      'expired' => ('Expiré', theme.colorScheme.error, 'Ce bon a expiré : il ne peut plus être utilisé.'),
      'exhausted' => ('Épuisé', theme.colorScheme.outline, 'Ce bon a été entièrement utilisé.'),
      'cancelled' => ('Annulé', theme.colorScheme.error, 'Ce bon a été annulé : il ne peut plus être utilisé.'),
      _ => ('Actif', theme.colorScheme.primary, 'Utilisable sur toutes les balades avec paiement en ligne, au moment de payer une réservation confirmée.'),
    };

    return ManagementPanel(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(voucher.code, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Line(label: 'Solde', value: _amount(voucher.balance), emphasized: true),
              _Line(label: 'Montant initial', value: _amount(voucher.initialAmount)),
              _Line(label: 'Valable jusqu\'au', value: expiry),
              const SizedBox(height: 12),
              Text(explanation, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasized ? theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary) : theme.textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
