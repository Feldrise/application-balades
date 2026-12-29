import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/valeurs.dart';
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

/// The Google reviews: « Ils sont venus », one in large in the police of the titles, then three more side by side. The
/// words and their source, nothing else.
class HomeReviews extends StatelessWidget {
  const HomeReviews({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final others = [for (final review in homeReviews.skip(1)) _Review(review)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Ils sont venus'),
        const SizedBox(height: Valeurs.espace16),
        _Review(homeReviews.first, large: true),
        const SizedBox(height: Valeurs.espace24),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, other) in others.indexed) ...[if (i > 0) const SizedBox(width: Valeurs.espace24), Expanded(child: other)],
            ],
          )
        else
          for (final (i, other) in others.indexed) ...[if (i > 0) const SizedBox(height: Valeurs.espace24), other],
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review(this.review, {this.large = false});

  final (String, String) review;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (author, words) = review;
    final style = !large ? text.bodyLarge : (PublicLayout.isWide(context) ? text.headlineMedium : text.titleLarge)?.copyWith(height: 1.3);
    // The quotation and its author read together
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('«\u00a0$words\u00a0»', style: style),
          const SizedBox(height: Valeurs.espace12),
          Text('$author, avis Google', style: text.bodySmall),
        ],
      ),
    );
  }
}
