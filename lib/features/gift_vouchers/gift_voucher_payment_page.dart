import 'package:balade/features/gift_vouchers/gift_voucher_purchase.dart';
import 'package:balade/features/gift_vouchers/widgets/purchase_kit.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/themes/valeurs.dart';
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

    final text = Theme.of(context).textTheme;
    final amount = payment.amount ~/ 100;
    const gap = SizedBox(height: Valeurs.espace24);
    return NarrowPurchasePage(
      title: 'Plus qu\'à payer',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(title: 'Plus qu\'à payer'),
          gap,
          VoucherPreview(amount: amount, beneficiary: purchase.beneficiary, buyer: purchase.buyerName, message: purchase.message),
          const SizedBox(height: Valeurs.espace12),
          Text('Envoyé à ${purchase.buyerEmail.trim()} dès le paiement confirmé.', style: text.bodySmall),
          gap,
          PublicBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeading(title: 'Carte bancaire'),
                const SizedBox(height: Valeurs.espace16),
                ref
                    .read(cardPaymentsProvider)
                    .cardField(publishableKey: payment.publishableKey, onChanged: (complete) => setState(() => _cardComplete = complete)),
                if (purchase.paymentError != null) ...[const SizedBox(height: Valeurs.espace16), Message(purchase.paymentError!, kind: MessageKind.error)],
                const SizedBox(height: Valeurs.espace16),
                Wrap(
                  spacing: Valeurs.espace24,
                  runSpacing: Valeurs.espace12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CallToActionButton(
                      label: purchase.isPaying ? 'Paiement en cours…' : 'Payer $amount\u00a0€',
                      onPressed: _cardComplete && !purchase.isPaying ? _pay : null,
                    ),
                    UnderlinedLink(label: 'Modifier le bon', onTap: purchase.isPaying ? null : () => context.go('/bon-cadeau')),
                  ],
                ),
                if (!_cardComplete) ...[const SizedBox(height: Valeurs.espace8), Text('Complétez d\'abord les champs de la carte.', style: text.bodySmall)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// « Merci, votre bon est en route » `/bon-cadeau/merci`, once the voucher is paid: a scene, where it is sent and what
/// it holds, then where to go next. The route leads to the form when no voucher was paid.
class GiftVoucherThanksPage extends ConsumerWidget {
  const GiftVoucherThanksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentTo = ref.watch(giftVoucherPurchaseProvider.select((purchase) => purchase.sentTo)) ?? '';
    return PublicPage(
      title: 'Merci, votre bon est en route',
      children: [
        PublicGrid(
          child: PublicOpening(
            scene: const Scene(living: Living.deer, pose: Pose.dos, height: 270),
            words: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeading(
                  title: 'Merci, votre bon est en route',
                  lead:
                      'Il arrive par email à $sentTo dans quelques minutes, avec son code et un PDF à imprimer. '
                      'Pensez à regarder vos courriers indésirables.',
                ),
                const SizedBox(height: Valeurs.espace24),
                Wrap(
                  spacing: Valeurs.espace24,
                  runSpacing: Valeurs.espace12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton(onPressed: () => context.go('/balades'), child: const Text('Voir les balades')),
                    UnderlinedLink(label: 'Offrir un autre bon', onTap: () => context.go('/bon-cadeau')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
