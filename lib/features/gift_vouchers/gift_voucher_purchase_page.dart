import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_sale_sections.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_balance_lookup.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Whether gift vouchers can be bought right now.
final giftVoucherAvailabilityProvider = FutureProvider.autoDispose<bool>((ref) => ref.read(giftVouchersServiceProvider).isAvailable());

enum _Stage { compose, pay, thanked }

/// `/bon-cadeau`: the sale page of the gift voucher, its form with the amounts suggested and the live preview, then
/// the card payment and the thanks. Without account; the voucher, issued once the payment succeeds, reaches the
/// buyer by email. `?montant=N` (the adult tariff of a balade, in euros) fills in a free amount.
class GiftVoucherPurchasePage extends ConsumerStatefulWidget {
  const GiftVoucherPurchasePage({super.key});

  @override
  ConsumerState<GiftVoucherPurchasePage> createState() => _GiftVoucherPurchasePageState();
}

class _GiftVoucherPurchasePageState extends ConsumerState<GiftVoucherPurchasePage> {
  final _scroll = ScrollController();
  final _formSection = GlobalKey();
  final _balanceSection = GlobalKey();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _freeAmount = TextEditingController();
  final _beneficiary = TextEditingController();
  final _message = TextEditingController();

  /// The amount chosen among the suggestions, in euros; null for a free amount.
  int? _suggested = defaultSuggestedAmount;

  /// The balade the buyer comes from (`?balade=`), and the amount its adult tariff gave (`?montant=`).
  int? _rambleId;
  int? _tariffAmount;

  _Stage _stage = _Stage.compose;
  bool _isSending = false;
  bool _isPaying = false;
  bool _cardComplete = false;
  PaymentToMake? _payment;
  String? _error;

