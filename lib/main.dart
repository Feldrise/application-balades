import 'package:balade/core/configure_url_strategy_stub.dart'
    if (dart.library.html) 'package:balade/core/configure_url_strategy_web.dart';
import 'package:balade/core/font_licenses.dart';
import 'package:balade/core/widgets/splash_screen.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/routed_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl_standalone.dart';
import 'themes/theme.dart';

Future<void> main() async {
  configureUrlStrategy();

  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  await findSystemLocale();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  static final _theme = appTheme();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(authenticationProvider.notifier).init(shouldFakeDelay: false),

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        return RoutedApp(theme: _theme);
      },
    );
  }
}
