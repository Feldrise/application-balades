import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// What one reads about a balade: « La balade », « Infos pratiques », then the guides, each in its white block.
class RambleStory extends StatelessWidget {
  const RambleStory({super.key, required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final meeting = [?ramble.meetingPoint?.trim(), ?ramble.location?.trim()].where((part) => part.isNotEmpty).join(', ');
    final length = [?ramble.durationText, ?rambleDifficultyLabels[ramble.difficulty]?.toLowerCase()].join(', ');
    final practical = [
      if (meeting.isNotEmpty) ('Rendez-vous', capitalized(meeting)),
      if (length.isNotEmpty) ('Durée', capitalized(length)),
      if (ramble.equipmentNeeded?.trim().isNotEmpty == true) ('À prévoir', ramble.equipmentNeeded!.trim()),
      if (ramble.prerequisites?.trim().isNotEmpty == true) ('Bon à savoir', ramble.prerequisites!.trim()),
    ];
    final description = ramble.description?.trim() ?? '';
    final parts = [
      if (description.isNotEmpty)
        PublicBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(title: 'La balade'),
              const SizedBox(height: Valeurs.espace12),
              Text(description, style: text.bodyLarge),
            ],
          ),
        ),
      if (practical.isNotEmpty)
        PublicBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(title: 'Infos pratiques'),
              for (final (label, value) in practical) _PracticalLine(label: label, value: value),
            ],
          ),
        ),
      if (ramble.guides.isNotEmpty) ...[
        SectionHeading(title: ramble.guides.length > 1 ? 'Vos guides' : 'Votre guide'),
        for (final guide in ramble.guides) _GuideBlock(guide: guide),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[if (i > 0) SizedBox(height: parts[i - 1] is SectionHeading ? Valeurs.espace12 : Valeurs.espace24), part],
      ],
    );
  }
}

/// A line of « Infos pratiques »: the word, then what it says, beside it or under it when the room is missing.
class _PracticalLine extends StatelessWidget {
  const _PracticalLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = Text(label, style: text.titleMedium);
    final content = Text(value, style: text.bodyLarge);
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace16),
      child: MergeSemantics(
        child: PublicLayout.isWide(context)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: MediaQuery.textScalerOf(context).scale(136), child: name),
                  const SizedBox(width: Valeurs.espace24),
                  Expanded(child: content),
                ],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, content]),
      ),
    );
  }
}

/// A guide at length: the portrait beside the name, the specialities and the presentation; above them when the room is
/// missing.
class _GuideBlock extends StatelessWidget {
  const _GuideBlock({required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final portrait = ClipRRect(
      borderRadius: BorderRadius.circular(Valeurs.coinVignette),
      child: SizedBox(
        width: 128,
        height: 171,
        child: GuidePhoto(guide: guide, semanticLabel: 'Portrait de ${guide.fullName}'),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, headingLevel: 3, child: Text(guide.fullName, style: text.titleLarge)),
        if (guide.topics.isNotEmpty) ...[const SizedBox(height: Valeurs.espace8), Text(guide.topics, style: text.titleMedium)],
        if (guide.pitch.isNotEmpty) ...[const SizedBox(height: Valeurs.espace8), Text(guide.pitch, style: text.bodyLarge)],
      ],
    );
    return PublicBlock(
      child: PublicLayout.isWide(context)
          ? Row(
              children: [
                portrait,
                const SizedBox(width: Valeurs.espace24),
                Expanded(child: words),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                portrait,
                const SizedBox(height: Valeurs.espace24),
                words,
              ],
            ),
    );
  }
}
