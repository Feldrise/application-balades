import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/core/motion.dart';
import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_payment_page.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_purchase.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/example_season_sections.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_sale_sections.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_balance_lookup.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Whether gift vouchers can be bought right now.
final giftVoucherAvailabilityProvider = FutureProvider.autoDispose<bool>((ref) => ref.read(giftVouchersServiceProvider).isAvailable());

/// `/bon-cadeau`: the sale page of the gift voucher, its form with the amounts suggested and the live preview; the
/// payment and the thanks follow on pages of their own. Without account; the voucher, issued once the payment
/// succeeds, reaches the buyer by email. `?montant=N&balade=ID` (the adult tariff of a balade, in euros, and the
/// balade) fills in a free amount and names the balade.
class GiftVoucherPurchasePage extends ConsumerStatefulWidget {
  const GiftVoucherPurchasePage({super.key, this.tariff, this.rambleId});

  /// The adult tariff of the balade the buyer comes from, and the balade.
  final double? tariff;
  final int? rambleId;

  @override
  ConsumerState<GiftVoucherPurchasePage> createState() => _GiftVoucherPurchasePageState();
}

class _GiftVoucherPurchasePageState extends ConsumerState<GiftVoucherPurchasePage> {
  final _balanceSection = GlobalKey();
  final _purchaseError = GlobalKey();
  final _formKey = GlobalKey<FormState>();
  late final GiftVoucherPurchase _start = ref.read(giftVoucherPurchaseProvider);
  late final _name = TextEditingController(text: _start.buyerName);
  late final _email = TextEditingController(text: _start.buyerEmail);
  late final _freeAmount = TextEditingController(text: _start.freeAmount);
  late final _beneficiary = TextEditingController(text: _start.beneficiary);
  late final _message = TextEditingController(text: _start.message);

  GiftVoucherPurchaseNotifier get _purchase => ref.read(giftVoucherPurchaseProvider.notifier);

