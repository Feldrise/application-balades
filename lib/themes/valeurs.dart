// GENERATED CODE - DO NOT MODIFY BY HAND
// Généré par le design system de Balade EcoLogique : ne pas modifier à la main.
// Pour changer une valeur : valeurs/balade.tokens.json dans github.com/Feldrise/design-balades, puis « pnpm generer » et « pnpm copier ».
// Commit d’origine : 5687512.

import 'dart:ui' show Color;

/// Les valeurs du design system. Un nom vaut partout : `Valeurs.couleurVert` est `--couleur-vert` en CSS et
/// `valeurs.CouleurVert` en Go.
abstract final class Valeurs {
  /// Menthe. Les grands aplats : un haut de page, une affiche, un Paysage. Seule l'encre s'y écrit.
  static const couleurMenthe = Color(0xFF5BBA84);

  /// Vanille. La seconde couleur : le Ticket et sa souche, un Paysage, un fond d'affiche. En texte, seulement sur le vert.
  static const couleurVanille = Color(0xFFF7DFA8);

  /// Vert. Les titres et les liens sur un fond clair, le pied de page, le menu de l'espace guide, l'ovale du prix, un Paysage.
  static const couleurVert = Color(0xFF0E4B33);

  /// Encre. Le texte, la date, le lieu et le prix, le contour du bouton jaune. Le seul texte courant permis sur la menthe.
  static const couleurEncre = Color(0xFF0A1F14);

  /// Texte second. Une aide, une légende, une mention, le contour d'un champ.
  static const couleurTexteSecond = Color(0xFF4C5A4F);

  /// Jaune, « à vous ». Ce qui attend un geste de la personne : réserver, offrir, payer, confirmer. Toujours cerné d'encre : sans son contour, il se perd sur la menthe et sur la vanille.
  static const couleurJaune = Color(0xFFFFCB00);

  /// Fond de page. Le fond des pages de Se repérer, sous les blocs blancs.
  static const couleurFond = Color(0xFFEDF6F0);

  /// Surface. Les blocs posés sur le fond, l'étiquette du logo, le texte sur le vert.
  static const couleurSurface = Color(0xFFFFFFFF);

  /// Filet. Le trait fin entre les rangées d'une liste ou d'une table, seulement.
  static const couleurFilet = Color(0xFFD3E3D8);

  /// Erreur, complet. Le texte d'une erreur, « Complet », « Annulée ». Toujours avec le mot.
  static const couleurErreur = Color(0xFFB3000C);

  /// Avertissement. « Plus que 3 places », « à payer », la perforation du Ticket.
  static const couleurAvertissement = Color(0xFF6B5200);

  /// Entre une icône et son mot.
  static const double espace4 = 4;

  /// Entre deux éléments d'une même ligne.
  static const double espace8 = 8;

  /// Dans une rangée serrée.
  static const double espace12 = 12;

  /// Entre deux paragraphes, marge d'un écran de téléphone.
  static const double espace16 = 16;

  /// Dans un bloc, entre deux cartes.
  static const double espace24 = 24;

  /// Dans un grand bloc.
  static const double espace32 = 32;

  /// Entre deux parties d'une page.
  static const double espace48 = 48;

  /// Avant le pied de page.
  static const double espace64 = 64;

  /// Les tables de l'espace guide, seulement.
  static const double texte13 = 13;

  /// Une mention.
  static const double texte14 = 14;

  /// Le texte sur un téléphone, une aide.
  static const double texte16 = 16;

  /// Le texte sur un grand écran.
  static const double texte17 = 17;

  /// Le titre d'une carte ou d'une rangée.
  static const double texte20 = 20;

  /// Le titre d'une partie.
  static const double texte26 = 26;

  /// Le titre de la page, sur un téléphone.
  static const double texte35 = 35;

  /// Le titre de la page, sur un grand écran.
  static const double texte46 = 46;

  /// Les vignettes et les petites photos.
  static const double coinVignette = 8;

  /// Les boutons et les champs.
  static const double coinBouton = 10;

  /// Les blocs, le Ticket, les grandes photos.
  static const double coinBloc = 14;

  /// La largeur du contenu d'une page.
  static const double pageLargeur = 1160;

  /// La plus petite zone à toucher.
  static const double pageCible = 44;

  /// La réponse à un geste ; rien si le système demande moins d'animations.
  static const mouvementGeste = Duration(milliseconds: 200);

  /// Les titres, en gras.
  static const policeTitre = 'Zilla Slab';

  /// Tout le reste, et les titres des e-mails et de la newsletter.
  static const policeTexte = 'Lato';
}
