# Product

<!-- impeccable:product-schema 1 -->

> Fichier **inféré depuis le dépôt** (code, textes de l'interface, `../GLOSSARY.md`, `../docs/adr/`, tests), sans entretien avec l'équipe. Chaque fait cite sa source ; ceux marqués _(inféré)_ sont des déductions à faire valider. Le vocabulaire métier fait foi dans `../GLOSSARY.md`.

## Platform

adaptive

Une seule app Flutter servie sur le web (`web/`, `build-web.sh`, PWA « Balade EcoLogique », `web/manifest.json`) et empaquetée pour Android et iOS (`android/`, `ios/`, `flutter_launcher_icons` dans `pubspec.yaml`). Le langage visuel est aujourd'hui le même partout (Material 3 thémé par la charte, `lib/themes/theme.dart`) ; « adaptive » engage à respecter les garanties de chaque OS (zones sûres, retour système, taille de texte, réduction des animations) sans changer d'identité.

## Users

- **Grand public, personne qui réserve** : un particulier de Rennes ou des environs qui cherche une sortie nature guidée, souvent pour un groupe familial (tarifs « Adulte » / « Enfant », « Dès 6 ans », `lib/features/home/widgets/home_hero.dart`). Il parcourt le programme, réserve pour un ou plusieurs participants, confirme 3 jours avant puis paie (`../GLOSSARY.md`, ADR 0001-0003).
- **Acheteur de bon cadeau** : offre une balade sans choisir la date (« Offrez une balade, ils choisiront la date », `home_gift_band.dart`) ; le bénéficiaire consulte ensuite le **solde** (`/bon-cadeau/solde`).
- **Guides** (Espace guide, `/admin`) : naturalistes indépendants qui publient leurs balades et suivent réservations, présences et bons cadeaux. Surface distincte, hors du périmètre de ces docs (`lib/features/admin/`).
- **Groupes** (écoles, entreprises, centres de loisirs) : traités hors plateforme, sur devis par email (`public_footer.dart`).

Usage mobile probable en majorité pour le grand public _(inféré : soin apporté au téléphone, barre de réservation fixe, tests `test/gift_vouchers/phone_width_test.dart`)_.

## Product Purpose

Faire découvrir la nature proche (« Sortez observer le vivant, tout près de chez vous ») en rendant simple la réservation de balades et ateliers animés par des guides naturalistes, à Rennes et en Brocéliande. Le site rassemble le programme de plusieurs guides, gère les places restantes et la liste d'attente, la confirmation, le paiement en ligne (Stripe, `flutter_stripe`) et la vente de bons cadeaux.

Succès _(inféré)_ : une réservation menée au bout sans friction depuis un téléphone, des balades remplies, des bons cadeaux vendus.

## Positioning

- Un collectif de **guides nature indépendants** nommés et présentés (Vera Lorenzetti, Valentin Legendre, Val Fortina, `lib/features/guides/presented_guides.dart`), pas une place de marché anonyme.
- Ancrage local strict : zones Rennes et Brocéliande (`../GLOSSARY.md`, « Zone »).
- Petits groupes (« 8 à 10 personnes », « 1h30 à 2h », « Guides naturalistes diplômés », `home_hero.dart`).
- **Réserver sans payer** : on réserve, on confirme 3 jours avant, et le paiement reste possible jusqu'après la balade (ADR 0002, 0003 ; textes de `tunnel_kit.dart` / page réservation).
- **Bon cadeau** valable 12 mois sur toutes les balades payées en ligne, quel que soit le guide (`../GLOSSARY.md`).

## Operating Context

- Parcours public : accueil `/` → programme `/balades` (filtre par zone, calendrier mensuel) → fiche balade `/balades/:id` → `reserver` → `reservee` ; puis `/mes-reservations/:id` → `confirmer` → `paiement` → `payee` (`lib/features/navigation/routes.dart`).
- Bon cadeau : `/bon-cadeau` → `paiement` → `merci` ; reçu en PDF prêt à imprimer, avec un **code** ; `/bon-cadeau/solde` pour consulter le solde.
- Connexion sans mot de passe : code à 6 chiffres reçu par email (`lib/features/authentication/login_page.dart`), écran unique `/connexion` aussi pour l'Espace guide.
- Emails envoyés par l'API (confirmation, rappels) ; contact `contact@baladeecologique.com`, Instagram `balade_ecologique` (`public_links.dart`).
- Une même balade peut avoir plusieurs dates ; l'app les regroupe par titre identique (`ramble_facts.dart`, l'API ne les lie pas).

