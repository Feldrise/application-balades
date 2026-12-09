import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_coverage.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_payment_page.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_purchase.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/purchase_kit.dart';
import 'package:balade/features/gift_vouchers/widgets/gift_sale_sections.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_balance_lookup.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/themes/charte.dart';
// PROTOTYPE hors-saison (branche proto/bon-cadeau-hors-saison), à jeter
import 'package:balade/prototype/hors_saison/hors_saison_kit.dart';
import 'package:balade/prototype/hors_saison/prototype_switcher.dart';
import 'package:balade/prototype/hors_saison/variant_a.dart';
import 'package:balade/prototype/hors_saison/variant_b.dart';
import 'package:balade/prototype/hors_saison/variant_c.dart';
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
  final _formSection = GlobalKey();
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

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  Future<void> _continueToPayment() async {
    _purchase.clearErrors();
    final formValid = _formKey.currentState!.validate();
    if (!formValid || ref.read(giftVoucherPurchaseProvider).amount == null) return;

    final started = await _purchase.startPayment();
    if (!mounted) return;
    if (started) {
      context.go(giftVoucherPaymentLocation);
    } else if (ref.read(giftVoucherPurchaseProvider).fieldErrors.isNotEmpty) {
      _formKey.currentState!.validate();
    } else {
      // The error shows above the button, maybe out of view on a phone
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(_purchaseError));
    }
  }

  // PROTOTYPE hors-saison : `?variant=R|actuel|A|B|C`, R (la retenue) par défaut
  static const _variants = ['R', 'actuel', 'A', 'B', 'C'];
  static const _labels = ['R · Retenue (B + formulaire de C)', 'actuel (page de master)', 'A · Rétrospective 2026', 'B · Univers + frise + alerte', 'C · Mixte'];
  String _variant = 'R';

  @override
  Widget build(BuildContext context) {
    ref.listen(giftVoucherPurchaseProvider, (_, purchase) => _follow(purchase));
    final asked = GoRouterState.of(context).uri.queryParameters['variant'];
    _variant = _variants.contains(asked) ? asked! : 'R';
    final index = _variants.indexOf(_variant);
    return Stack(
      children: [
        _buildSale(context),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Center(
            child: PrototypeSwitcher(
              labels: _labels,
              current: index,
              caption: 'Exemples 2026 en dur, dates 2027 à confirmer',
              onChanged: (i) {
                final params = Map.of(GoRouterState.of(context).uri.queryParameters)..['variant'] = _variants[i];
                context.go(Uri(path: '/bon-cadeau', queryParameters: params).toString());
              },
            ),
          ),
        ),
      ],
    );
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
                const SectionHeading(title: 'Composez votre bon cadeau'),
                const SizedBox(height: 28),
                availability.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  // PROTOTYPE : sans API, les variantes montrent le formulaire quand même
                  error: (e, _) => _variant != 'actuel' ? _buildForm(context, upcoming.valueOrNull, payable, loaded: true) : PurchaseNotice(
                    message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : 'Impossible de joindre le serveur. Réessayez dans un instant.',
                  ),
                  data: (available) => available
                      ? _buildForm(context, upcoming.valueOrNull, payable, loaded: !upcoming.isLoading)
                      : const PurchaseNotice(message: 'L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.'),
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
      title: 'Offrir un bon cadeau',
      children: [
        GiftHero(onCompose: () => _scrollTo(_formSection), onBalance: () => _scrollTo(_balanceSection)),
        ...switch (_variant) {
          'A' => [
            spaced(const RetroBand(), top: wide ? 72 : 40),
            spaced(const GiftPerks(), top: wide ? 72 : 40),
            spaced(form, top: wide ? null : 48),
            spaced(const RetroJournal()),
            spaced(const GiftHowItWorks()),
            spaced(const GiftFaq()),
            spaced(const OffSeasonQuestion(), top: 24),
            spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand())),
          ],
          // Retenue : tout B, la frise toujours, les univers sans « payée sur place », la newsletter à la place de l'alerte
          'R' => [
            spaced(const GiftPerks(), top: wide ? 72 : 40),
            spaced(form, top: wide ? null : 48),
            spaced(const TimelineSection()),
            spaced(const UniversGrid(marks: false)),
            spaced(const GiftHowItWorks()),
            spaced(const GiftFaq()),
            spaced(const OffSeasonQuestion(), top: 24),
            spaced(const NewsletterSection()),
            spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand()), top: 32),
          ],
          'B' => [
            spaced(const GiftPerks(), top: wide ? 72 : 40),
            spaced(form, top: wide ? null : 48),
            spaced(const TimelineSection()),
            spaced(const UniversGrid()),
            spaced(const GiftHowItWorks()),
            spaced(const GiftFaq()),
            spaced(const OffSeasonQuestion(), top: 24),
            spaced(const RecipientAlertSection()),
            spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand()), top: 32),
          ],
          'C' => [
            spaced(const OffSeasonRibbon(), top: wide ? 72 : 40),
            spaced(const GiftPerks(), top: wide ? 72 : 40),
            spaced(form, top: wide ? null : 48),
            spaced(const UniversExplorer()),
            spaced(const GiftHowItWorks()),
            spaced(const GiftFaq()),
            spaced(const OffSeasonQuestion(), top: 24),
            spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand())),
            spaced(
              const PublicGrid(
                child: ProgrammeAlert(
                  dark: true,
                  title: 'Vous avez reçu un bon ? On vous prévient dès qu\'une nouvelle balade est publiée.',
                  detail: 'Un email quand une balade arrive, au moins un mois avant sa date. Désinscription en un clic.',
                ),
              ),
              top: 32,
            ),
          ],
          _ => [
            spaced(const GiftPerks(), top: wide ? 72 : 40),
            spaced(form, top: wide ? null : 48),
            spaced(const GiftHowItWorks()),
            spaced(GiftProgramme(payable: payable)),
            spaced(const GiftFaq()),
            spaced(KeyedSubtree(key: _balanceSection, child: const GiftBalanceBand())),
          ],
        },
      ],
    );
  }

  /// The line under the amounts: what the amount lets offer on the programme.
  String _coverage(GiftVoucherPurchase purchase, List<Ramble>? upcoming, List<Ramble>? payable, int amount) {
    final fromBalade = purchase.offersTheBalade ? upcoming?.where((ramble) => ramble.id == purchase.rambleId).firstOrNull : null;
    if (_variant != 'actuel' && fromBalade == null) return coverage2026(amount);
    return coverageText(payable, amount, balade: fromBalade?.title);
  }

  Widget _buildForm(BuildContext context, List<Ramble>? upcoming, List<Ramble>? payable, {required bool loaded}) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final purchase = ref.watch(giftVoucherPurchaseProvider);
    final amount = purchase.amount;
    Widget group(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: text.titleLarge),
    );
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Votre bon, tel qu\'il sera imprimé', style: text.labelMedium?.copyWith(color: Charte.muted)),
        const SizedBox(height: 12),
        VoucherPreview(amount: amount ?? defaultSuggestedAmount, faded: amount == null, fromLine: purchase.fromLine, message: purchase.message),
        if (_variant == 'C' || _variant == 'R') VoucherIdeas(amount: amount ?? defaultSuggestedAmount),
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
                    amount: '${suggestion.amount}\u00a0€',
                    who: suggestion.who,
                    width: width,
                    selected: purchase.suggested == suggestion.amount,
                    onTap: () => _purchase.choose(suggestion.amount),
                  ),
                _AmountChip(amount: 'Autre', who: 'de 10\u00a0€ à 300\u00a0€', width: width, selected: purchase.freeAmountChosen, onTap: () => _purchase.choose(null)),
              ],
            );
          },
        ),
        if (purchase.freeAmountChosen) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: _freeAmount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Montant en euros', suffixText: '€', helperText: 'De 10\u00a0€ à 300\u00a0€, en euros entiers'),
            validator: (value) {
              final euros = int.tryParse(value?.trim() ?? '');
              if (euros == null || euros < giftVoucherMinimumAmount || euros > giftVoucherMaximumAmount) return 'Un nombre entier d\'euros, de 10\u00a0€ à 300\u00a0€';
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
                  child: Text(_coverage(purchase, upcoming, payable, amount), style: text.bodyMedium?.copyWith(color: Charte.muted)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 28),
        group('Sur le bon (facultatif)'),
        TextFormField(
          controller: _beneficiary,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: giftVoucherNameMaxLength,
          decoration: const InputDecoration(labelText: 'Pour qui ?', helperText: 'Prénom ou nom'),
          validator: (_) => _apiError('beneficiary_name'),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _message,
          maxLines: 4,
          maxLength: giftVoucherMessageMaxLength,
          decoration: const InputDecoration(labelText: 'Votre message', alignLabelWithHint: true),
          validator: (_) => _apiError('message'),
        ),
        if (_variant == 'C') NotifyBeneficiaryField(beneficiary: purchase.beneficiary),
        const SizedBox(height: 20),
        group('Vos coordonnées'),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          maxLength: giftVoucherNameMaxLength,
          decoration: const InputDecoration(labelText: 'Votre nom *', helperText: 'Écrit sur le bon : « de la part de … »'),
          validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez votre nom' : _apiError('buyer_name'),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Votre email *', helperText: 'Le bon vous y est envoyé, à vous de le transmettre'),
          validator: (value) => emailInputError(value, whenEmpty: 'Indiquez votre email'),
        ),
        if (_variant == 'R') const NewsletterCheckbox(),
        if (!wide) ...[const SizedBox(height: 28), preview],
        if (purchase.purchaseError != null) ...[
          const SizedBox(height: 16),
          KeyedSubtree(
            key: _purchaseError,
            child: PurchaseNotice(message: purchase.purchaseError!),
          ),
        ],
        const SizedBox(height: 28),
        Align(
          alignment: Alignment.centerLeft,
          child: CallToActionButton(
            label: amount == null ? 'Passer au paiement' : 'Payer $amount\u00a0€',
            icon: Icons.lock_outline,
            expand: !wide,
            onPressed: purchase.isSending ? null : _continueToPayment,
          ),
        ),
        const SizedBox(height: 10),
        Text('Paiement par carte. Le bon arrive par email dans les minutes qui suivent.', style: text.bodySmall),
      ],
    );

    final form = Form(
      key: _formKey,
      child: AutofillGroup(child: fields),
    );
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
    final foreground = selected ? Charte.surface : Charte.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '$amount, $who',
      excludeSemantics: true,
      onTap: onTap,
      child: FocusRing(
        borderRadius: BorderRadius.circular(12),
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
                    style: text.bodySmall?.copyWith(fontSize: 13.5, color: selected ? Charte.surface : Charte.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
