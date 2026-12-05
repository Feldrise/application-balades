import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The banner of the home page: the G4 photo, the title, « Voir les balades » and « Offrir une balade », the creator;
/// then « Bon à savoir » in one line. On desktop, the text on the left and the photo bleeding off to the right; on a
/// phone, the photo on top and the text in a white card overlapping it.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _photo = 'assets/images/accueil-gayeulles.webp';
  static const _creator = 'assets/illustrations/creatrice.webp';
  static const _pitch = 'Des guides passionnés vous montrent la nature qui vous entoure : champignons, oiseaux, plantes sauvages…';

  Widget _title(BuildContext context, double size) {
    final style = Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: size);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Sortez observer '),
          TextSpan(
            text: 'le vivant',
            style: style?.copyWith(fontFamily: Charte.lora, fontStyle: FontStyle.italic, fontWeight: FontWeight.w400, color: Charte.shadowGreen),
          ),
          const TextSpan(text: ', tout près de chez vous'),
        ],
      ),
      style: style,
    );
  }

  Widget _actions(BuildContext context) => Wrap(
    spacing: 28,
    runSpacing: 14,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
      ArrowLink(label: 'Offrir une balade', onTap: () => context.go('/bon-cadeau')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final photo = Image.asset(_photo, fit: BoxFit.cover, semanticLabel: 'Un groupe en cercle, en balade aux Gayeulles');

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(height: 300, width: double.infinity, child: photo),
              Container(
                margin: const EdgeInsets.only(top: 250, right: 28),
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                decoration: const BoxDecoration(
                  color: Charte.surface,
                  borderRadius: BorderRadius.only(topRight: Radius.circular(28), bottomRight: Radius.circular(28)),
                  boxShadow: [BoxShadow(color: Charte.panelShadow, blurRadius: 24, offset: Offset(0, 8))],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(right: -14, bottom: -24, child: ExcludeSemantics(child: Image.asset(_creator, height: 112))),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Overline('Balades nature guidées'),
                        const SizedBox(height: 10),
                        _title(context, 31),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.only(right: 56),
                          child: Text(_pitch, style: text.bodyLarge?.copyWith(color: Charte.muted, fontSize: 15.5)),
                        ),
                        const SizedBox(height: 22),
                        Padding(padding: const EdgeInsets.only(right: 64), child: _actions(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const PublicGrid(child: _GoodToKnow()),
        ],
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final photoLeft = width * 0.52;
    final gridLeft = (width > PublicLayout.maxWidth ? (width - PublicLayout.maxWidth) / 2 : 0) + PublicLayout.margin(context);
    final textWidth = photoLeft - gridLeft - 40;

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
                    padding: const EdgeInsets.only(top: 48, bottom: 72),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Overline('Balades nature guidées · Rennes et Brocéliande'),
                        const SizedBox(height: 18),
                        _title(context, width >= 1280 ? 56 : 46),
                        const SizedBox(height: 20),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 470),
                          child: Text('$_pitch Partout, même juste à côté de chez vous.', style: text.bodyLarge?.copyWith(color: Charte.muted, fontSize: 18)),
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
              left: photoLeft - 175,
              bottom: -40,
              child: ExcludeSemantics(child: Image.asset(_creator, height: 205)),
            ),
          ],
        ),
        const SizedBox(height: 64),
        const PublicGrid(child: _GoodToKnow()),
      ],
    );
  }
}

/// « Bon à savoir » in one line of text, without tiles.
class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow();

  /// Only the short units hold together with no-break spaces; the longer facts may wrap between their words.
  static const _facts = [
    'Dès\u00a06\u00a0ans',
    '8\u00a0à\u00a010\u00a0personnes',
    '1h30\u00a0à\u00a02h',
    'Rennes et Brocéliande',
    'Guides naturalistes diplômés',
  ];

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14.5, color: Charte.muted);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Bon à savoir   ',
            style: style?.copyWith(color: Charte.shadowGreen, fontWeight: FontWeight.w800),
          ),
          for (final (i, fact) in _facts.indexed) ...[
            if (i > 0)
              TextSpan(
                // No-break spaces before the bullet: a line never starts with it.
                text: '\u00a0\u00a0• ',
                style: style?.copyWith(color: Charte.iconGreen),
              ),
            TextSpan(text: fact),
          ],
        ],
      ),
      style: style?.copyWith(height: 1.7),
    );
  }
}