## Capabilities and Constraints

- Statuts de réservation montrés au client : à confirmer maintenant, à confirmer, à payer, confirmée/payée, liste d'attente, annulée (`BookingStatusPill`, `tunnel_kit.dart`). Une réservation n'est jamais scindée ; elle passe en liste d'attente en entier.
- Places (`places_badge.dart`, `ramble_facts.dart`) : « Complet · liste d'attente » à 0 place restante ou moins ; « Plus que N places » de 1 à 3 places ; au-delà, aucun badge dans le catalogue et le nombre exact (« 8 places restantes ») sur la page balade.
- Bon cadeau accepté seulement sur les balades payées en ligne (`booking_panel.dart`).
- Français uniquement (`flutter_localizations`, textes en dur dans le code) ; dates et montants au format français (« 12,50 € », « SAM 19 DÉC »).
- Polices Lato et Lora embarquées et sous-ensemblées au latin (`pubspec.yaml`).
- Thème clair uniquement, pas de thème sombre (`lib/main.dart`).
- Vocabulaire : employer les termes de `../GLOSSARY.md` (balade, guide, tarif, places restantes, personne qui réserve, participant, confirmation, bon cadeau, code, solde). « Ramble » ne vit que dans le code.
- Non décidé / absent : avis clients dynamiques, comptes « favoris », paiement des groupes en ligne.

## Brand Commitments

- Nom : **Balade EcoLogique** ; logo horizontal et pastille (`assets/images/logo.webp`, `logo-pastille.webp`, `lib/core/widgets/app_logo.dart`).
- Charte « A2 Forêt + Ticket » tirée du PDF du bon cadeau : conservée telle quelle (`lib/themes/charte.dart`, détail dans `DESIGN.md`).
- Illustrations au trait des personnages maison : la créatrice, la femme au panier, l'homme aux jumelles (`assets/illustrations/`).
- Voix : vouvoiement, phrases courtes et concrètes, chaleureuses sans familiarité (« Vous confirmez 3 jours avant, et payez à ce moment-là. », « Ce code est incorrect. Vérifiez le code reçu par email… »).

## Evidence on Hand

- **Avis Google** réels, recopiés dans l'app : Stefania P., Maéva C., Daheron F., Emmanuelle B. (`lib/features/home/widgets/home_reviews.dart`), affichés en 5 étoiles. Aucune note moyenne ni nombre d'avis n'existe : ne pas en inventer.
- **Photos** : groupe aux Gayeulles (`assets/images/accueil-gayeulles.webp`), portraits des trois guides (`assets/images/guide-*.webp`). Les couvertures de balades viennent de l'API.
- **Faits affichés** : « Dès 6 ans », « 8 à 10 personnes », « 1h30 à 2h », « Guides naturalistes diplômés » (`home_hero.dart`).
- Absents, à ne pas fabriquer : chiffres de fréquentation, presse, labels, partenaires, témoignages supplémentaires.

## Product Principles

1. **Le vivant d'abord** : la balade, le guide et le lieu sont le contenu ; l'interface les sert.
2. **Réserver doit rester léger** : on peut réserver sans payer, et chaque étape dit ce qui reste à faire et quand.
3. **Des personnes, pas une plateforme** : guides nommés, avec photo et spécialités ; contact humain par email.
4. **Dire vrai sur les places** : l'urgence (jaune) n'apparaît que quand elle est réelle ; complet = liste d'attente, jamais une impasse.
5. **Le bon cadeau est un objet** : il reprend le ticket imprimé (pointillés, ovale, « À OFFRIR »), c'est l'ancre de la charte.

## Accessibility & Inclusion

Pas de norme imposée trouvée dans le dépôt. Pratiques en place : `Semantics` sur les éléments composés (badge prix, étoiles, liens de navigation marqués `selected`), illustrations décoratives en `ExcludeSemantics`, photos avec `semanticLabel`, messages d'aide et d'erreur qui passent à la ligne sur téléphone (`theme.dart`). Public familial, enfants compris (« Dès 6 ans »). À vérifier : contrastes des petits textes `Charte.muted`, réduction des animations, agrandissement du texte.
