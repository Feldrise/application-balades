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

/// The guides presented by the site, in three columns of portraits on desktop (a portrait beside the words on a
/// phone), each with its specialities, its name, its presentation and its next balade in one sentence, found by the
/// identifier of the guide; « Pas de date au programme pour l'instant » without any.
class HomeGuides extends StatelessWidget {
  const HomeGuides({super.key, required this.upcoming});

  /// The balades to come, soonest first; empty while loading or when the loading failed.
  final List<Ramble> upcoming;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final guides = [for (final MapEntry(key: id, value: guide) in presentedGuides.entries) _Guide(guide: guide, next: nextRambleOf(id, upcoming))];
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Trois guides, trois façons de raconter le vivant'),
          SizedBox(height: wide ? 40 : 24),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, guide) in guides.indexed) ...[if (i > 0) const SizedBox(width: 40), Expanded(child: guide)],
              ],
            )
          else
            for (final (i, guide) in guides.indexed) ...[if (i > 0) const SizedBox(height: 36), guide],
        ],
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide({required this.guide, required this.next});

  final PresentedGuide guide;
  final Ramble? next;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(wide ? 14 : 10),
      child: Image.asset(guide.photo, fit: BoxFit.cover, semanticLabel: 'Portrait de ${guide.name}'),
    );
    final name = Text(guide.name, style: text.headlineMedium?.copyWith(fontSize: wide ? 26 : 22));
    final topics = Text(topicsLine(guide.topics), style: text.labelLarge?.copyWith(fontSize: 15, color: Charte.shadowGreen));
    final rest = [
      SizedBox(height: wide ? 10 : 8),
      Text(guide.pitch, style: text.bodyLarge?.copyWith(color: Charte.muted)),
      const SizedBox(height: 14),
      next == null
          ? Text(
              'Pas de date au programme pour l\'instant.',
              style: text.bodyMedium?.copyWith(color: Charte.muted, fontStyle: FontStyle.italic),
            )
          : _NextRamble(guide: guide, ramble: next!),
    ];

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 110,
                child: AspectRatio(aspectRatio: 4 / 5, child: photo),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, const SizedBox(height: 4), topics]),
              ),
            ],
          ),
          ...rest,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 4 / 5, child: photo),
        const SizedBox(height: 18),
        name,
        const SizedBox(height: 2),
        topics,
        ...rest,
      ],
    );
  }
}

/// « Sa prochaine balade : Initiation à la cueillette, samedi 5 décembre. », the title a link to its page.
class _NextRamble extends StatelessWidget {
  const _NextRamble({required this.guide, required this.ramble});

  final PresentedGuide guide;
  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final when = date == null ? '' : ', ${dayLong(date).toLowerCase()}';
    final full = ramble.isFull ? ', complète' : '';
    return Semantics(
      link: true,
      label: 'Sa prochaine balade, avec ${guide.name} : ${ramble.title}$when${ramble.isFull ? ', complète, liste d\'attente' : ''}',
      excludeSemantics: true,
      child: FocusRing(
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: () => context.go('/balades/${ramble.id}'),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Sa prochaine balade : '),
                TextSpan(
                  text: ramble.title,
                  style: text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Charte.shadowGreen,
                    decoration: TextDecoration.underline,
                    decorationColor: Charte.shadowGreen,
                  ),
                ),
                TextSpan(text: '$when$full.'),
              ],
            ),
            style: text.bodyLarge,
          ),
        ),
      ),
    );
  }
}
