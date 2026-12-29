import 'package:balade/features/admin/design/design.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminAccessDeniedPage extends StatelessWidget {
  const AdminAccessDeniedPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Also shown outside the shell of the Espace guide, which brings the theme
    return Theme(
      data: managementTheme(Theme.of(context), wide: ManagementBreakpoints.isDesktop(context)),
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Valeurs.espace16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ManagementPanel(
                children: [
                  ManagementEmptyState(
                    title: 'Accès refusé',
                    message: 'Vous n\'avez pas les droits nécessaires pour accéder à cette zone.',
                    action: FilledButton(onPressed: () => context.go('/'), child: const Text('Retour à l\'accueil')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
