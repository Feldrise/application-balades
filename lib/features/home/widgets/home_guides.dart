import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The next balade of the guide [guideId] among [upcoming] (soonest first), full or not: a full one keeps its waiting
/// list open. Null without any.
Ramble? nextRambleOf(int guideId, List<Ramble> upcoming) => upcoming.where((ramble) => ramble.guides.any((guide) => guide.id == guideId)).firstOrNull;

/// The guides presented by the site, staggered (the photo on one side, then on the other), each with its specialities,
/// its name, its presentation and « Sa prochaine balade », found by the identifier of the guide.
class HomeGuides extends StatelessWidget {
  const HomeGuides({super.key, required this.upcoming});

  /// The balades to come, soonest first; empty while loading or when the loading failed.
  final List<Ramble> upcoming;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(overline: 'Vos guides', title: 'Trois guides, trois façons de raconter le vivant'),
          SizedBox(height: wide ? 56 : 32),
          for (final (i, MapEntry(key: id, value: guide)) in presentedGuides.entries.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: wide ? 72 : 48),
              child: _GuideRow(guide: guide, next: nextRambleOf(id, upcoming), flip: i.isOdd),
            ),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.guide, required this.next, required this.flip});

  final PresentedGuide guide;
  final Ramble? next;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(wide ? 24 : 20),
      child: Image.asset(guide.photo, fit: BoxFit.cover, semanticLabel: 'Portrait de ${guide.name}'),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Overline(guide.topics.join(' · ')),
        const SizedBox(height: 10),
        Text(guide.name, style: text.headlineLarge?.copyWith(fontSize: wide ? 32 : 24)),
        const SizedBox(height: 12),
        Text(
          guide.pitch,
          style: text.bodyLarge?.copyWith(fontSize: wide ? 17 : 15.5, color: Charte.muted),
        ),
        if (next != null) ...[const SizedBox(height: 22), _NextRamble(guide: guide, ramble: next!)],
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: flip ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          FractionallySizedBox(
            widthFactor: 0.78,
            child: AspectRatio(aspectRatio: 4 / 5, child: photo),
          ),
          const SizedBox(height: 20),
          words,
        ],
      );
    }
    final picture = SizedBox(width: 380, height: 460, child: photo);
    return Padding(
      padding: EdgeInsets.only(right: flip ? 60 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: flip
            ? [const SizedBox(width: 90), Expanded(child: words), const SizedBox(width: 72), picture]
            : [picture, const SizedBox(width: 72), Expanded(child: words), const SizedBox(width: 90)],
      ),
    );
  }
}

/// « Sa prochaine balade · SAM 19 DÉC », its cover and title, opening its page.
class _NextRamble extends StatelessWidget {
  const _NextRamble({required this.guide, required this.ramble});

  final PresentedGuide guide;
  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    return Semantics(
      button: true,
      label:
          'Sa prochaine balade, avec ${guide.name} : ${ramble.title}, ${date == null ? '' : '${dayLong(date)} à ${ramble.hourText}'}'
          '${ramble.isFull ? ', complète, liste d\'attente' : ''}',
      excludeSemantics: true,
      child: FocusRing(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: Charte.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.go('/balades/${ramble.id}'),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Charte.line),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(10)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ['Sa prochaine balade', if (date != null) dayShort(date), if (ramble.isFull) 'complète'].join(' · '),
                          style: text.labelMedium?.copyWith(fontSize: 12.5, color: Charte.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(ramble.title, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Charte.shadowGreen),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
