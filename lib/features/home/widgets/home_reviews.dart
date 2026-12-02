import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// A selection of Google reviews, written in the app: the first name and initial of the author, and the review.
const homeReviews = [
  (
    'Stefania P.',
    'Excellente cueillette de champignons, une véritable immersion dans la forêt de Brocéliande ! Vera est passionnée et connaît parfaitement les champignons : ses explications sont claires et captivantes. Je recommande vivement !',
  ),
  (
    'Maéva C.',
    'Une sortie découverte des oiseaux migrateurs très enrichissante en compagnie de notre guide Valentin, très pédagogue et très agréable à écouter car on le sent passionné. Je reviendrai !',
  ),
  (
    'Daheron F.',
    'Balade d\'initiation à la cueillette des champignons très agréable, que ce soit pour nous ou pour les enfants. Très instructif ! Un grand merci.',
  ),
  (
    'Emmanuelle B.',
    'J\'ai passé un très bon moment, très intéressant. Vera est une personne passionnée qui transmet son savoir avec intelligence et bienveillance. J\'en referai !',
  ),
];

/// The Google reviews: a large quotation under a watermark quotation mark, then three more as running text separated by
/// hairlines. No cards.
class HomeReviews extends StatelessWidget {
  const HomeReviews({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final (author, review) = homeReviews.first;

    final big = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: wide ? -14 : -6,
              top: wide ? -62 : -44,
              child: ExcludeSemantics(
                child: Text(
                  '“',
                  style: TextStyle(
                    fontFamily: Charte.lora,
                    fontSize: wide ? 190 : 130,
                    fontWeight: FontWeight.w700,
                    color: Charte.iconGreen.withValues(alpha: 0.16),
                    height: 1,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(
                review,
                style: text.bodyLarge?.copyWith(fontSize: wide ? 26 : 20, fontStyle: FontStyle.italic, height: 1.45),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              label: '5 étoiles sur 5',
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (var i = 0; i < 5; i++) const Icon(Icons.star_rounded, size: 18, color: Charte.yellow)],
              ),
            ),
            Text('$author, avis Google', style: text.labelMedium?.copyWith(color: Charte.muted)),
          ],
        ),
      ],
    );
    final others = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (author, review)) in homeReviews.skip(1).indexed) ...[
          if (i > 0) const Divider(height: 40),
          Text('« $review »', style: text.bodyLarge?.copyWith(fontSize: 15.5)),
          const SizedBox(height: 8),
          Text(author, style: text.labelMedium?.copyWith(color: Charte.muted)),
        ],
      ],
    );

    return PublicGrid(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Overline('Ils sont venus'),
          SizedBox(height: wide ? 24 : 12),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: big),
                const SizedBox(width: 80),
                Expanded(
                  flex: 4,
                  child: Padding(padding: const EdgeInsets.only(top: 40), child: others),
                ),
              ],
            )
          else ...[
            big,
            const Divider(height: 56),
            others,
          ],
        ],
      ),
    );
  }
}
