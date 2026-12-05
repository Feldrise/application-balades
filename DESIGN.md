---
name: Balade EcoLogique
description: Charte A2 « Forêt + Ticket » de l'app de réservation de balades nature guidées (Flutter, web + mobile).
colors:
  ink: "#1c2a1e"
  muted: "#56665a"
  background: "#f6f8f4"
  surface: "#ffffff"
  line: "#d5dfd6"
  shadow-green: "#0b6d14"
  icon-green: "#0e8c19"
  accent-top: "#12b515"
  accent-bottom: "#1ed45a"
  yellow: "#ffcb00"
  gift-red: "#ff1515"
  dark-red: "#b3000c"
  pale-pink: "#ffe4e2"
  cream: "#fff6d6"
  pale-green: "#e8f3e6"
  ochre: "#d9a400"
  ochre-text: "#6b5200"
  waiting-text: "#3d4a40"
  waiting-background: "#e9ede8"
  spent-background: "#eef1ee"
  panel-shadow: "#0b2a101f"
typography:
  display:
    fontFamily: "Lato"
    fontSize: "44px"
    fontWeight: 900
    lineHeight: 1.08
    letterSpacing: "0"
  headline:
    fontFamily: "Lato"
    fontSize: "32px"
    fontWeight: 800
    lineHeight: 1.15
    letterSpacing: "0"
  title:
    fontFamily: "Lato"
    fontSize: "18px"
    fontWeight: 800
    lineHeight: 1.25
    letterSpacing: "0"
  body:
    fontFamily: "Lora"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0"
  label:
    fontFamily: "Lato"
    fontSize: "16px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "0"
  overline:
    fontFamily: "Lato"
    fontSize: "12px"
    fontWeight: 800
    letterSpacing: "1.4px"
rounded:
  stamp: "8px"
  control: "12px"
  card: "16px"
  panel: "20px"
  pill: "99px"
spacing:
  margin-phone: "20px"
  margin-desktop: "40px"
  section-phone: "56px"
  section-desktop: "96px"
  panel: "20px"
components:
  button-cta:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "8px 22px"
    height: "52px"
  button-cta-compact:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
    rounded: "10px"
    padding: "8px 16px"
    height: "44px"
  button-primary:
    backgroundColor: "{colors.shadow-green}"
    textColor: "{colors.surface}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "14px 22px"
    height: "52px"
  button-outlined:
    textColor: "{colors.shadow-green}"
    rounded: "{rounded.control}"
    padding: "14px 22px"
    height: "52px"
  input:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "14px"
  chip:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
  chip-selected:
    backgroundColor: "{colors.pale-green}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.card}"
  panel:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.panel}"
    padding: "{spacing.panel}"
  ticket-box:
    backgroundColor: "{colors.cream}"
    rounded: "{rounded.panel}"
    padding: "{spacing.panel}"
  badge-few-places:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  badge-full:
    backgroundColor: "{colors.pale-pink}"
    textColor: "{colors.dark-red}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  date-stamp:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.shadow-green}"
    rounded: "{rounded.stamp}"
    padding: "5px 8px"
  footer:
    backgroundColor: "{colors.shadow-green}"
    textColor: "{colors.surface}"
---

