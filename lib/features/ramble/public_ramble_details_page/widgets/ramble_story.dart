import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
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
    final practical = [
      if (ramble.meetingPoint?.trim().isNotEmpty == true) ('Rendez-vous', ramble.meetingPoint!.trim(), Icons.place_outlined),
      if (ramble.equipmentNeeded?.trim().isNotEmpty == true) ('À prévoir', ramble.equipmentNeeded!.trim(), Icons.backpack_outlined),
      if (ramble.prerequisites?.trim().isNotEmpty == true) ('Bon à savoir', ramble.prerequisites!.trim(), Icons.info_outline),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ramble.description?.trim().isNotEmpty == true) ...[
          const _Heading(overline: 'Ce que vous allez découvrir', title: 'La balade'),
          const SizedBox(height: 12),
          Text(ramble.description!.trim(), style: text.bodyLarge?.copyWith(fontSize: wide ? 17 : 16, height: 1.65)),
          const SizedBox(height: 40),
        ],
        if (practical.isNotEmpty) ...[
          const _Heading(overline: 'Avant de partir', title: 'Infos pratiques'),
          const SizedBox(height: 4),
          for (final (label, value, icon) in practical) _PracticalLine(label: label, value: value, icon: icon),
          const SizedBox(height: 40),
        ],
        if (ramble.guides.isNotEmpty) ...[
          _Heading(overline: 'Qui vous accompagne', title: ramble.guides.length > 1 ? 'Vos guides' : 'Votre guide'),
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
  const _Heading({required this.overline, required this.title});

  final String overline;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Overline(overline),
        const SizedBox(height: 6),
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22)),
      ],
    );
  }
}

class _PracticalLine extends StatelessWidget {
  const _PracticalLine({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Charte.iconGreen, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleSmall),
                const SizedBox(height: 4),
                Text(value, style: text.bodyMedium?.copyWith(color: Charte.muted)),
              ],
            ),
          ),
        ],
      ),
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
      borderRadius: BorderRadius.circular(18),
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
              if (guide.topics.isNotEmpty) ...[Overline(guide.topics), const SizedBox(height: 6)],
              Text(guide.fullName, style: text.titleLarge?.copyWith(fontSize: wide ? 26 : 20)),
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
      decoration: BoxDecoration(color: Charte.cream, borderRadius: BorderRadius.circular(16)),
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
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => context.go('/bon-cadeau'),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Offrir un bon cadeau'),
                ),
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
