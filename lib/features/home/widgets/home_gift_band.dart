import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The gift voucher band of the home page, like a ticket: « Offrez une balade, ils choisiront la date », the amount in
/// the oval, three perks and « Offrir un bon cadeau », the woman with the basket spilling over it.
class HomeGiftBand extends StatelessWidget {
  const HomeGiftBand({super.key});

  static const _perks = ['Le montant de votre choix', 'Valable 12 mois, sur toutes les balades avec paiement en ligne', 'Reçu en PDF, prêt à imprimer'];
  static const _basket = 'assets/illustrations/femme-panier.webp';

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final style = Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: wide ? 40 : 28);
    final title = Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Offrez une balade, ils choisiront '),
          highlighted('la date', style),
        ],
      ),
      style: style,
    );
    final perks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final perk in _perks)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.check, size: 18, color: Charte.shadowGreen),
                ),
                const SizedBox(width: 8),
                Flexible(child: Text(perk, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 15.5))),
              ],
            ),
          ),
      ],
    );
    final offer = CallToActionButton(label: 'Offrir un bon cadeau', icon: Icons.card_giftcard, onPressed: () => context.go('/bon-cadeau'));

    if (wide) {
      return TicketBand(
        child: PublicGrid(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: -10, bottom: -14, child: ExcludeSemantics(child: Image.asset(_basket, height: 330))),
              Padding(
                padding: const EdgeInsets.only(left: 300, top: 56, bottom: 56),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [const GiftSticker(), const SizedBox(height: 16), title, const SizedBox(height: 28), offer],
                      ),
                    ),
                    const SizedBox(width: 40),
                    SizedBox(
                      width: 340,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PriceOval(amount: 40, caption: 'EX.', width: 150),
                          const SizedBox(height: 30),
                          perks,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return TicketBand(
      child: PublicGrid(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(right: -6, bottom: 0, child: ExcludeSemantics(child: Image.asset(_basket, height: 150))),
            Padding(
              padding: const EdgeInsets.only(top: 36, bottom: 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(padding: EdgeInsets.only(right: 110), child: GiftSticker()),
                  const SizedBox(height: 14),
                  Padding(padding: const EdgeInsets.only(right: 100), child: title),
                  const SizedBox(height: 22),
                  perks,
                  const SizedBox(height: 18),
                  offer,
                ],
              ),
            ),
            const Positioned(right: 0, top: 30, child: PriceOval(amount: 40, caption: 'EX.', width: 96)),
          ],
        ),
      ),
    );
  }
}
