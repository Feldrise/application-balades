import 'package:balade/core/motion.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_balance_lookup.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// `/bon-cadeau/solde`, the address printed on the PDF: looks up a gift voucher from its code, without account, and
/// tells its balance, status and end of validity; then the subscription to the newsletter, scrolled to at
/// `#newsletter`, the link of the email sending the voucher.
class GiftVoucherBalancePage extends StatefulWidget {
  const GiftVoucherBalancePage({super.key, this.showNewsletter = false});

  /// The fragment of the address that scrolls down to the subscription to the newsletter.
  static const newsletterAnchor = 'newsletter';

  /// Scrolls down to the subscription to the newsletter once the page is shown.
  final bool showNewsletter;

  @override
  State<GiftVoucherBalancePage> createState() => _GiftVoucherBalancePageState();
}

class _GiftVoucherBalancePageState extends State<GiftVoucherBalancePage> {
  final _newsletter = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.showNewsletter) bringIntoView(_newsletter);
  }

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      title: 'Le solde de votre bon',
      children: [
        SizedBox(height: PublicLayout.top(context)),
        PublicGrid(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageHeading(
                    title: 'Le solde de votre bon',
                    lead: 'Saisissez le code inscrit sur le bon pour connaître son solde et sa date de validité.',
                  ),
                  const SizedBox(height: Valeurs.espace24),
                  const PublicBlock(child: VoucherBalanceLookup()),
                  const SizedBox(height: Valeurs.espace8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: UnderlinedLink(label: 'Offrir un bon cadeau', onTap: () => context.go('/bon-cadeau')),
                  ),
                  const SizedBox(height: Valeurs.espace48),
                  NewsletterSignup(key: _newsletter),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
