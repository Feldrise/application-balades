import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The next balade of the guide [guideId] among [upcoming] (soonest first), full or not: a full one keeps its waiting
/// list open. Null without any.
Ramble? nextRambleOf(int guideId, List<Ramble> upcoming) => upcoming.where((ramble) => ramble.guides.any((guide) => guide.id == guideId)).firstOrNull;

/// The guides presented by the site, three cards side by side on desktop, one under the other on a phone: the portrait,
/// the name, the specialities, the presentation and the next balade in one sentence, found by the identifier of the
/// guide; « Pas de date au programme pour l'instant » without any.
class HomeGuides extends StatelessWidget {
  const HomeGuides({super.key, required this.upcoming});

  /// The balades to come, soonest first; empty while loading or when the loading failed.
  final List<Ramble>? upcoming;

  @override
  Widget build(BuildContext context) {
    final guides = [
      for (final MapEntry(key: id, value: guide) in presentedGuides.entries)
        _Guide(guide: guide, known: upcoming != null, next: nextRambleOf(id, upcoming ?? const [])),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeading(title: 'Trois guides, trois façons de raconter le vivant'),
        const SizedBox(height: Valeurs.espace16),
        if (PublicLayout.isWide(context))
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, guide) in guides.indexed) ...[if (i > 0) const SizedBox(width: Valeurs.espace24), Expanded(child: guide)],
              ],
            ),
          )
        else
          for (final (i, guide) in guides.indexed) ...[if (i > 0) const SizedBox(height: Valeurs.espace24), guide],
      ],
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide({required this.guide, required this.known, required this.next});

  final PresentedGuide guide;

  /// Whether the programme loaded: until then, nobody can tell that the guide has no date.
  final bool known;
  final Ramble? next;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PublicBlock(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(Valeurs.coinBloc)),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(guide.photo, fit: BoxFit.cover, alignment: const Alignment(0, -0.56), semanticLabel: 'Portrait de ${guide.name}'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Valeurs.espace24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, headingLevel: 3, child: Text(guide.name, style: text.titleLarge)),
                const SizedBox(height: Valeurs.espace8),
                Text(topicsLine(guide.topics), style: text.titleMedium),
                const SizedBox(height: Valeurs.espace8),
                Text(guide.pitch, style: text.bodyLarge),
                if (known) ...[
                  const SizedBox(height: Valeurs.espace8),
                  next == null ? Text('Pas de date au programme pour l\'instant.', style: text.bodySmall) : _NextRamble(guide: guide, ramble: next!),
                ],
              ],
            ),
          ),
        ],
      ),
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
    final when = date == null ? '' : ', ${dayInSentence(date)}';
    final full = ramble.isFull ? ', complète' : '';
    return Semantics(
      container: true,
      link: true,
      label: 'Sa prochaine balade, avec ${guide.name} : ${ramble.title}$when${ramble.isFull ? ', complète, liste d\'attente' : ''}',
      child: FocusRing(
        gap: 0,
        child: InkWell(
          onTap: () => context.go('/balades/${ramble.id}'),
          child: ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Sa prochaine balade : '),
                  TextSpan(
                    text: ramble.title,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Valeurs.couleurVert,
                      decoration: TextDecoration.underline,
                      decorationColor: Valeurs.couleurVert,
                    ),
                  ),
                  TextSpan(text: '$when$full.'),
                ],
              ),
              style: text.bodyLarge,
            ),
          ),
        ),
      ),
    );
  }
}
