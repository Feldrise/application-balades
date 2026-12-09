// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Variante B « Univers + frise + alerte » : la frise
// « Quand pourront-ils l'utiliser ? » sous le formulaire, les cinq univers illustrés par les balades 2026 à la place
// de « Quelques balades au programme », et l'alerte « programme 2027 » pour qui a reçu un bon.
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/prototype/hors_saison/hors_saison_kit.dart';
import 'package:balade/prototype/hors_saison/saison_2026.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

class TimelineSection extends StatelessWidget {
  const TimelineSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Quand pourront-ils l\'utiliser ?'),
          SizedBox(height: wide ? 36 : 24),
          const SeasonTimeline(),
        ],
      ),
    );
  }
}

/// « Ce que le bon leur ouvre » : une carte par univers, sa photo, son accroche et 2 ou 3 balades 2026.
class UniversGrid extends StatelessWidget {
  const UniversGrid({super.key, this.marks = true});

  /// « payée sur place » sur les balades 2026 sans paiement en ligne (B d'origine) ; la retenue n'en met pas.
  final bool marks;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'Ce que le bon leur ouvre'),
          const SizedBox(height: 10),
          const ExampleNotice(),
          SizedBox(height: wide ? 32 : 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
              final width = (constraints.maxWidth - 24 * (columns - 1)) / columns;
              return Wrap(
                spacing: 24,
                runSpacing: 28,
                children: [for (final u in Univers.values) SizedBox(width: width, child: _UniversCard(u, marks: marks))],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UniversCard extends StatelessWidget {
  const _UniversCard(this.u, {required this.marks});

  final Univers u;
  final bool marks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final examples = saison2026.where((b) => b.univers == u).toList();
    return Container(
      decoration: BoxDecoration(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Charte.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Photo2026(u.asset, radius: 19, caption: u.title),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(u.pitch, style: text.bodyMedium?.copyWith(color: Charte.muted)),
                const SizedBox(height: 12),
                Text('En 2026', style: text.labelMedium?.copyWith(color: Charte.shadowGreen, letterSpacing: 1)),
                const SizedBox(height: 6),
                for (final b in examples)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                              Text(
                                '${b.place} · ${b.months}${b.online || !marks ? '' : ' · payée sur place'}${b.outings == 0 ? ' · annulée' : ''}',
                                style: text.bodySmall?.copyWith(color: Charte.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${b.adult} €', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// L'alerte pour qui a reçu un bon, placée juste avant « J'ai reçu un bon / solde ».
class RecipientAlertSection extends StatelessWidget {
  const RecipientAlertSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const PublicGrid(
      child: ProgrammeAlert(
        title: 'Vous avez reçu un bon ? On vous prévient dès qu\'une nouvelle balade est publiée.',
        detail: 'Un email quand une balade arrive, au moins un mois avant sa date. Désinscription en un clic.',
      ),
    );
  }
}

/// Retenue : la newsletter qui annonce les balades, à la place de l'alerte, juste avant le solde.
class NewsletterSection extends StatelessWidget {
  const NewsletterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const PublicGrid(
      child: ProgrammeAlert(
        icon: Icons.mark_email_unread_outlined,
        button: 'M\'inscrire',
        title: 'Vous avez reçu un bon ? Recevez la newsletter qui annonce les balades.',
        detail: 'Les nouvelles balades dès leur publication, au moins un mois avant leur date. Désinscription en un clic.',
      ),
    );
  }
}
