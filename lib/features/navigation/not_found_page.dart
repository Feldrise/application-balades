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
      title: 'Page introuvable',
      children: [
        SizedBox(height: PublicLayout.sectionGap(context)),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Overline('Page introuvable'),
              const SizedBox(height: 8),
              Semantics(header: true, headingLevel: 1, child: Text('Cette page n\'existe pas', style: text.headlineLarge)),
              const SizedBox(height: 12),
              Text('Le lien est peut-être ancien. Le programme des balades vous attend.', style: text.bodyLarge),
              const SizedBox(height: 24),
              // As on the home page: browsing the programme is the way into booking
              CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
            ],
          ),
        ),
      ],
    );
  }
}
