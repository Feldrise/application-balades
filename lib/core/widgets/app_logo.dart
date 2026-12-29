import 'package:flutter/material.dart';

/// The logo of Balade EcoLogique, reduced to its display size.
class AppLogo extends StatelessWidget {
  /// The horizontal logo, as on the gift voucher: top bar, menu, footer, splash screen.
  const AppLogo({super.key, this.height = 40, this.width}) : _asset = 'assets/images/logo.webp';

  /// The round badge alone, for narrow places such as the sidebar of the Espace guide.
  const AppLogo.badge({super.key, this.height = 40, this.width}) : _asset = 'assets/images/logo-pastille.webp';

  final double? height;
  final double? width;
  final String _asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(_asset, height: height, width: width, fit: BoxFit.contain, semanticLabel: 'Balade EcoLogique');
  }
}
