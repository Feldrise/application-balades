import 'package:balade/core/widgets/loading.dart';
import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/constants.dart';
import 'package:balade/core/widgets/loading_overlay.dart';
import 'package:balade/features/guides/dialogs/edit_guide_dialog.dart';
import 'package:balade/features/guides/guides_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:flutter/material.dart';

class GuideSmallCard extends StatelessWidget {
  const GuideSmallCard({super.key, required this.guideId, this.onRemove, this.onGuideEdited});

  final int guideId;

  final VoidCallback? onRemove;
  final VoidCallback? onGuideEdited;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FutureBuilder(
          future: GuidesService.instance.fetchGuide(guideId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Loading());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return const Text('Impossible de charger ce guide.');
            }

            final Guide guide = snapshot.data!;

            final text = Theme.of(context).textTheme;
            final certification = guide.certificationLevel;
            final who = Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Valeurs.couleurFond,
                  backgroundImage: guide.avatar != null && guide.avatar!.isNotEmpty ? NetworkImage("$kBaseUrl/uploads/guide/$guideId/${guide.avatar!}") : null,
                  child: guide.avatar == null || guide.avatar!.isEmpty ? Icon(LucideIcons.user, color: Theme.of(context).colorScheme.primary, size: 20) : null,
                ),
                const SizedBox(width: Valeurs.espace12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CleanBreaks(
                        child: Text('${guide.firstName} ${guide.lastName}', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      if (certification != null)
                        Row(
                          children: [
                            Icon(kCertificationLevelIcons[certification], size: 16, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: Valeurs.espace4),
                            Flexible(
                              child: Text(
                                kCertificationLevelLabels[certification] ?? '',
                                style: text.labelSmall?.copyWith(color: Theme.of(context).colorScheme.primary),
                              ),
                            ),
                          ],
                        ),
                      if (guide.specialties != null && guide.specialties!.isNotEmpty) Text(guide.specialties!, style: text.labelSmall),
                    ],
                  ),
                ),
              ],
            );
            final gestures = [
              if (onGuideEdited != null)
                IconButton(
                  onPressed: () async {
                    final result = await showDialog(
                      context: context,
                      builder: (context) => LoadingOverlay(child: EditGuideDialog(guideId: guideId)),
                    );
                    if (result == true && onGuideEdited != null) {
                      onGuideEdited!();
                    }
                  },
                  icon: const Icon(LucideIcons.pencil),
                  tooltip: 'Modifier ce guide',
                ),
              if (onRemove != null) IconButton(onPressed: onRemove, icon: const Icon(LucideIcons.x), tooltip: 'Retirer ce guide'),
            ];
            // With a large text, the buttons go under the name rather than squeezing it
            return narrowForText(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      who,
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: gestures),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: who),
                      ...gestures,
                    ],
                  );
          },
        ),
      ),
    );
  }
}
