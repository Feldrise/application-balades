// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Petites briques partagées par les variantes :
// photo, mention « à titre d'exemple », frise de la saison, alerte « programme 2027 », ligne de couverture 2026.
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/prototype/hors_saison/saison_2026.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// Une photo de balade 2026, coins arrondis, avec une légende facultative en surimpression.
class Photo2026 extends StatelessWidget {
  const Photo2026(this.asset, {super.key, this.radius = 16, this.caption});

  final String asset;
  final double radius;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover),
          if (caption != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xcc0d1a10)]),
                ),
                child: Text(
                  caption!,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// « Balades proposées en 2026, à titre d'exemple. Le programme 2027 sera différent, dans le même esprit. »
class ExampleNotice extends StatelessWidget {
  const ExampleNotice({super.key, this.text = 'Balades proposées en 2026, à titre d\'exemple. Le programme 2027 sera différent, dans le même esprit.'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.history, size: 16, color: Charte.muted),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Charte.muted, fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }
}

/// Un petit badge : « Bon accepté en 2026 » ou « Payée sur place en 2026 ».
class OnlineBadge extends StatelessWidget {
  const OnlineBadge({super.key, required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: online ? Charte.paleGreen : Charte.spentBackground, borderRadius: BorderRadius.circular(20)),
      child: Text(
        online ? 'Bon accepté en 2026' : 'Payée sur place en 2026',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: online ? Charte.shadowGreen : Charte.muted, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// La frise « Quand pourront-ils l'utiliser ? » : aujourd'hui, les balades publiées au fil de l'eau (au moins un mois
/// à l'avance), la belle saison, la fin de validité. Pas de « sortie du programme » : il n'y en a pas.
class SeasonTimeline extends StatelessWidget {
  const SeasonTimeline({super.key, this.compact = false});

  final bool compact;

  static final steps = [
    (Icons.card_giftcard, 'Aujourd\'hui', 'Vous offrez le bon. Il est valable 12 mois.'),
    (
      Icons.event_note_outlined,
      'Au fil de l\'année',
      'Les balades sont publiées au fur et à mesure, au moins un mois avant la date, souvent plus : le temps de choisir et de s\'organiser.',
    ),
    (Icons.forest_outlined, 'Surtout de mars à novembre', 'La belle saison. En 2026 : $sorties2026 sorties, dont $sortiesEnLigne2026 payables avec un bon.'),
    (Icons.event_busy_outlined, 'Décembre 2027', 'Fin de validité. Le solde reste utilisable jusque-là.'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    Widget dot(IconData icon, bool first) => Container(
      width: compact ? 36 : 44,
      height: compact ? 36 : 44,
      decoration: BoxDecoration(
        color: first ? Charte.yellow : Charte.surface,
        shape: BoxShape.circle,
        border: Border.all(color: Charte.shadowGreen, width: 2),
      ),
      child: Icon(icon, size: compact ? 18 : 22, color: Charte.shadowGreen),
    );
    Widget words(String when, String what) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(when, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen)),
        const SizedBox(height: 4),
        Text(what, style: (compact ? text.bodySmall : text.bodyMedium)?.copyWith(color: Charte.muted)),
      ],
    );

    if (wide) {
      return Stack(
        children: [
          Positioned(
            left: 22,
            right: 22,
            top: compact ? 17 : 21,
            child: Container(height: 2, color: Charte.line),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, (icon, at, what)) in steps.indexed) ...[
                if (i > 0) const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [dot(icon, i == 0), const SizedBox(height: 12), words(at, what)],
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    }
    return Column(
      children: [
        for (final (i, (icon, at, what)) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    dot(icon, i == 0),
                    if (i < steps.length - 1) Expanded(child: Container(width: 2, color: Charte.line)),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(padding: const EdgeInsets.only(top: 6, bottom: 20), child: words(at, what)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// « Prévenez-moi quand le programme 2027 sort » : un email, un bouton. Rien n'est envoyé (prototype).
class ProgrammeAlert extends StatefulWidget {
  const ProgrammeAlert({super.key, required this.title, required this.detail, this.dark = false, this.button = 'Me prévenir', this.icon = Icons.notifications_active_outlined});

  final String button;
  final IconData icon;

  final String title;
  final String detail;
  final bool dark;

  @override
  State<ProgrammeAlert> createState() => _ProgrammeAlertState();
}

class _ProgrammeAlertState extends State<ProgrammeAlert> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = widget.dark ? Charte.surface : Charte.ink;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: widget.dark ? Charte.shadowGreen : Charte.cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.icon, color: widget.dark ? Charte.yellow : Charte.shadowGreen),
              const SizedBox(width: 10),
              Expanded(
                child: Text(widget.title, style: text.titleLarge?.copyWith(color: fg)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(widget.detail, style: text.bodyMedium?.copyWith(color: widget.dark ? Colors.white70 : Charte.muted)),
          const SizedBox(height: 16),
          if (_done)
            Text('C\'est noté ! (prototype : rien n\'est envoyé)', style: text.titleMedium?.copyWith(color: fg))
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Email',
                      filled: true,
                      fillColor: Charte.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                CallToActionButton(label: widget.button, icon: Icons.mail_outline, onPressed: () => setState(() => _done = true)),
              ],
            ),
        ],
      ),
    );
  }
}

/// La ligne sous les montants, nourrie des tarifs 2026 : « En 2026, 40 € offrait par exemple : … ».
String coverage2026(int amount) {
  final buys = whatItBuys(amount);
  if (buys.isEmpty) return 'En 2026, les balades coûtaient de 10 à 80 € par adulte : le bon paie tout ou partie, le reste se paie par carte.';
  final list = [for (final (b, n) in buys) '${places(n)} pour « ${b.title} » (${b.adult} €)'].join(', ');
  return 'En 2026, $amount € offrait par exemple $list. Le programme 2027 sera différent, avec des tarifs du même ordre.';
}

/// Une question en plus pour la FAQ des variantes : « Et si le programme n'est pas encore sorti ? ».
class OffSeasonQuestion extends StatelessWidget {
  const OffSeasonQuestion({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PublicGrid(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Charte.line),
          borderRadius: BorderRadius.circular(16),
          color: Charte.surface,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aucune balade n\'est annoncée pour l\'instant : le bon reste-t-il intéressant ?', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Oui : il est valable 12 mois, donc toute la saison 2027. Les balades sont publiées au fil de l\'eau, '
              'au moins un mois avant leur date : il reste toujours le temps de réserver.',
              style: text.bodyMedium?.copyWith(color: Charte.muted),
            ),
          ],
        ),
      ),
    );
  }
}