  @override
  void initState() {
    super.initState();
    _name.addListener(() => _purchase.type(buyerName: _name.text));
    _email.addListener(() => _purchase.type(buyerEmail: _email.text));
    _freeAmount.addListener(() => _purchase.type(freeAmount: _freeAmount.text));
    _beneficiary.addListener(() => _purchase.type(beneficiary: _beneficiary.text));
    _message.addListener(() => _purchase.type(message: _message.text));
    // Providers cannot change while the page builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _purchase.arriveFrom(tariff: widget.tariff, rambleId: widget.rambleId);
    });
  }

  @override
  void dispose() {
    for (final controller in [_name, _email, _freeAmount, _beneficiary, _message]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Keeps the fields on the purchase when it changes from elsewhere: a balade offered, a voucher paid.
  void _follow(GiftVoucherPurchase purchase) {
    for (final (controller, value) in [
      (_name, purchase.buyerName),
      (_email, purchase.buyerEmail),
      (_freeAmount, purchase.freeAmount),
      (_beneficiary, purchase.beneficiary),
      (_message, purchase.message),
    ]) {
      if (controller.text != value) controller.text = value;
    }
  }

  /// The error the API told on [field] at the last attempt, read when the form is checked.
  String? _apiError(String field) => ref.read(giftVoucherPurchaseProvider).fieldErrors[field];

  Future<void> _continueToPayment() async {
    _purchase.clearErrors();
    if (!validateOrFocus(_formKey) || ref.read(giftVoucherPurchaseProvider).amount == null) return;

    final started = await _purchase.startPayment();
    if (!mounted) return;
    if (started) {
      context.go(giftVoucherPaymentLocation);
    } else if (ref.read(giftVoucherPurchaseProvider).fieldErrors.isNotEmpty) {
      validateOrFocus(_formKey);
    } else {
      // The error shows above the button, maybe out of view on a phone
      bringIntoView(_purchaseError, alignment: 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(giftVoucherPurchaseProvider, (_, purchase) => _follow(purchase));
    return _buildSale(context);
  }

  Widget _buildSale(BuildContext context) {
    final upcoming = ref.watch(upcomingRamblesProvider(null));
    final payable = upcoming.hasError ? null : upcoming.whenData(payableRambles).value;
    final availability = ref.watch(giftVoucherAvailabilityProvider);
    const gap = SizedBox(height: Valeurs.espace48);

    return PublicPage(
      title: 'Offrir un bon cadeau',
      children: [
        SizedBox(height: PublicLayout.top(context)),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                title: 'Offrez une balade nature, ils choisiront la date',
                lead: 'Un bon du montant de votre choix, valable 12 mois sur toutes les balades avec paiement en ligne, quel que soit le guide.',
              ),
              const SizedBox(height: Valeurs.espace8),
              Align(
                alignment: Alignment.centerLeft,
                child: UnderlinedLink(label: 'J\'ai reçu un bon', onTap: () => bringIntoView(_balanceSection), acts: true),
              ),
              const SizedBox(height: Valeurs.espace24),
              availability.when(
                loading: () => const PublicLoading(),
                error: (e, _) => Message(
                  e is GiftVoucherException ? giftVoucherErrorMessage(e) : 'Impossible de joindre le serveur. Réessayez dans un instant.',
                  kind: MessageKind.error,
                  action: OutlinedButton(onPressed: () => ref.invalidate(giftVoucherAvailabilityProvider), child: const Text('Réessayer')),
                ),
                data: (available) => available
                    ? _buildForm(context, upcoming.valueOrNull, payable, loaded: !upcoming.isLoading)
                    : const Message('L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.', kind: MessageKind.warning),
              ),
              gap,
              const GiftPerks(),
              gap,
              const GiftTimeline(),
              gap,
              if (payable != null && payable.isNotEmpty) ...[GiftProgramme(payable: payable), gap],
              const GiftUnivers(),
              gap,
              const GiftHowItWorks(),
              gap,
              const GiftFaq(),
              gap,
              const NewsletterSignup(title: 'Vous avez reçu un bon ? Recevez la newsletter qui annonce les balades'),
              const SizedBox(height: Valeurs.espace24),
              KeyedSubtree(key: _balanceSection, child: const GiftBalanceBlock()),
            ],
          ),
        ),
      ],
    );
  }

  /// The line under the amounts: what the amount lets offer on the programme, or on the example season with too few
  /// balades upcoming, but always on the balade the buyer comes from.
  String _coverage(GiftVoucherPurchase purchase, List<Ramble>? upcoming, List<Ramble>? payable, int amount) {
    final fromBalade = purchase.offersTheBalade ? upcoming?.where((ramble) => ramble.id == purchase.rambleId).firstOrNull : null;
    if (fromBalade == null && offersOnTheExamples(payable)) return exampleCoverageText(amount);
    return coverageText(payable, amount, balade: fromBalade?.title);
  }

  Widget _buildForm(BuildContext context, List<Ramble>? upcoming, List<Ramble>? payable, {required bool loaded}) {
    final text = Theme.of(context).textTheme;
    final purchase = ref.watch(giftVoucherPurchaseProvider);
    final amount = purchase.amount;
    const gap = SizedBox(height: Valeurs.espace16);

    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeading(title: 'L\'aperçu du bon'),
        const SizedBox(height: Valeurs.espace12),
        VoucherPreview(
          amount: amount ?? defaultSuggestedAmount,
          faded: amount == null,
          beneficiary: purchase.beneficiary,
          buyer: purchase.buyerName,
          message: purchase.message,
        ),
        const SizedBox(height: Valeurs.espace12),
        Text('Le code arrive par email, une fois le bon payé.', style: text.bodySmall),
      ],
    );
    final ideas = loaded ? VoucherIdeas(payable: payable, amount: amount ?? defaultSuggestedAmount) : const SizedBox.shrink();

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeading(title: 'Composez votre bon cadeau'),
        gap,
        Wrap(
          spacing: Valeurs.espace8,
          runSpacing: Valeurs.espace8,
          children: [
            for (final suggestion in suggestedAmounts)
              ChoiceButton(
                label: '${suggestion.amount}\u00a0€',
                detail: suggestion.who,
                selected: purchase.suggested == suggestion.amount,
                onTap: () => _purchase.choose(suggestion.amount),
              ),
            ChoiceButton(label: 'Autre', detail: 'de 10\u00a0€ à 300\u00a0€', selected: purchase.freeAmountChosen, onTap: () => _purchase.choose(null)),
          ],
        ),
        if (purchase.freeAmountChosen) ...[
          gap,
          LabelledField(
            label: 'Montant en euros',
            controller: _freeAmount,
            keyboardType: TextInputType.number,
            suffix: '€',
            help: 'De 10\u00a0€ à 300\u00a0€, en euros entiers',
            validator: (value) {
              final euros = int.tryParse(value?.trim() ?? '');
              if (euros == null || euros < giftVoucherMinimumAmount || euros > giftVoucherMaximumAmount) {
                return 'Un nombre entier d\'euros, de 10\u00a0€ à 300\u00a0€';
              }
              return null;
            },
          ),
        ],
        if (amount != null && loaded) ...[
          const SizedBox(height: Valeurs.espace12),
          Text(_coverage(purchase, upcoming, payable, amount), style: text.bodySmall),
        ],
        const SizedBox(height: Valeurs.espace24),
        LabelledField(
          label: 'Pour qui ? (facultatif)',
          controller: _beneficiary,
          help: 'Prénom ou nom',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: giftVoucherNameMaxLength,
          validator: (_) => _apiError('beneficiary_name'),
        ),
        gap,
        LabelledField(
          label: 'Votre message (facultatif)',
          controller: _message,
          maxLines: 4,
          maxLength: giftVoucherMessageMaxLength,
          validator: (_) => _apiError('message'),
        ),
        gap,
        LabelledField(
          label: 'Votre nom',
          controller: _name,
          help: 'Écrit sur le bon : «\u00a0de la part de …\u00a0»',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          maxLength: giftVoucherNameMaxLength,
          validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez votre nom' : _apiError('buyer_name'),
        ),
        gap,
        LabelledField(
          label: 'Votre email',
          controller: _email,
          help: 'Le bon vous y est envoyé, à vous de le transmettre',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          validator: (value) => emailInputError(value, whenEmpty: 'Indiquez votre email'),
        ),
        const SizedBox(height: Valeurs.espace8),
        FocusRing(
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            checkboxScaleFactor: 24 / 18,
            horizontalTitleGap: Valeurs.espace12,
            value: purchase.newsletter,
            onChanged: (ticked) => _purchase.subscribeToNewsletter(ticked ?? false),
            title: Text('M\'inscrire à la newsletter qui annonce les balades', style: text.bodyLarge),
            subtitle: Text('Pour savoir quand elles arrivent, et en parler à qui recevra le bon. Désinscription en un clic.', style: text.bodySmall),
          ),
        ),
        if (purchase.purchaseError != null) ...[gap, Message(purchase.purchaseError!, key: _purchaseError, kind: MessageKind.error)],
        gap,
        CallToActionButton(
          label: purchase.isSending
              ? 'En cours…'
              : amount == null
              ? 'Passer au paiement'
              : 'Payer $amount\u00a0€',
          expand: true,
          onPressed: purchase.isSending ? null : _continueToPayment,
        ),
        const SizedBox(height: Valeurs.espace8),
        Text('Paiement par carte. Le bon arrive par email dans les minutes qui suivent.', style: text.bodySmall),
      ],
    );
    final form = PublicBlock(
      child: Form(
        key: _formKey,
        child: AutofillGroup(child: fields),
      ),
    );

    // On a phone, the ideas go after the form: the preview, then what to fill in
    if (!PublicLayout.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          preview,
          const SizedBox(height: Valeurs.espace24),
          form,
          ideas,
        ],
      );
    }
    return PublicColumns(
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [preview, ideas]),
      aside: form,
    );
  }
}
