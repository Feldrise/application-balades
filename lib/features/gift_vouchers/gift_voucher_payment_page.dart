import 'package:balade/features/gift_vouchers/gift_voucher_purchase.dart';
import 'package:balade/features/gift_vouchers/widgets/purchase_kit.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where the voucher composed is paid by card.
const giftVoucherPaymentLocation = '/bon-cadeau/paiement';

/// Where the buyer is thanked once the voucher is paid.
const giftVoucherThanksLocation = '/bon-cadeau/merci';

/// « Plus qu'à payer » `/bon-cadeau/paiement`: the preview of the voucher composed, the card field and « Payer N € »,
/// or « Modifier le bon » back to the form. The route leads to the form when no payment was started.
class GiftVoucherPaymentPage extends ConsumerStatefulWidget {
  const GiftVoucherPaymentPage({super.key});

  @override
  ConsumerState<GiftVoucherPaymentPage> createState() => _GiftVoucherPaymentPageState();
}

class _GiftVoucherPaymentPageState extends ConsumerState<GiftVoucherPaymentPage> {
  bool _cardComplete = false;

  Future<void> _pay() async {
    final paid = await ref.read(giftVoucherPurchaseProvider.notifier).pay();
    if (paid && mounted) context.go(giftVoucherThanksLocation);
  }

  @override
  Widget build(BuildContext context) {
    final purchase = ref.watch(giftVoucherPurchaseProvider);
    final payment = purchase.payment;
    // Paid, on its way to the thanks
    if (payment == null) return const NarrowPurchasePage(child: SizedBox.shrink());

    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final amount = payment.amount ~/ 100;
    return NarrowPurchasePage(
      title: 'Plus qu\'à payer',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Plus qu\'à payer', style: text.headlineLarge?.copyWith(fontSize: wide ? 34 : 25)),
          const SizedBox(height: 20),
          VoucherPreview(amount: amount, fromLine: purchase.fromLine, message: purchase.message),
          const SizedBox(height: 16),
          Text('Envoyé à ${purchase.buyerEmail.trim()} dès le paiement confirmé.', style: text.bodyMedium?.copyWith(color: Charte.muted)),
          const SizedBox(height: 24),
          Text('Carte bancaire', style: text.titleLarge),
          const SizedBox(height: 10),
          ref.read(cardPaymentsProvider).cardField(publishableKey: payment.publishableKey, onChanged: (complete) => setState(() => _cardComplete = complete)),
          if (purchase.paymentError != null) ...[const SizedBox(height: 12), PurchaseNotice(message: purchase.paymentError!)],
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CallToActionButton(label: 'Payer $amount\u00a0€', icon: Icons.lock_outline, onPressed: _cardComplete && !purchase.isPaying ? _pay : null),
              OutlinedButton(onPressed: purchase.isPaying ? null : () => context.go('/bon-cadeau'), child: const Text('Modifier le bon')),
            ],
          ),
        ],
      ),
    );
  }
}

/// « Merci, votre bon est en route » `/bon-cadeau/merci`, once the voucher is paid, aligned on the left: where it is
/// sent and what it holds, then where to go next, the creator beside it. The route leads to the form when no voucher
/// was paid.
class GiftVoucherThanksPage extends ConsumerWidget {
  const GiftVoucherThanksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final sentTo = ref.watch(giftVoucherPurchaseProvider.select((purchase) => purchase.sentTo)) ?? '';
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          headingLevel: 1,
          child: Text('Merci, votre bon est en route', style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 28)),
        ),
        const SizedBox(height: 12),
        Text(
          'Il arrive par email à $sentTo dans quelques minutes, avec son code et un PDF à imprimer. '
          'Pensez à regarder vos courriers indésirables.',
          style: text.bodyLarge?.copyWith(color: Charte.muted),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 24,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: () => context.go('/balades'), child: const Text('Voir les balades')),
            UnderlinedLink(label: 'Offrir un autre bon', onTap: () => context.go('/bon-cadeau')),
          ],
        ),
      ],
    );
    return NarrowPurchasePage(
      title: 'Merci, votre bon est en route',
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: words),
                const SizedBox(width: 24),
                ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', height: 180)),
              ],
            )
          : words,
    );
  }
}
