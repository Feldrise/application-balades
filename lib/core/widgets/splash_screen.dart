import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// Shown while the session is restored: the same logo on the same background as the loading screen of
/// `web/index.html`, so nothing jumps when Flutter takes over.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Charte.background,
      child: Center(child: AppLogo(height: 56)),
    );
  }
}
