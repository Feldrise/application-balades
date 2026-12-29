import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/scene.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// Nothing to show, but always something to do: a small scene, a title that says what happens, a sentence that helps to
/// go on, and an [action], two at most. Aligned on the left, in place of what is missing. A page of its own when
/// [isPage], its title then being the one of the page. A failure is no empty state: it takes a [Message].
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.living, required this.pose, required this.title, required this.message, required this.action, this.isPage = true});

  final Living living;
  final Pose pose;
  final String title;
  final String message;
  final Widget action;
  final bool isPage;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 608),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Scene(living: living, pose: pose, height: isPage ? 240 : 176, alignment: MainAxisAlignment.start),
        const SizedBox(height: Valeurs.espace16),
        if (isPage)
          PageHeading(title: title, lead: message)
        else ...[
          SectionHeading(title: title),
          const SizedBox(height: Valeurs.espace8),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
        ],
        const SizedBox(height: Valeurs.espace16),
        action,
      ],
    ),
  );
}
