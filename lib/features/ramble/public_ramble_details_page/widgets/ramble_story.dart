import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// What follows the booking on the balade page, in a column and without cards: « La balade », « Infos pratiques »,
/// then the guides; on a phone, the « Pour offrir ? » box at the end.
class RambleStory extends StatelessWidget {
  const RambleStory({super.key, required this.ramble, required this.wide});

  final Ramble ramble;
  final bool wide;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ramble.description?.trim().isNotEmpty == true) ...[
          const _Heading(title: 'La balade'),
          const SizedBox(height: 12),
          Text(ramble.description!.trim(), style: text.bodyLarge?.copyWith(fontSize: wide ? 17 : 16, height: 1.65)),
          const SizedBox(height: 40),
        ],
        if (practical.isNotEmpty) ...[
          const _Heading(title: 'Infos pratiques'),
          const SizedBox(height: 16),
          for (final (i, (label, value)) in practical.indexed) _PracticalLine(label: label, value: value, last: i == practical.length - 1, wide: wide),
          const SizedBox(height: 40),
        ],
        if (ramble.guides.isNotEmpty) ...[
          _Heading(title: ramble.guides.length > 1 ? 'Vos guides' : 'Votre guide'),
          const SizedBox(height: 18),
          for (final guide in ramble.guides)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _GuideBlock(guide: guide, wide: wide),
            ),
        ],
        if (!wide) ...[const SizedBox(height: 8), const _GiftNudge()],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(header: true, headingLevel: 2, child: Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24)));
  }
}

/// A row of « Infos pratiques »: the label on the left, the value on the right, between hairlines. On a phone, the
/// label above the value.
class _PracticalLine extends StatelessWidget {
  const _PracticalLine({required this.label, required this.value, required this.last, required this.wide});

  final String label;
  final String value;
  final bool last;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = Text(label, style: text.titleMedium);
    final content = Text(value, style: text.bodyLarge?.copyWith(color: Charte.muted));
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: Charte.line),
          bottom: last ? const BorderSide(color: Charte.line) : BorderSide.none,
        ),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 150, child: name),
                const SizedBox(width: 16),
                Expanded(child: content),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, const SizedBox(height: 4), content]),
    );
  }
}

/// A guide at length: the portrait, the specialities, the name and the presentation.
class _GuideBlock extends StatelessWidget {
  const _GuideBlock({required this.guide, required this.wide});

  final Guide guide;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final photo = guide.presentation?.photo;
    final avatar = guideAvatarUrl(guide);
    const placeholder = ColoredBox(
      color: Charte.paleGreen,
      child: Center(child: Icon(Icons.person, color: Charte.iconGreen, size: 40)),
    );
    final portrait = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: wide ? 200 : 104,
        height: wide ? 240 : 128,
        child: photo != null
            ? Image.asset(photo, fit: BoxFit.cover, semanticLabel: 'Portrait de ${guide.fullName}')
            : avatar != null
            ? Image.network(avatar, fit: BoxFit.cover, webHtmlElementStrategy: WebHtmlElementStrategy.fallback, errorBuilder: (_, _, _) => placeholder)
            : placeholder,
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        portrait,
        SizedBox(width: wide ? 32 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(guide.fullName, style: text.headlineSmall?.copyWith(fontSize: wide ? 26 : 21)),
              if (guide.topics.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(guide.topics, style: text.labelLarge?.copyWith(fontSize: 15, color: Charte.shadowGreen)),
              ],
              if (guide.pitch.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  guide.pitch,
                  style: text.bodyMedium?.copyWith(color: Charte.muted, fontSize: wide ? 16 : 14.5),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The cream box « Pour offrir ? » with the woman with a basket, on a phone.
class _GiftNudge extends StatelessWidget {
  const _GiftNudge();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: BoxDecoration(color: Charte.cream, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pour offrir\u00a0?', style: text.titleLarge?.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text('Un bon cadeau du montant de votre choix, valable 12 mois : ils choisiront la date.', style: text.bodySmall),
                const SizedBox(height: 6),
                UnderlinedLink(label: 'Offrir un bon cadeau', onTap: () => context.go('/bon-cadeau')),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset('assets/illustrations/femme-panier.webp', height: 96, semanticLabel: 'Une femme au panier'),
        ],
      ),
    );
  }
}
