import 'package:balade/core/constants.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The avatar [guide] gave to the API, or null without one.
String? guideAvatarUrl(Guide guide) => guide.avatar?.isNotEmpty == true ? '$kBaseUrl/uploads/guide/${guide.id}/${guide.avatar}' : null;

/// The round portrait of a guide: the photo of the app for the guides presented by the site, else the avatar given to
/// the API, else a pale green disc.
class GuidePortrait extends StatelessWidget {
  const GuidePortrait({super.key, required this.guide, this.size = 32});

  final Guide guide;
  final double size;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: Charte.paleGreen,
      child: Icon(Icons.person, color: Charte.iconGreen),
    );
    final photo = guide.presentation?.photo;
    final avatar = guideAvatarUrl(guide);
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: photo != null
            ? Image.asset(photo, fit: BoxFit.cover)
            : avatar != null
            ? Image.network(avatar, fit: BoxFit.cover, webHtmlElementStrategy: WebHtmlElementStrategy.fallback, errorBuilder: (_, _, _) => placeholder)
            : placeholder,
      ),
    );
  }
}

/// « Avec Vera et Val », after their overlapping portraits. [fullNames] gives « Avec Vera Lorenzetti ».
class GuidesLine extends StatelessWidget {
  const GuidesLine({super.key, required this.guides, this.size = 28, this.fullNames = false, this.style});

  final List<Guide> guides;
  final double size;
  final bool fullNames;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (guides.isEmpty) return const SizedBox.shrink();
    final names = [for (final guide in guides) fullNames ? guide.fullName : guide.firstName];
    final label = names.length == 1 ? 'Avec ${names.single}' : 'Avec ${names.sublist(0, names.length - 1).join(', ')} et ${names.last}';
    final step = size * 0.6;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size + (guides.length - 1) * step,
          height: size,
          child: Stack(
            children: [
              for (final (i, guide) in guides.indexed)
                Positioned(
                  left: i * step,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Charte.surface, width: 2),
                    ),
                    child: GuidePortrait(guide: guide, size: size - 4),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, style: style ?? Theme.of(context).textTheme.labelLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
