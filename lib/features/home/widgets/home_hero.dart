import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The banner of the home page: the photo of the Gayeulles, the title in one voice, « Voir les balades » and « Offrir
/// une balade », the creator; then « Bon à savoir » in one sentence between two hairlines. On desktop, the text on the
/// left and the photo bleeding off to the right, captioned; on a phone, the photo on top and the text under it, with
/// no floating panel.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _photo = 'assets/images/accueil-gayeulles.webp';
  static const _creator = 'assets/illustrations/creatrice.webp';
  static const _title = 'Sortez observer le vivant, tout près de chez vous';
  static const _pitch =
      'Des guides passionnés vous montrent la nature qui vous entoure : champignons, oiseaux, plantes sauvages… Partout, même juste à côté de chez vous.';

  Widget _heading(BuildContext context, double size) => Semantics(
    header: true,
    headingLevel: 1,
    child: Text(_title, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: size)),
  );

  Widget _actions(BuildContext context) => Wrap(
    spacing: 28,
    runSpacing: 14,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
      UnderlinedLink(label: 'Offrir une balade', onTap: () => context.go('/bon-cadeau')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final photo = Image.asset(_photo, fit: BoxFit.cover, semanticLabel: 'Un groupe en cercle autour de la guide, aux Gayeulles');

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 260, width: double.infinity, child: photo),
          PublicGrid(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(right: -4, bottom: -6, child: ExcludeSemantics(child: Image.asset(_creator, height: 104))),
                Padding(
                  padding: const EdgeInsets.only(top: 28, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heading(context, 34),
                      const SizedBox(height: 14),
                      Text(_pitch, style: text.bodyLarge?.copyWith(color: Charte.muted)),
                      const SizedBox(height: 24),
                      Padding(padding: const EdgeInsets.only(right: 84), child: _actions(context)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const PublicGrid(child: _GoodToKnow()),
        ],
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final photoLeft = width * 0.52;
    final gridLeft = (width > PublicLayout.maxWidth ? (width - PublicLayout.maxWidth) / 2 : 0) + PublicLayout.margin(context);
    final textWidth = photoLeft - gridLeft - 80;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: photoLeft,
              right: 0,
              top: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40)),
                child: photo,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 560),
              child: PublicGrid(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: textWidth,
                    padding: const EdgeInsets.only(top: 72, bottom: 88),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heading(context, width >= 1280 ? 58 : 48),
                        const SizedBox(height: 22),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 470),
                          child: Text(_pitch, style: text.bodyLarge?.copyWith(color: Charte.muted, fontSize: 18)),
                        ),
                        const SizedBox(height: 34),
                        _actions(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: photoLeft - 170,
              bottom: -36,
              child: ExcludeSemantics(child: Image.asset(_creator, height: 205)),
            ),
          ],
        ),
        PublicGrid(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'En cercle autour d\'une trouvaille, aux Gayeulles, à Rennes.',
              textAlign: TextAlign.right,
              style: text.bodySmall?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        const SizedBox(height: 40),
        const PublicGrid(child: _GoodToKnow()),
      ],
    );
  }
}

/// « Bon à savoir » in one sentence, as the owner would say it, between two hairlines: no tiles, no bullets.
class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow();

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: wide ? 18 : 16, height: 1.6);
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: wide ? 22 : 16),
          decoration: const BoxDecoration(
            border: Border.symmetric(horizontal: BorderSide(color: Charte.line)),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Bon à savoir. ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: wide ? 18 : 16, fontWeight: FontWeight.w900, color: Charte.shadowGreen),
                ),
                const TextSpan(
                  text:
                      'On part en petits groupes de 8 à 10 personnes, dès 6 ans, pour 1h30 à 2h, à Rennes et en Brocéliande, toujours avec un guide naturaliste diplômé.',
                ),
              ],
            ),
            style: style,
          ),
        ),
      ),
    );
  }
}
