import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// A page of the purchase of a gift voucher around [child], narrow and centred, with the footer.
class NarrowPurchasePage extends StatelessWidget {
  const NarrowPurchasePage({super.key, required this.child, this.title});

  final Widget child;

  /// The name of the page in the browser tab, see [PublicPage.title].
  final String? title;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    return PublicPage(
      title: title,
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
}

/// What went wrong, or why the purchase cannot be made, in dark red; announced by screen readers as soon as it shows.
class PurchaseNotice extends StatelessWidget {
  const PurchaseNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: ReservationNotice(icon: Icons.info_outline, color: Charte.darkRed, message: message),
  );
}
