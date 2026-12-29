import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// A page of the purchase of a gift voucher around [child], narrow and centred, with the footer.
class NarrowPurchasePage extends StatelessWidget {
  const NarrowPurchasePage({super.key, required this.child, this.title});

  final Widget child;

  /// The name of the page in the browser tab, see [PublicPage.title].
  final String? title;

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      title: title,
      children: [
        SizedBox(height: PublicLayout.top(context)),
        PublicGrid(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PublicColumns.asideWidth + 2 * Valeurs.espace64 + Valeurs.espace48),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}
