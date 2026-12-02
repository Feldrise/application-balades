import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_balance_lookup.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// `/bon-cadeau/solde`, the address printed on the PDF: looks up a gift voucher from its code, without account, and
/// tells its balance, status and end of validity.
class GiftVoucherBalancePage extends StatelessWidget {
  const GiftVoucherBalancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Bon cadeau'),
        const SizedBox(height: 8),
        Text('Le solde de votre bon', style: text.headlineLarge?.copyWith(fontSize: wide ? 34 : 25)),
        const SizedBox(height: 10),
        Text('Saisissez le code inscrit sur le bon pour connaître son solde et sa date de validité.', style: text.bodyLarge?.copyWith(color: Charte.muted)),
      ],
    );

    return PublicPage(
      children: [
        SizedBox(height: wide ? 56 : 28),
        PublicGrid(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: 12),
                      ExcludeSemantics(child: Image.asset('assets/illustrations/homme-jumelles.webp', height: wide ? 170 : 110)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const VoucherBalanceLookup(),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ArrowLink(label: 'Offrir un bon cadeau', onTap: () => context.go('/bon-cadeau')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
