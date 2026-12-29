import 'package:balade/core/constants.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The avatar [guide] gave to the API, or null without one.
String? guideAvatarUrl(Guide guide) => guide.avatar?.isNotEmpty == true ? '$kBaseUrl/uploads/guide/${guide.id}/${guide.avatar}' : null;

/// « Vera Lorenzetti et Val Fortina »: the full names, joined.
String guideNames(List<Guide> guides) {
  final names = [for (final guide in guides) guide.fullName];
  return names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} et ${names.last}';
}

/// The portrait of a guide: the photo of the app for the guides presented by the site, else the avatar given to the
/// API, else the initials on the light background. Fills its box.
class GuidePhoto extends StatelessWidget {
  const GuidePhoto({super.key, required this.guide, this.semanticLabel});

  final Guide guide;

  /// « Portrait de Vera Lorenzetti » when the portrait stands alone; null beside the name.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final initials = ColoredBox(
      color: Valeurs.couleurFond,
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(Valeurs.espace8),
            child: ExcludeSemantics(
              child: Text(
                [guide.firstName, guide.lastName].where((name) => name.isNotEmpty).map((name) => name[0]).join(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
      ),
    );
    final photo = guide.presentation?.photo;
    final avatar = guideAvatarUrl(guide);
    // The face is near the top of the portraits
    const alignment = Alignment(0, -0.7);
    if (photo != null) {
      return Image.asset(photo, fit: BoxFit.cover, alignment: alignment, semanticLabel: semanticLabel, excludeFromSemantics: semanticLabel == null);
    }
    if (avatar == null) return initials;
    return Image.network(
      avatar,
      fit: BoxFit.cover,
      alignment: alignment,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) => initials,
    );
  }
}

/// The round portrait of a guide, beside their name.
class GuidePortrait extends StatelessWidget {
  const GuidePortrait({super.key, required this.guide, this.size = 44});

  final Guide guide;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: GuidePhoto(guide: guide),
    ),
  );
}

/// « Avec Vera Lorenzetti et Val Fortina », after their portraits.
class GuidesLine extends StatelessWidget {
  const GuidesLine({super.key, required this.guides});

  final List<Guide> guides;

  @override
  Widget build(BuildContext context) {
    if (guides.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        for (final guide in guides) ...[GuidePortrait(guide: guide), const SizedBox(width: Valeurs.espace8)],
        const SizedBox(width: Valeurs.espace4),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Avec '),
                TextSpan(text: guideNames(guides), style: text.titleMedium),
              ],
            ),
            style: text.bodyLarge,
          ),
        ),
      ],
    );
  }
}
