import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Amounts suggested to the buyer, in euros.
const _suggestedAmounts = [20, 30, 50, 100];

/// Limits of the amount of a voucher, in whole euros, checked again by the API.
const _minimumAmount = 10;
const _maximumAmount = 300;

/// Whether gift vouchers can be bought right now.
final giftVoucherAvailabilityProvider = FutureProvider.autoDispose<bool>((ref) => ref.read(giftVouchersServiceProvider).isAvailable());

/// Buys a gift voucher, without account, paid by card on the Stripe of the collector. The voucher, issued once the
/// payment succeeds, reaches the buyer by email.
class GiftVoucherPurchasePage extends ConsumerStatefulWidget {
  const GiftVoucherPurchasePage({super.key});

  @override
  ConsumerState<GiftVoucherPurchasePage> createState() => _GiftVoucherPurchasePageState();
}

class _GiftVoucherPurchasePageState extends ConsumerState<GiftVoucherPurchasePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _freeAmount = TextEditingController();
  final _beneficiary = TextEditingController();
  final _message = TextEditingController();

  /// The amount chosen among the suggestions, in euros; null for a free amount or none yet.
  int? _suggested;
  bool _freeAmountChosen = false;
  bool _submitted = false;

  bool _isSending = false;
  bool _isPaying = false;
  bool _cardComplete = false;
  bool _paid = false;
  PaymentToMake? _payment;
  String? _error;

  /// The errors the API told on the text fields, by field, until the next attempt.
  final Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    for (final controller in [_name, _email, _freeAmount, _beneficiary, _message]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The amount chosen, in whole euros, null when none is.
  int? get _amount => _freeAmountChosen ? int.tryParse(_freeAmount.text.trim()) : _suggested;

  Future<void> _continueToPayment() async {
    setState(() {
      _submitted = true;
      _error = null;
      _fieldErrors.clear();
    });
    final formValid = _formKey.currentState!.validate();
    final amount = _amount;
    if (!formValid || amount == null) return;

    setState(() => _isSending = true);
    try {
      final payment = await ref
          .read(giftVouchersServiceProvider)
          .purchase(buyerName: _name.text.trim(), buyerEmail: _email.text.trim(), amount: amount * 100, beneficiaryName: _beneficiary.text.trim(), message: _message.text.trim());
      if (mounted) {
        setState(() {
          _payment = payment;
          _cardComplete = false;
        });
      }
    } on GiftVoucherException catch (e) {
      if (!mounted) return;
      final tooLong = giftVoucherTextTooLong(e);
      if (tooLong == null) {
        setState(() => _error = giftVoucherPurchaseErrorMessage(e));
      } else {
        setState(() => _fieldErrors[tooLong.field] = tooLong.error);
        _formKey.currentState!.validate();
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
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
      setState(() {
        if (outcome == CardPaymentOutcome.succeeded) {
          _paid = true;
        } else {
          _error = 'Le paiement n\'a pas abouti. Vous pouvez réessayer.';
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Le paiement a échoué. Vérifiez votre carte puis réessayez.');
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availability = ref.watch(giftVoucherAvailabilityProvider);

    return Theme(
      data: managementTheme(Theme.of(context)),
      child: Scaffold(
        body: Column(
          children: [
            const ManagementPageHeader(title: 'Offrir un bon cadeau', subtitle: 'Valable 12 mois sur toutes les balades avec paiement en ligne', linkToPublicSite: false),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(ManagementBreakpoints.gutter(context)),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: availability.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => _Notice(message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : 'Impossible de joindre le serveur. Réessayez dans un instant.'),
                      data: (available) => !available
                          ? const _Notice(message: 'L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.')
                          : _paid
                          ? _Success(email: _email.text.trim())
                          : _payment != null
                          ? _buildPayment(_payment!)
                          : _buildForm(),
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

  Widget _buildForm() {
    final theme = Theme.of(context);
    final amountMissing = _submitted && !_freeAmountChosen && _suggested == null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Faites découvrir les balades : la personne à qui vous offrez le bon choisit sa balade, sa date et ses participants. '
            'Vous recevez par email le code du bon et un PDF à imprimer.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text('Montant', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in _suggestedAmounts)
                ChoiceChip(
                  label: Text(formatCents(amount * 100)),
                  selected: !_freeAmountChosen && _suggested == amount,
                  onSelected: (_) => setState(() {
                    _suggested = amount;
                    _freeAmountChosen = false;
                  }),
                ),
              ChoiceChip(
                label: const Text('Autre montant'),
                selected: _freeAmountChosen,
                onSelected: (_) => setState(() {
                  _freeAmountChosen = true;
                  _suggested = null;
                }),
              ),
            ],
          ),
          if (amountMissing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Choisissez un montant', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ),
          if (_freeAmountChosen) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _freeAmount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Montant en euros *', suffixText: '€', helperText: 'De 10 € à 300 €, en euros entiers'),
              validator: (value) {
                final euros = int.tryParse(value?.trim() ?? '');
                if (euros == null || euros < _minimumAmount || euros > _maximumAmount) return 'Un nombre entier d\'euros, de 10 € à 300 €';
                return null;
              },
            ),
          ],
          const SizedBox(height: 20),
          Text('Vos coordonnées', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            maxLength: giftVoucherNameMaxLength,
            decoration: const InputDecoration(labelText: 'Votre nom *'),
            validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez votre nom' : _fieldErrors['buyer_name'],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Votre email *', helperText: 'Le bon vous y est envoyé'),
            validator: (value) => emailInputError(value, whenEmpty: 'Indiquez votre email'),
          ),
          const SizedBox(height: 20),
          Text('Sur le bon (facultatif)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            controller: _beneficiary,
            textCapitalization: TextCapitalization.words,
            maxLength: giftVoucherNameMaxLength,
            decoration: const InputDecoration(labelText: 'Nom du bénéficiaire'),
            validator: (_) => _fieldErrors['beneficiary_name'],
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: _message,
            maxLines: 4,
            maxLength: giftVoucherMessageMaxLength,
            decoration: const InputDecoration(labelText: 'Message personnel', alignLabelWithHint: true),
            validator: (_) => _fieldErrors['message'],
          ),
          if (_error != null) ...[const SizedBox(height: 12), _Notice(message: _error!)],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _isSending ? null : _continueToPayment,
            child: _isSending ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Continuer vers le paiement'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => context.go('/bon-cadeau/solde'), child: const Text('Consulter le solde d\'un bon')),
        ],
      ),
    );
  }

  Widget _buildPayment(PaymentToMake payment) {
    final theme = Theme.of(context);
    final beneficiary = _beneficiary.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagementPanel(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bon cadeau de ${formatCents(payment.amount)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  if (beneficiary.isNotEmpty) Text('Pour $beneficiary'),
                  const SizedBox(height: 4),
                  Text('Envoyé à ${_email.text.trim()} dès le paiement confirmé', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ManagementPanel(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.credit_card, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text('Carte bancaire', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ref.read(cardPaymentsProvider).cardField(publishableKey: payment.publishableKey, onChanged: (complete) => setState(() => _cardComplete = complete)),
                ],
              ),
            ),
          ],
        ),
        if (_error != null) ...[const SizedBox(height: 12), _Notice(message: _error!)],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isPaying
                    ? null
                    : () => setState(() {
                        _payment = null;
                        _error = null;
                      }),
                child: const Text('Modifier'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: _cardComplete && !_isPaying ? () => _pay(payment) : null,
                child: _isPaying ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Payer ${formatCents(payment.amount)}'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => ReservationNotice(icon: Icons.info_outline, color: Theme.of(context).colorScheme.error, message: message);
}

/// Told once the card payment succeeded: the voucher is issued by the API on Stripe's confirmation, and emailed.
class _Success extends StatelessWidget {
  const _Success({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 16),
        Icon(Icons.card_giftcard, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text('Merci pour votre achat !', style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(
          'Votre bon cadeau arrive par email à $email dans quelques minutes, avec son code et un PDF à imprimer. '
          'Pensez à vérifier vos courriers indésirables.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => context.go('/balades'), child: const Text('Voir les balades')),
        TextButton(onPressed: () => context.go('/bon-cadeau/solde'), child: const Text('Consulter le solde d\'un bon')),
      ],
    );
  }
}