  /// The errors the API told on the text fields, by field, until the next attempt.
  final Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    for (final controller in [_name, _freeAmount, _beneficiary, _message]) {
      controller.addListener(_refresh);
    }
  }

  bool _readParameters = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readParameters) return;
    _readParameters = true;
    final tariff = double.tryParse(GoRouterState.of(context).uri.queryParameters['montant'] ?? '');
    if (tariff != null && tariff > 0) {
      _rambleId = int.tryParse(GoRouterState.of(context).uri.queryParameters['balade'] ?? '');
      _tariffAmount = amountForTariff(tariff);
      _suggested = null;
      _freeAmount.text = '$_tariffAmount';
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final controller in [_name, _email, _freeAmount, _beneficiary, _message]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  bool get _freeAmountChosen => _suggested == null;

  /// The amount chosen, in whole euros, null when the free amount typed is not one.
  int? get _amount {
    if (!_freeAmountChosen) return _suggested;
    final euros = int.tryParse(_freeAmount.text.trim());
    return euros == null || euros < giftVoucherMinimumAmount || euros > giftVoucherMaximumAmount ? null : euros;
  }

  String get _fromLine => voucherFromLine(beneficiary: _beneficiary.text, buyer: _name.text);

  void _goTo(_Stage stage) {
    setState(() => _stage = stage);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  Future<void> _continueToPayment() async {
    setState(() {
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
          .purchase(
            buyerName: _name.text.trim(),
            buyerEmail: _email.text.trim(),
            amount: amount * 100,
            beneficiaryName: _beneficiary.text.trim(),
            message: _message.text.trim(),
          );
      if (!mounted) return;
      _payment = payment;
      _cardComplete = false;
      _goTo(_Stage.pay);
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
      if (outcome == CardPaymentOutcome.succeeded) {
        _goTo(_Stage.thanked);
      } else {
        setState(() => _error = 'Le paiement n\'a pas abouti. Vous pouvez réessayer.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Le paiement a échoué. Vérifiez votre carte puis réessayez.');
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  /// Back to a blank form, for another voucher.
  void _offerAnother() {
    for (final controller in [_freeAmount, _beneficiary, _message]) {
      controller.clear();
    }
    _suggested = defaultSuggestedAmount;
    _rambleId = null;
    _payment = null;
    _error = null;
    _goTo(_Stage.compose);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _Stage.compose => _buildSale(context),
      _Stage.pay => _buildPayment(context, _payment!),
      _Stage.thanked => _buildThanks(context),
    };
  }

  Widget _buildSale(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final gap = wide ? 112.0 : 64.0;
    final upcoming = ref.watch(upcomingRamblesProvider(null));
    final payable = upcoming.hasError ? null : upcoming.whenData(payableRambles).value;
    final availability = ref.watch(giftVoucherAvailabilityProvider);

    final form = KeyedSubtree(
      key: _formSection,
      child: TicketBand(
        child: PublicGrid(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: wide ? 64 : 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(overline: 'Votre bon', title: 'Composez votre bon cadeau'),
                const SizedBox(height: 28),
                availability.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) =>
                      _Notice(message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : 'Impossible de joindre le serveur. Réessayez dans un instant.'),
                  data: (available) => available
                      ? _buildForm(context, upcoming.valueOrNull, payable, loaded: !upcoming.isLoading)
                      : const _Notice(message: 'L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Widget spaced(Widget child, {double? top}) => Padding(
      padding: EdgeInsets.only(top: top ?? gap),
      child: child,
    );

    return PublicPage(
      controller: _scroll,
      children: [
        GiftHero(onCompose: () => _scrollTo(_formSection), onBalance: () => _scrollTo(_balanceSection)),
        spaced(const GiftPerks(), top: wide ? 72 : 40),
        if (wide) ...[
          spaced(const GiftHowItWorks()),
          spaced(GiftProgramme(payable: payable)),
          spaced(form),
        ] else ...[
          spaced(form, top: 48),
          spaced(const GiftHowItWorks()),
          spaced(GiftProgramme(payable: payable)),
        ],
        spaced(const GiftFaq()),
        spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand())),
      ],
    );
  }

  /// The line under the amounts: what the amount lets offer on the programme.
  String _coverage(List<Ramble>? upcoming, List<Ramble>? payable, int amount) {
    final fromBalade = _freeAmountChosen && amount == _tariffAmount ? upcoming?.where((ramble) => ramble.id == _rambleId).firstOrNull : null;
    return coverageText(payable, amount, balade: fromBalade?.title);
  }

  Widget _buildForm(BuildContext context, List<Ramble>? upcoming, List<Ramble>? payable, {required bool loaded}) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final amount = _amount;
    Widget group(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: text.titleLarge),
    );
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Votre bon, tel qu\'il sera imprimé', style: text.labelMedium?.copyWith(color: Charte.muted)),
        const SizedBox(height: 12),
        VoucherPreview(amount: amount ?? defaultSuggestedAmount, faded: amount == null, fromLine: _fromLine, message: _message.text),
      ],
    );

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group('Le montant'),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 500 ? 4 : 2;
            final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final suggestion in suggestedAmounts)
                  _AmountChip(
                    amount: '${suggestion.amount} €',
                    who: suggestion.who,
                    width: width,
                    selected: _suggested == suggestion.amount,
                    onTap: () => setState(() => _suggested = suggestion.amount),
                  ),
                _AmountChip(amount: 'Autre', who: 'de 10 € à 300 €', width: width, selected: _freeAmountChosen, onTap: () => setState(() => _suggested = null)),
              ],
            );
          },
        ),
        if (_freeAmountChosen) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: _freeAmount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Montant en euros', suffixText: '€', helperText: 'De 10 € à 300 €, en euros entiers'),
            validator: (value) {
              final euros = int.tryParse(value?.trim() ?? '');
              if (euros == null || euros < giftVoucherMinimumAmount || euros > giftVoucherMaximumAmount) return 'Un nombre entier d\'euros, de 10 € à 300 €';
              return null;
            },
          ),
        ],
        if (amount != null && loaded)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.info_outline, size: 18, color: Charte.iconGreen),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_coverage(upcoming, payable, amount), style: text.bodyMedium?.copyWith(color: Charte.muted)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 28),
        group('Sur le bon (facultatif)'),
        TextFormField(
          controller: _beneficiary,
          textCapitalization: TextCapitalization.words,
          maxLength: giftVoucherNameMaxLength,
          decoration: const InputDecoration(labelText: 'Pour qui ?', helperText: 'Prénom ou nom'),
          validator: (_) => _fieldErrors['beneficiary_name'],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _message,
          maxLines: 4,
          maxLength: giftVoucherMessageMaxLength,
          decoration: const InputDecoration(labelText: 'Votre message', alignLabelWithHint: true),
          validator: (_) => _fieldErrors['message'],
        ),
        const SizedBox(height: 20),
        group('Vos coordonnées'),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          maxLength: giftVoucherNameMaxLength,
          decoration: const InputDecoration(labelText: 'Votre nom *', helperText: 'Écrit sur le bon : « de la part de … »'),
          validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez votre nom' : _fieldErrors['buyer_name'],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Votre email *', helperText: 'Le bon vous y est envoyé, à vous de le transmettre'),
          validator: (value) => emailInputError(value, whenEmpty: 'Indiquez votre email'),
        ),
        if (!wide) ...[const SizedBox(height: 28), preview],
        if (_error != null) ...[const SizedBox(height: 16), _Notice(message: _error!)],
        const SizedBox(height: 28),
        Align(
          alignment: Alignment.centerLeft,
          child: CallToActionButton(
            label: amount == null ? 'Passer au paiement' : 'Passer au paiement · $amount €',
            icon: Icons.lock_outline,
            expand: !wide,
            onPressed: _isSending ? null : _continueToPayment,
          ),
        ),
        const SizedBox(height: 10),
        Text('Paiement par carte. Le bon arrive par email dans les minutes qui suivent.', style: text.bodySmall),
      ],
    );

    final form = Form(key: _formKey, child: fields);
    if (!wide) return form;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 580), child: form),
          ),
        ),
        const SizedBox(width: 64),
        SizedBox(width: 460, child: preview),
      ],
    );
  }

  /// A page of its own around [child], narrow and centred, with the footer.
  Widget _narrowPage(BuildContext context, Widget child) {
    final wide = PublicLayout.isWide(context);
    return PublicPage(
      controller: _scroll,
      children: [
        SizedBox(height: wide ? 48 : 28),
        PublicGrid(
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: child),
          ),
        ),
      ],
    );
  }

  Widget _buildPayment(BuildContext context, PaymentToMake payment) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final amount = payment.amount ~/ 100;
    return _narrowPage(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Overline('Bon cadeau · paiement'),
          const SizedBox(height: 8),
          Text('Plus qu\'à payer', style: text.headlineLarge?.copyWith(fontSize: wide ? 34 : 25)),
          const SizedBox(height: 20),
          VoucherPreview(amount: amount, fromLine: _fromLine, message: _message.text),
          const SizedBox(height: 16),
          Text('Envoyé à ${_email.text.trim()} dès le paiement confirmé.', style: text.bodyMedium?.copyWith(color: Charte.muted)),
          const SizedBox(height: 24),
          Text('Carte bancaire', style: text.titleLarge),
          const SizedBox(height: 10),
          ref.read(cardPaymentsProvider).cardField(publishableKey: payment.publishableKey, onChanged: (complete) => setState(() => _cardComplete = complete)),
          if (_error != null) ...[const SizedBox(height: 12), _Notice(message: _error!)],
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CallToActionButton(label: 'Payer $amount €', icon: Icons.lock_outline, onPressed: _cardComplete && !_isPaying ? () => _pay(payment) : null),
              OutlinedButton(
                onPressed: _isPaying
                    ? null
                    : () {
                        _error = null;
                        _goTo(_Stage.compose);
                      },
                child: const Text('Modifier le bon'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThanks(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return _narrowPage(
      context,
      Column(
        children: [
          ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', height: 200)),
          const SizedBox(height: 20),
          Text(
            'Merci, votre bon est en route !',
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(fontSize: wide ? 34 : 26),
          ),
          const SizedBox(height: 12),
          Text(
            'Il arrive par email à ${_email.text.trim()} dans quelques minutes, avec son code et un PDF à imprimer. '
            'Pensez à regarder vos courriers indésirables.',
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: Charte.muted),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(onPressed: () => context.go('/balades'), child: const Text('Voir les balades')),
              OutlinedButton(onPressed: _offerAnother, child: const Text('Offrir un autre bon')),
            ],
          ),
        ],
      ),
    );
  }
}

/// A suggested amount on two lines, « 40 € » over « un duo », filled in shadow green once chosen.
class _AmountChip extends StatelessWidget {
  const _AmountChip({required this.amount, required this.who, required this.width, required this.selected, required this.onTap});

  final String amount;
  final String who;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final foreground = selected ? Colors.white : Charte.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '$amount · $who',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? Charte.shadowGreen : Charte.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: width,
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? Charte.shadowGreen : Charte.line, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  amount,
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  who,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(fontSize: 13.5, color: selected ? Colors.white : Charte.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => ReservationNotice(icon: Icons.info_outline, color: Charte.darkRed, message: message);
}
