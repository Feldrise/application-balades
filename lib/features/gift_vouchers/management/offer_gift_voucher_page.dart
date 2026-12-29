import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/gift_vouchers/euros_input.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/management/gift_voucher_access_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The offer of a gift voucher by the collector: any amount, emailed to its recipient as a bought one.
class OfferGiftVoucherPage extends StatelessWidget {
  const OfferGiftVoucherPage({super.key});

  @override
  Widget build(BuildContext context) => GiftVoucherAccessGate(title: 'Offrir un bon', offering: true, builder: (context, _) => const _OfferForm());
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm();

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _recipient = TextEditingController();
  final _beneficiary = TextEditingController();
  final _message = TextEditingController();
  final _reason = TextEditingController();
  bool _isSaving = false;
  String? _error;

  /// The errors the API told on the text fields, by field, until the next attempt.
  final Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    for (final controller in [_amount, _recipient, _beneficiary, _message, _reason]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _offer() async {
    _fieldErrors.clear();
    if (!_form.currentState!.validate()) return;
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final recipient = _recipient.text.trim();
      final voucher = await ref
          .read(giftVouchersServiceProvider)
          .offer(
            token: token,
            amount: parseEuros(_amount.text)!,
            recipientEmail: recipient,
            beneficiaryName: _beneficiary.text.trim(),
            message: _message.text.trim(),
            internalReason: _reason.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bon offert envoyé à $recipient')));
      context.go('/admin/bons-cadeaux/${voucher.id}');
    } on GiftVoucherException catch (e) {
      if (!mounted) return;
      final tooLong = giftVoucherTextTooLong(e);
      if (tooLong == null) {
        setState(() => _error = giftVoucherErrorMessage(e));
      } else {
        setState(() => _fieldErrors[tooLong.field] = tooLong.error);
        _form.currentState!.validate();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gutter = ManagementBreakpoints.gutter(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: 'Offrir un bon',
            leading: IconButton(tooltip: 'Retour aux bons cadeaux', onPressed: () => context.go('/admin/bons-cadeaux'), icon: const Icon(LucideIcons.arrowLeft)),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(gutter),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ManagementPanel(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Le bon est envoyé par email à son destinataire, avec son code et le bon à imprimer, comme un bon acheté. '
                                'Ses utilisations chez d\'autres guides ne donnent lieu à aucun reversement.',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('offer-amount'),
                                controller: _amount,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Montant', suffixText: '€'),
                                validator: (text) {
                                  final amount = parseEuros(text ?? '');
                                  return amount == null || amount <= 0 ? 'Indiquez un montant en euros.' : null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const Key('offer-recipient'),
                                controller: _recipient,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(labelText: 'Email du destinataire'),
                                validator: emailInputError,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const Key('offer-beneficiary'),
                                controller: _beneficiary,
                                maxLength: giftVoucherNameMaxLength,
                                decoration: const InputDecoration(labelText: 'Nom du bénéficiaire (facultatif)'),
                                validator: (_) => _fieldErrors['beneficiary_name'],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const Key('offer-message'),
                                controller: _message,
                                maxLength: giftVoucherMessageMaxLength,
                                maxLines: 3,
                                decoration: const InputDecoration(labelText: 'Message imprimé sur le bon (facultatif)'),
                                validator: (_) => _fieldErrors['message'],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const Key('offer-reason'),
                                controller: _reason,
                                maxLength: 500,
                                decoration: const InputDecoration(labelText: 'Motif interne (facultatif)', helperText: 'Jamais montré au destinataire.'),
                              ),
                              if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))],
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton(onPressed: _isSaving ? null : _offer, child: const Text('Offrir le bon')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
