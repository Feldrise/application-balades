import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shown for an address that does not exist, e.g. an old link.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PublicPage(
      children: [
        SizedBox(height: PublicLayout.sectionGap(context)),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Overline('Page introuvable'),
              const SizedBox(height: 8),
              Text('Cette page n\'existe pas', style: text.headlineLarge),
              const SizedBox(height: 12),
              Text('Le lien est peut-être ancien. Le programme des balades vous attend.', style: text.bodyLarge),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => context.go('/balades'), child: const Text('Voir les balades')),
            ],
          ),
        ),
      ],
    );
  }
}
