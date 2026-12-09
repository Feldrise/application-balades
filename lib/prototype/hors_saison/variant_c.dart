// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Variante C « Mixte » : un bandeau « Saison 2027 en
// préparation » avec la frise compacte sous la bannière, un explorateur d'univers (onglets + photos 2026) à la place
// de « Quelques balades au programme », des idées 2026 sous l'aperçu du bon, l'option « prévenir le bénéficiaire »
// dans le formulaire, et l'alerte pour qui a reçu un bon.
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/prototype/hors_saison/hors_saison_kit.dart';
import 'package:balade/prototype/hors_saison/saison_2026.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// « Saison 2027 en préparation » : où on en est, en une bande crème sous la bannière.
class OffSeasonRibbon extends StatelessWidget {
  const OffSeasonRibbon({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return Container(
      color: Charte.cream,
      padding: EdgeInsets.symmetric(vertical: wide ? 40 : 28),
      child: PublicGrid(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Charte.yellow, borderRadius: BorderRadius.circular(20)),
              child: Text('Hors saison', style: text.labelMedium?.copyWith(fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 10),
            Text('Les balades 2027 arrivent au fil de l\'eau, le bon les attend', style: text.headlineSmall),
            const SizedBox(height: 24),
            const SeasonTimeline(compact: true),
          ],
        ),
      ),
    );
  }
}

/// Des onglets par univers ; l'univers choisi montre ses balades 2026 en photos.
class UniversExplorer extends StatefulWidget {
  const UniversExplorer({super.key});

  @override
  State<UniversExplorer> createState() => _UniversExplorerState();
}

class _UniversExplorerState extends State<UniversExplorer> {
  Univers _current = Univers.nuit;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final balades = saison2026.where((b) => b.univers == _current).toList();
    final outings = balades.fold(0, (n, b) => n + b.outings);
    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(title: 'À quoi ressemble une balade ?'),
          const SizedBox(height: 10),
          const ExampleNotice(),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in Univers.values)
                ChoiceChip(
                  label: Text(u.title),
                  selected: u == _current,
                  onSelected: (_) => setState(() => _current = u),
                  selectedColor: Charte.shadowGreen,
                  labelStyle: TextStyle(color: u == _current ? Colors.white : Charte.ink, fontWeight: FontWeight.w700),
                  showCheckmark: false,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('${_current.pitch} En 2026 : $outings sorties.', style: text.bodyLarge?.copyWith(color: Charte.muted)),
          const SizedBox(height: 20),
          SizedBox(
            height: wide ? 380 : 330,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: balades.length,
              separatorBuilder: (_, _) => const SizedBox(width: 20),
              itemBuilder: (context, i) {
                final b = balades[i];
                return SizedBox(
                  width: wide ? 360 : 270,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: wide ? 220 : 170, width: double.infinity, child: Photo2026(b.asset)),
                      const SizedBox(height: 10),
                      Text(b.title, style: text.titleLarge?.copyWith(fontSize: 18), maxLines: 2),
                      const SizedBox(height: 4),
                      Text(b.hook, style: text.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('${b.adult} €', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Charte.shadowGreen)),
                          const SizedBox(width: 8),
                          OnlineBadge(online: b.online),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Sous l'aperçu du bon : « De quoi vivre, par exemple (tarifs 2026) » avec deux vignettes.
class VoucherIdeas extends StatelessWidget {
  const VoucherIdeas({super.key, required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final buys = whatItBuys(amount, max: 2);
    if (buys.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avec $amount €, par exemple (tarifs 2026)', style: text.labelMedium?.copyWith(color: Charte.muted)),
          const SizedBox(height: 10),
          for (final (b, n) in buys)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(width: 64, height: 48, child: Photo2026(b.asset, radius: 10)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        Text('${places(n)} adulte${n > 1 ? 's' : ''} à ${b.adult} €', style: text.bodySmall?.copyWith(color: Charte.muted)),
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

/// Dans le formulaire : « Prévenir [bénéficiaire] quand une nouvelle balade est publiée », avec son email.
class NotifyBeneficiaryField extends StatefulWidget {
  const NotifyBeneficiaryField({super.key, required this.beneficiary});

  final String beneficiary;

  @override
  State<NotifyBeneficiaryField> createState() => _NotifyBeneficiaryFieldState();
}

class _NotifyBeneficiaryFieldState extends State<NotifyBeneficiaryField> {
  bool _on = false;

  @override
  Widget build(BuildContext context) {
    final who = widget.beneficiary.trim().isEmpty ? 'le bénéficiaire' : widget.beneficiary.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _on,
          onChanged: (v) => setState(() => _on = v ?? false),
          title: Text('Prévenir $who quand une nouvelle balade est publiée'),
          subtitle: const Text('Un email par balade publiée, au moins un mois avant sa date. Le bon reste envoyé à vous.'),
        ),
        if (_on)
          TextField(
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Email de $who'),
          ),
      ],
    );
  }
}

/// Retenue : dans le formulaire, une case qui inscrit l'offrant (son email ci-dessous) à la newsletter des balades.
class NewsletterCheckbox extends StatefulWidget {
  const NewsletterCheckbox({super.key});

  @override
  State<NewsletterCheckbox> createState() => _NewsletterCheckboxState();
}

class _NewsletterCheckboxState extends State<NewsletterCheckbox> {
  bool _on = false;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _on,
      onChanged: (v) => setState(() => _on = v ?? false),
      title: const Text('M\'inscrire à la newsletter qui annonce les balades'),
      subtitle: const Text('Pour savoir quand elles arrivent, et en parler à qui recevra le bon. Désinscription en un clic.'),
    );
  }
}
