import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// A selection of Google reviews, written in the app: the first name and initial of the author, and the review,
/// trimmed of its closing exclamations.
const homeReviews = [
  (
    'Stefania P.',
    'Excellente cueillette de champignons, une véritable immersion dans la forêt de Brocéliande ! Vera est passionnée et connaît parfaitement les champignons : ses explications sont claires et captivantes.',
  ),
  (
    'Maéva C.',
    'Une sortie découverte des oiseaux migrateurs très enrichissante en compagnie de notre guide Valentin, très pédagogue et très agréable à écouter car on le sent passionné.',
  ),
  (
    'Daheron F.',
    'Balade d\'initiation à la cueillette des champignons très agréable, que ce soit pour nous ou pour les enfants. Très instructif. Un grand merci.',
  ),
  ('Emmanuelle B.', 'Vera est une personne passionnée qui transmet son savoir avec intelligence et bienveillance. J\'en referai !'),
];

/// The Google reviews beside a real photo of a gathering: « Ils sont venus », a large quotation with its stars and
/// author, then three more side by side under a hairline. No cards, no watermark quotation mark.
class HomeReviews extends StatelessWidget {
  const HomeReviews({super.key});

  static const _photo = 'assets/images/chanterelles-cueillette.webp';

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final (author, review) = homeReviews.first;
    final who = text.labelLarge?.copyWith(fontSize: 15, color: Charte.muted);

    final figure = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(_photo, fit: BoxFit.cover, semanticLabel: 'Des chanterelles dans la mousse'),
          ),
        ),
        const SizedBox(height: 10),
        Text('Chanterelles trouvées pendant une initiation à la cueillette.', style: text.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
      ],
    );
    final others = [
      for (final (author, review) in homeReviews.skip(1))
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('« $review »', style: text.bodyLarge?.copyWith(fontSize: 15.5, height: 1.55)),
            const SizedBox(height: 8),
            Text(author, style: who?.copyWith(fontSize: 14)),
          ],
        ),
    ];
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Ils sont venus'),
        SizedBox(height: wide ? 22 : 16),
        Text(
          '« $review »',
          style: text.bodyLarge?.copyWith(fontSize: wide ? 26 : 19, fontStyle: FontStyle.italic, height: 1.45),
        ),
        const SizedBox(height: 14),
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
                children: [for (var i = 0; i < 5; i++) const Icon(Icons.star_rounded, size: 18, color: Charte.ochre)],
              ),
            ),
            Text('$author, avis Google', style: who),
          ],
        ),
        SizedBox(height: wide ? 36 : 28),
        const Divider(height: 1),
        SizedBox(height: wide ? 24 : 20),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, other) in others.indexed) ...[if (i > 0) const SizedBox(width: 28), Expanded(child: other)],
            ],
          )
        else
          for (final (i, other) in others.indexed) ...[if (i > 0) const SizedBox(height: 18), other],
      ],
    );

    return PublicGrid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: figure),
                const SizedBox(width: 64),
                Expanded(flex: 7, child: words),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [figure, const SizedBox(height: 24), words]),
    );
  }
}
