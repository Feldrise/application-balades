import 'package:flutter/material.dart';

/// The logo of Balade EcoLogique, reduced to its display size.
class AppLogo extends StatelessWidget {
  /// The horizontal logo, as on the gift voucher: top bar, menu, footer, splash screen.
  const AppLogo({super.key, this.height = 40, this.width}) : _asset = 'assets/images/logo.webp', _ratio = 480 / 141;

  /// The round badge alone, for narrow places such as the sidebar of the Espace guide.
  const AppLogo.badge({super.key, this.height = 40, this.width}) : _asset = 'assets/images/logo-pastille.webp', _ratio = 183 / 128;

  final double? height;
  final double? width;
  final String _asset;

  /// Of the picture: the logo takes its place before it is loaded, for nothing to move around it.
  final double _ratio;

  @override
  Widget build(BuildContext context) {
    return Image.asset(_asset, height: height ?? width! / _ratio, width: width ?? height! * _ratio, fit: BoxFit.contain, semanticLabel: 'Balade EcoLogique');
  }
}