<!-- Documente le système en place après la refonte visuelle (PR #38). Inféré du code ; les valeurs viennent de lib/themes/charte.dart et theme.dart, qui font foi. -->

# Design System: Balade EcoLogique

## Overview

**Creative North Star: « Le ticket en forêt »**

La charte A2 « Forêt + Ticket » est tirée du PDF imprimé du bon cadeau (`lib/themes/charte.dart`). Une page de lisière claire et un peu verte (`Charte.background`), des surfaces blanches, une encre vert très sombre, et un seul vert d'action (`Charte.shadowGreen`). Le « ticket » apporte la chaleur : jaune du bouton d'appel, ovale vert du prix incliné, crème et pointillés, étiquette rouge « À OFFRIR » de travers. Les illustrations au trait des personnages maison (la créatrice, la femme au panier, l'homme aux jumelles) se tiennent debout sur les blocs ou débordent dessus.

La densité est aérée, éditoriale côté public : grands titres Lato 800/900 jamais en capitales, texte courant en Lora à empattements, sections séparées par du vide plutôt que par des cadres (les avis sont « sans cartes », `home_reviews.dart`). Le parcours de réservation est plus serré : panneaux blancs, lignes, montants.

L'Espace guide (`lib/features/admin/`, `managementTheme` dans `lib/features/admin/design/management_theme.dart`) en dérive une variante sobre : Lato partout, coins de 10 px, pas de bouton jaune, pas d'ovale, pas de « À OFFRIR ». Ce fichier décrit la surface publique.

**Key Characteristics:**
- Un vert d'action, un jaune réservé aux trois gestes qui rapportent : réserver, offrir, payer.
- Titres Lato lourds en casse normale, sur-titres Lato en capitales espacées, texte Lora.
- Objets du ticket : ovale prix en dégradé, pointillés, crème, étiquette penchée.
- Illustrations au trait ancrées aux blocs (pied du footer, coin d'une carte).
- Material 3 thémé, thème clair seulement, identique sur web, Android et iOS.

## Colors

Une forêt claire et sobre, réveillée par le jaune et le vert vif du ticket. Tokens Dart : `Charte.<nom>` ; rôles Material dans `a2ColorScheme()` (`lib/themes/theme.dart`).

### Primary
- **Vert d'ombre** (`Charte.shadowGreen`) : boutons pleins, liens, texte d'accent, lien de navigation courant, ombre décalée du bouton jaune, et fond plein du footer seulement. `colorScheme.primary`.
- **Vert des icônes** (`Charte.iconGreen`) : icônes (`iconTheme`) et grand texte uniquement. `colorScheme.secondary`.

### Secondary
- **Jaune ticket** (`Charte.yellow`) : fond du `CallToActionButton`, étoiles des avis, montant dans l'ovale, étape courante de la frise, surlignage « la date ». Sur-titres du footer.

### Tertiary
- **Dégradé du logo** (`Charte.accentTop` → `Charte.accentBottom`, `Charte.accentGradient`, vertical) : ovale du prix, filet de 3 px sous la barre du haut, `AccentRule`, pastille du menu courant. Jamais pour du texte.
- **Rouge cadeau** (`Charte.giftRed`) : l'étiquette « À OFFRIR » (`GiftSticker`), grand texte seulement.
- **Crème** (`Charte.cream`) : bande bon cadeau, `TicketBox`, avertissements, statuts « à confirmer / à payer », badge « Plus que N places » (texte encre). `tertiaryContainer`.
- **Ocre** (`Charte.ochre`) : pointillés des boîtes ticket. **Ocre sombre** (`Charte.ochreText`) : texte sur crème (avertissements, « à confirmer », « à payer »).

### Neutral
- **Encre** (`Charte.ink`) : texte, texte du bouton jaune et son contour 2 px, fond des snackbars.
- **Gris mousse** (`Charte.muted`) : texte secondaire, `bodySmall`, `labelSmall`, labels de champs.
- **Lisière** (`Charte.background`) : fond des pages (`scaffoldBackgroundColor`), aussi `theme_color` web `#F6F8F4`.
- **Blanc** (`Charte.surface`) : barre du haut, cartes, panneaux, champs, dialogues.
- **Filet** (`Charte.line`) : séparateurs, bordures de cartes. `outlineVariant`. Le bord d'un champ est en `Charte.muted` (`outline`) pour lire à 3:1.
- **Liste d'attente** (`Charte.waitingText` sur `Charte.waitingBackground`) ; **épuisé** (`Charte.spentBackground`) : ce qui ne sert plus, un bon dépensé.
- **Vert pâle** (`Charte.paleGreen`) : couverture absente, chips sélectionnés, panneau rendez-vous, notices info/terminé, statut confirmé.
- **Rouge sombre sur rose pâle** (`Charte.darkRed` / `Charte.palePink`) : complet, erreurs, annulé, lien « Annuler la réservation ».
- Paliers `surfaceContainer*` codés en dur dans `a2ColorScheme()` (`#eff3ed`, `#e9efe7`, `#e2e9e1`, `surfaceDim #e4ebe3`).

### Named Rules
**La règle du jaune rare.** Le jaune signifie « réserver, offrir, payer » ou l'étape à faire maintenant. Partout ailleurs, l'action est en vert d'ombre. Le badge « Plus que N places » est crème et encre : en jaune, il passait pour un bouton ; il n'apparaît dans le catalogue que s'il est urgent (`places_badge.dart`).

**La règle du vert qui ne parle pas.** Les verts vifs du dégradé ne portent jamais de texte ; le texte vert est en `shadowGreen`, le grand texte peut être en `iconGreen`.

## Typography

**Display Font:** Lato (embarquée, 400/700/800/900)
**Body Font:** Lora (embarquée, 400, 400 italique, 700)

**Character:** Un sans humaniste solide pour titrer et piloter l'interface, un serif littéraire pour raconter. L'italique Lora vert sert d'accent expressif dans un titre Lato (« Sortez observer *le vivant* », `home_hero.dart`).

`a2TextTheme()` (`lib/themes/theme.dart`), `letterSpacing: 0` partout sauf `labelSmall` (1).

### Hierarchy
- **Display** (Lato 900, `displayLarge` 44 / `displayMedium` 38 / `displaySmall` 32, interligne 1.08–1.1) : titre du héros (46–56 px desktop, 31 px téléphone), entrées du menu plein écran téléphone (`displaySmall`).
- **Headline** (Lato 800, 32 / 26 / 20, 1.15) : titres de page et de section ; `PublicPageHeader` et `SectionHeading` le surchargent à 34 px desktop, 26 et 25 px téléphone ; `headlineSmall` titre les dialogues.
- **Title** (Lato 800 18 / 700 16 / 700 14) : titres de carte (21 px desktop, 17 px téléphone dans `RambleWideCard`), titres de bloc, barre d'app.
- **Body** (Lora 16 / 15 / 14 muted, 1.5) : descriptions, pitch, avis (avis principal en italique 26/20 px).
- **Label** (Lato 700 16 / 14 / 12) : boutons (`labelLarge`), métadonnées et badges (`labelMedium`), `labelSmall` 12 px en muted espacé 1.
- **Overline** (`Overline`, `public_grid.dart` : Lato 800 12 px, capitales, espacement 1.4, vert d'ombre, jaune sur le footer) : sur-titre de chaque section (« AU PROGRAMME », « QUI VOUS ACCOMPAGNE »).

### Named Rules
**La règle des titres en casse normale.** Les titres ne sont jamais en capitales ; seuls les sur-titres, le tampon de date (« SAM 19 DÉC ») et « À OFFRIR » le sont.

## Layout

- **Grille publique unique** (`PublicLayout`, `PublicGrid`, `lib/features/navigation/public/public_grid.dart`) : contenu centré, 1240 px max marges comprises ; marges 40 px desktop / 20 px téléphone ; écart entre sections 96 / 56 px. Bascule desktop à **900 px** de large, à condition aussi que la largeur divisée par l'échelle du texte atteigne **640 px** (`PublicLayout.isWide`) : à 200 % de texte, la disposition téléphone s'applique jusqu'à environ 1280 px. Barre du haut, sections et footer partent du même bord.
- **Page** (`PublicPage`) : fond lisière, contenu qui défile, footer poussé en bas d'écran si le contenu est court, réserve au-dessus du footer pour l'homme aux jumelles (150 / 112 px). `bottomBar` pour une barre fixe (barre de réservation téléphone, `BookingBar`).
- **Parcours de réservation** (`tunnel_kit.dart`) : `TunnelPage` à largeur bornée, `TwoColumns` = contenu + aparté de 380 px sur desktop, une colonne sur téléphone (aparté avant si `asideFirst`).
- **Héros d'accueil** : desktop, texte à gauche et photo qui déborde à droite (à partir de 52 % de la largeur), hauteur min 560 ; téléphone, photo 300 px puis carte blanche qui la chevauche.
- **Responsive** : pas de navigation basse côté public ; burger + menu plein écran sous le seuil de `PublicLayout.isWide` (900 px, ou largeur / échelle du texte < 640 px). Dates de la fiche balade : retour à la ligne sur desktop, défilement horizontal sur téléphone.
- Héritage : `ScreenHelper` (`lib/themes/screen_helper.dart`, seuils 481/768, conteneur 984, marges 16/24/32) ne sert plus qu'aux formulaires et dialogues de `lib/core/`. L'Espace guide a ses propres seuils (600/1024, `ManagementBreakpoints`).

## Elevation & Depth

Plat par défaut : `elevation: 0` sur barre d'app, cartes et boutons, `surfaceTint` transparent. La profondeur vient du contraste blanc sur lisière et des filets. Deux familles d'ombres seulement :

### Shadow Vocabulary
- **Ombre de ticket** (décalage plein `Charte.shadowGreen`, 4×4 px, 3×3 en compact, sans flou) : uniquement le `CallToActionButton`. Le montant jaune de l'ovale reprend ce vert en contour.
- **Ombre de feuille** (`Charte.panelShadow`, vert-noir `#0b2a10` à 12 %, 8–10 % via `withAlpha` ; flou 16–24, décalage y 6–10) : panneaux flottants : `TunnelPanel` blanc, panneau de réservation, carte du héros téléphone, aperçu du bon, carte de solde ; inversée (y −4) pour les barres fixes du bas.

### Named Rules
**La règle de l'ombre unique.** Seul le bouton jaune a une ombre dure. Une carte de liste reste plate avec un filet ; seul un panneau qui porte une action ou un récapitulatif flotte.

## Shapes

Coins doux, arrondis croissants avec la taille de l'objet : 8 px tampons et vignettes, 12 px boutons/champs/notices, 16 px cartes, 20 px panneaux, dialogues et haut des feuilles du bas, 99 px pilules (chips, badges, statuts). Exceptions de forme assumées : ovale elliptique du prix (`Radius.elliptical(100, 64)`, incliné de 0.07 rad), photo du héros arrondie seulement en bas à gauche (40 px), carte héros téléphone arrondie à droite (28 px), « À OFFRIR » à angles vifs incliné de −0.05 rad. Pointillés (`DashedLine`, `TicketBand`, `TicketBox` : traits 7 px / pas 12 px, 2 px d'épaisseur) pour tout ce qui évoque le ticket.

## Components

### Buttons
- **Appel à l'action** (`CallToActionButton`, `call_to_action_button.dart`) : jaune, texte encre Lato 900 16 px, contour encre 2 px, ombre de ticket. 52 px de haut ; variante `.compact` 44 px, coins 10, dans la barre du haut ; `expand` pour pleine largeur. Désactivé : opacité 0.45, sans ombre. Uniquement pour réserver, offrir, payer.
- **Principal** (`FilledButton`) : vert d'ombre, texte blanc `labelLarge`, 52 px min, padding 14×22, coins 12.
- **Contour** (`OutlinedButton`) : texte et bordure 1.5 px vert d'ombre. **Texte** (`TextButton`) : vert d'ombre.
- **Liens** : `ArrowLink` (souligné vert + flèche, « Tout le programme → »), `ActionLink` souligné (« Modifier », « Retirer »), `BackLink` (« ← Mes réservations »).

### Chips
- **Style** : blanc, bordure `Charte.line`, pilule, `labelMedium`, sans coche ; sélectionné en vert pâle (`chipTheme`).
- **Badges** : `PlacesBadge` (crème + encre ≤ 3 places, rose/rouge complet, vert pâle sur la fiche), `BookingStatusPill` (jaune à confirmer maintenant, crème à confirmer/payer, vert pâle confirmé, gris liste d'attente, rose annulé, icône + Lato 800 12.5 px).

### Cards / Containers
- **Carte balade** (`RambleWideCard`) : blanche, coins 16, filet, pas d'ombre ; couverture à gauche (260 / 112 px) avec `DateStamp`, puis heure · durée · zone, titre, `GuidesLine`, « Aussi le … », `PriceOval` et badge.
- **Panneau** (`TunnelPanel`) : blanc coins 20, padding 20, ombre de feuille ; variante plate colorée (vert pâle pour le rendez-vous).
- **Boîte ticket** (`TicketBox`) : crème, pointillés ocre, coins 20 : récapitulatifs, « ce qui reste à faire ».
- **Notice** (`TunnelNotice`) : coins 12, padding 14, icône 19 px ; info/terminé vert pâle, avertissement crème, erreur rose.

### Inputs / Fields
- **Style** : `OutlineInputBorder` coins 12, fond blanc (blanc aussi au survol : gris se lirait désactivé), bordure `muted` (3:1), padding 14, label Lora muted.
- **Focus** : bordure vert d'ombre 2 px, label flottant vert. **Erreur** : rouge sombre 2 px, message `bodySmall` rouge, jusqu'à 3 lignes.

### Navigation
- **Barre du haut** (`PublicTopBar`) : blanche, filet 3 px `accentTop` en bas. Desktop 80 px : logo 42 px, « Balades », « Mes réservations » (courant en Lato 800 vert + `AccentRule` 20×3), puis « Vous êtes guide ? » en muted et le CTA compact « Offrir un bon cadeau ». Téléphone 60 px : logo 32 px + burger.
- **Menu téléphone** (`PublicMenu`) : plein écran blanc, fondu 200 ms, entrées en `displaySmall`, courante en vert + pastille dégradée, CTA jaune, liens secondaires en bas, la créatrice en bas à droite.
- **Footer** (`PublicFooter`) : vert d'ombre plein, texte blanc 80 %, sur-titres jaunes, logo sur cartouche blanc coins 14, l'homme aux jumelles debout dessus.

### Ovale prix (signature)
`PriceOval` : légende encre Lato 900 (11 px au moins, sans mise à l'échelle) au-dessus du montant jaune Lato 900, cerné de vert d'ombre tout autour, sur le dégradé du logo, incliné ; largeur 72–110 px. Légende « DÈS » si la balade a plusieurs tarifs, « EX. » pour un montant d'exemple (bande bon cadeau).

### Montants
Un espace insécable précède toujours « € » (`euros()` dans `ramble_facts.dart`, `formatCents()` / `formatMoney()` dans `reservation_format.dart`, `\u00a0€` dans un texte écrit à la main), comme avant « ? » et « ! » dans les titres du parcours.

### Illustrations
Trois personnages au trait noir (`assets/illustrations/*.webp`), toujours décoratifs (`ExcludeSemantics`) sauf états vides où ils portent un `semanticLabel`. Ancrés : l'homme aux jumelles sur le footer, la femme au panier sur la bande bon cadeau, la créatrice près du héros, du menu et des confirmations.

### Focus et cibles
- Les contrôles Material (boutons, champs, chips) gardent leur focus thémé. Tout contrôle maison à base d'`InkWell` (carte, case du calendrier, tuile de date ou de montant, ligne de réservation, question de FAQ, lien texte) est enveloppé dans `FocusRing` (`lib/core/widgets/focus_ring.dart`) : anneau encre 2 px, 2 px autour, au clavier seulement, rien au repos. Il se pose hors du `Material` qui découpe, avec le `borderRadius` du contrôle ; jaune sur le footer.
- Une cible tactile fait 48 px au moins (`BackLink`, `ActionLink`, bascule « Choisir une date ») ; deux liens d'action voisins sont espacés de 24 px.

### Titres de page
Chaque page publique passe `title:` à `PublicPage` / `TunnelPage` / `NarrowPurchasePage` : le titre qu'elle affiche (« Le programme des balades », le titre de la balade, « Qui vient ? », « Mes réservations »…), montré « … · Balade EcoLogique » dans l'onglet ; l'accueil garde le seul nom du site.

### Mouvement
Minimal : fondu `Curves.easeInOutCirc` entre pages sur le web, transitions natives sur Android et iOS (`routes.dart`), fondu 200 ms du menu, défilement 400 ms `easeInOut` vers une section du formulaire bon cadeau. Pas d'animation décorative ; la réduction des animations système n'est pas encore lue.

## Do's and Don'ts

### Do:
- **Do** passer par `Charte.*` et le thème (`Theme.of(context).textTheme`, `colorScheme`) pour toute couleur et tout style.
- **Do** utiliser `CallToActionButton` pour réserver, offrir ou payer, et `FilledButton` vert d'ombre pour toute autre action principale.
- **Do** ouvrir chaque section publique par `SectionHeading` / `Overline` et la poser dans un `PublicGrid`.
- **Do** suivre l'échelle d'arrondis 8 / 12 / 16 / 20 / 99 selon la taille de l'objet.
- **Do** écrire au vouvoiement, en phrases courtes qui disent quoi faire et quand, avec le vocabulaire de `../GLOSSARY.md`.
- **Do** garder les illustrations décoratives hors de l'arbre sémantique.
- **Do** poser `FocusRing` sur tout contrôle maison, et donner un `title:` à toute nouvelle page.

### Don't:
- **Don't** mettre du jaune hors des trois gestes clés et des urgences réelles.
- **Don't** écrire du texte dans les verts du dégradé ni en rouge cadeau en petit corps.
- **Don't** titrer en capitales ni réintroduire de lettre-espacement sur les titres.
- **Don't** donner l'ombre décalée du ticket à autre chose que le bouton jaune.
- **Don't** emmener le bouton jaune, l'ovale ou « À OFFRIR » dans l'Espace guide.
- **Don't** encadrer chaque bloc dans une carte : sur les pages publiques, le vide et les filets séparent.
