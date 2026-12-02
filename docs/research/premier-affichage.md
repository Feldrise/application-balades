# Premier affichage de l'app web

Recherche pour [#23](https://github.com/Feldrise/application-balades/issues/23) (carte [#20](https://github.com/Feldrise/application-balades/issues/20)).
Question : que faire pour réduire l'écran blanc et le temps de premier affichage de l'app Flutter web, et à quel coût ?

Date : 2026-12-02. Flutter stable actuel : **3.50.1** (2026-11-20, d'après `releases_linux.json` de `flutter_infra_release`). L'app est buildée en local avec **3.44.6** (la prod tourne sur l'engine `83675ed276`, celui de 3.44.6). La doc docs.flutter.dev décrit 3.50.

## TL;DR, classé par gain / coût

| # | Action | Gain | Coût |
|---|--------|------|------|
| 1 | Écran de chargement HTML/CSS aux couleurs de la charte dans `web/index.html`, retiré à l'événement `flutter-first-frame` ; bootstrap inliné | L'écran blanc disparaît : quelque chose de la marque s'affiche dès que le HTML (~1 Ko) arrive, au lieu d'attendre ~4 Mo de JS + engine | ~1 h, aucun risque |
| 2 | Remplacer `GoogleFonts.getTextTheme("Lora"/"Lato")` par `GoogleFonts.loraTextTheme` / `latoTextTheme` (`lib/util.dart`) | **Mesuré : `main.dart.js` passe de 6,23 Mo à 4,95 Mo (gzip : 1,82 Mo → 1,38 Mo, -24 %)** | 2 lignes |
| 3 | Embarquer Lato/Lora en assets (`fonts:` du pubspec) et retirer `google_fonts` | Polices prêtes au premier frame (plus de bascule de police visible), plus d'appel runtime à fonts.gstatic.com pour la charte | ~1 h |
| 4 | Redimensionner `assets/logo.png` (1392x971, 517 Ko, affiché à 200 px de haut) | ~-480 Ko sur le splash Flutter | 10 min |
| 5 | Photos de couverture : redimensionner à l'upload côté API + `Cache-Control` sur `/uploads` | Les couvertures actuelles pèsent jusqu'à **1,6 Mo chacune** ; c'est le plus gros poste de la page d'accueil après le code | Ticket API (Go), reprise des images existantes |
| 6 | Passer à Flutter 3.50 + `--web-content-hash` + en-têtes de cache sur o2switch (`.htaccess`) | Visites suivantes quasi instantanées (aujourd'hui aucun `Cache-Control` n'est envoyé) | Montée de version + config serveur, ~demi-journée |
| 7 | Build WASM (`--wasm`, renderer skwasm) | Incertain : poids téléchargé équivalent, gain attendu sur la compilation/exécution, **Chromium seulement** (Safari/iOS retombe sur JS par défaut) | Config serveur obligatoire (`application/wasm`, compression), à mesurer avant d'adopter |
| 8 | Imports différés (`deferred as`) | Négligeable : tout le code de l'app pèse ~80 Ko sur ~4 Mo, l'admin ~50 Ko | Inutile, et incompatible avec `--web-content-hash` |

Recommandation : faire 1 à 4 tout de suite (une demi-journée au total, gain visible), 5 et 6 dans la foulée de la refonte, 7 seulement après mesure.

## État actuel (mesuré)

Setup : `web/index.html` est celui du template (aucun contenu dans `<body>` sauf `<script src="flutter_bootstrap.js" async>`), `build-web.sh` lance `flutter build web --dart-define=API_BASE_URL=...` (JS + CanvasKit), `lib/main.dart` affiche un `SplashScreen` Flutter (le logo PNG) pendant `authenticationProvider.init()`, puis le thème appelle `createTextTheme(context, "Lora", "Lato")` qui passe par `GoogleFonts.getTextTheme`.

Chaîne de chargement d'un visiteur sans cache sur https://balades.baladeecologique.com (en-têtes relevés avec `curl` le 2026-12-02) :

1. `index.html` (1,3 Ko) : **page blanche** jusqu'au premier frame Flutter.
2. `flutter_bootstrap.js` (requête séparée).
3. En parallèle :
   - `main.dart.js` : 6,2 Mo bruts, servi en Brotli par o2switch, **2,19 Mo transférés** ;
   - CanvasKit depuis le CDN Google (`www.gstatic.com/flutter-canvaskit/<engine>/chromium/canvaskit.wasm` : 1,65 Mo en Brotli, `max-age=31536000`). Le dossier `canvaskit/` servi par o2switch n'est pas utilisé par défaut : « By default, the app loads CanvasKit and Skwasm [...] from the `www.gstatic.com` CDN » ([deployment/web](https://docs.flutter.dev/deployment/web)).
4. `FontManifest.json` + police Roboto (téléchargée par l'engine depuis fonts.gstatic.com si aucune famille « Roboto » n'est déclarée, `lib/_engine/engine/canvaskit/fonts.dart`). L'engine attend les polices d'assets avant de lancer l'app : `await Future.wait([initializeRendererCallback(), _downloadAssetFonts()])` (`lib/_engine/engine/initialization.dart:154`, SDK 3.44.6).
5. Premier frame : `SplashScreen` avec `logo.png` (517 Ko, PNG 1392x971 non compressible).
6. Page d'accueil : appel API, puis `google_fonts` télécharge Lato/Lora en runtime depuis `https://fonts.gstatic.com/s/a/<hash>.ttf` (`google_fonts_descriptor.dart:35`) : le texte s'affiche d'abord dans la police de repli puis bascule.
7. Couvertures des balades via `NetworkImage` sur `/uploads/ramble/...` : stockées telles qu'uploadées (`api/helper/helper.go` décode le base64 sans redimensionner), relevé : 1 596 842 octets pour plusieurs couvertures, 284 659 pour d'autres, sans `Cache-Control`.

Autres constats serveur :
- Aucun `Cache-Control` sur `index.html`, `main.dart.js` ni `/uploads` (seulement `Last-Modified`), donc cache heuristique du navigateur.
- Les `.wasm` servis par o2switch ne sont **pas compressés** et n'ont pas de `Content-Type` (bloquant pour un build `--wasm`, voir §7).
- Le `flutter_bootstrap.js` en prod contient encore `serviceWorkerSettings`, déprécié (« remove `serviceWorkerVersion` declarations [...] and `serviceWorkerSettings` from `load()` », [initialization](https://docs.flutter.dev/platform-integration/web/initialization)).

Ordre de grandeur (non mesuré en navigateur) : ~4 Mo à télécharger avant le premier pixel, soit plusieurs secondes de blanc en 4G moyenne, plus la compilation du JS et du wasm.

## 1. Écran de chargement HTML/CSS

La doc officielle le recommande explicitement : « **Render an HTML loading shell**: Include lightweight HTML and CSS inside `web/index.html` (or update DOM state from the `onEntrypointLoaded` callback in `flutter_bootstrap.js`) so your app's users receive visual feedback while the engine initializes. » ([deployment/web, Cold-start latency](https://docs.flutter.dev/deployment/web)).

Mise en œuvre :
- Dans `<body>`, un `<div id="loading">` en CSS pur : fond vert `#13BE22` ou blanc, logo en SVG inline ou petit WebP, accroche courte en Lato/Lora via `<link>` Google Fonts ou polices système (le texte HTML n'a pas besoin des polices Flutter), indicateur animé en CSS jaune `#FFCB00`.
- Le retirer au premier frame. L'engine émet un événement DOM : `domWindow.dispatchEvent(createDomEvent('Event', 'flutter-first-frame'))` (`lib/_engine/engine/platform_dispatcher.dart:560`). Donc : `window.addEventListener('flutter-first-frame', () => document.getElementById('loading')?.remove(), {once: true})`. La doc d'initialisation montre aussi la variante avec `onEntrypointLoaded` (texte d'étape mis à jour à chaque phase).
- Inliner le bootstrap : remplacer `<script src="flutter_bootstrap.js" async>` par `<script>{{flutter_bootstrap_js}}</script>`. « Inlining eliminates an extra network round-trip before the browser begins downloading `main.dart.wasm` and the rendering engine. » ([deployment/web](https://docs.flutter.dev/deployment/web)).
- Faire correspondre l'écran HTML avec le `SplashScreen` Flutter (même fond, même logo, même position) pour éviter un saut visuel ; la doc perf signale que le retrait de l'indicateur ne doit pas décaler le contenu (CLS, [perf/web-performance](https://docs.flutter.dev/perf/web-performance)).
- Bonus SEO/partage : le shell HTML peut contenir un vrai `<h1>` et les balises Open Graph, lisibles avant Flutter.

Gain : supprime l'écran blanc perçu, sans changer le temps réel avant interaction. Coût : une heure. C'est le meilleur rapport gain/coût. Point d'attention : avec `--web-content-hash`, ne pas référencer `assets/...` en dur dans `index.html` (« receives a `404 Not Found` »), mettre le logo du shell dans `web/` ou inline.

## 2. `google_fonts` : arrêter de charger tout le catalogue

`GoogleFonts.getTextTheme(String)` résout la police par son nom à l'exécution, donc dart2js garde le catalogue complet des polices Google dans le bundle. Attribution des octets de `main.dart.js` par source map (build `--source-maps` de `origin/master`, 3.44.6) : `google_fonts` = **1 101 Ko, 28 % du code mappé**, plus que le framework Flutter (1 078 Ko).

Test fait : remplacer dans `lib/util.dart` les deux `GoogleFonts.getTextTheme(...)` par `GoogleFonts.loraTextTheme(baseTextTheme)` et `GoogleFonts.latoTextTheme(baseTextTheme)`, puis rebuild :

| | brut | gzip -9 |
|---|---|---|
| avant | 6 225 401 o | 1 820 116 o |
| après | 4 950 925 o | 1 376 875 o |

Soit **-1,27 Mo brut, -443 Ko compressé (-24 %)** sur le plus gros fichier du chemin critique, pour deux lignes. La signature de `createTextTheme` (noms en `String`) disparaît, ce qui est sans impact : elle n'est appelée qu'avec Lora/Lato.

## 3. Polices embarquées plutôt que téléchargées

Le README de [google_fonts](https://pub.dev/packages/google_fonts) (dernière version 9.0.0 ; l'app est en 6.3.3) : « HTTP fetching at runtime, ideal for development. Can also be used in production to reduce app size », « Matching font files found in assets are prioritized over HTTP fetching », et pour éviter la bascule visible : « use FutureBuilder and GoogleFonts.pendingFonts() ». `GoogleFonts.config.allowRuntimeFetching = false` coupe le réseau (`google_fonts_all_parts.g.dart:44`).

Option la plus simple : déclarer Lato et Lora dans la section `fonts:` du `pubspec.yaml` (fichiers TTF des seules graisses utilisées, licence OFL) et retirer `google_fonts`. Les polices d'assets sont attendues par l'engine avant le lancement de l'app (`initialization.dart:154`), donc :
- plus de bascule Roboto puis Lato/Lora visible sur la page d'accueil ;
- plus de dépendance runtime à fonts.gstatic.com pour la charte ;
- le reste du code `google_fonts` (HTTP, cache) sort aussi du bundle.

Coût : quelques centaines de Ko de TTF téléchargés en parallèle de CanvasKit (à limiter aux graisses réellement utilisées), une heure de travail. Alternative intermédiaire : garder `google_fonts`, mettre les TTF dans `google_fonts/` en assets et `allowRuntimeFetching = false`.

## 4. Logo du splash

`assets/logo.png` fait 517 Ko pour 1392x971 px et s'affiche à 200 px de haut (`SplashScreen`, `AppLogo`). Un export à ~600 px de large (2x/3x) en PNG optimisé ou WebP tient en quelques dizaines de Ko. Même fichier réutilisable dans le shell HTML (servi depuis `web/`). `logo.jpg` (13 Ko) est aussi déclaré en asset.

## 5. Images de la page d'accueil

Les couvertures (`coverImage`) et avatars sont servis bruts par `http.FileServer` (`api/pkg/router/router.go:46`), sans redimensionnement à l'upload ni `Cache-Control`. Relevé sur l'API de prod : plusieurs couvertures à 1,6 Mo, d'autres à 285 Ko. Une liste de balades en charge donc plusieurs Mo, et c'est ce que le visiteur regarde en premier sur une page d'accueil commerciale.

Pistes, côté API (issue dans `Feldrise/api-balades`) :
- redimensionner et recompresser à l'upload (largeur max ~1600 px, JPEG/WebP qualité ~80) et générer une vignette pour les cartes ;
- reprendre une fois les images existantes ;
- envoyer `Cache-Control: public, max-age=...` sur `/uploads` (les noms changent quand l'image change ? à vérifier, sinon versionner l'URL).

Côté Flutter, `cacheWidth` / `ResizeImage` réduisent la mémoire de décodage mais pas le téléchargement. Pour les images de la refonte (personnages de l'illustratrice, photos reprises du WordPress, en dur dans l'app) : les exporter à la taille d'affichage avant de les mettre en assets.

## 6. Cache et montée en 3.50

Flutter 3.50 apporte `--web-content-hash` : « Flutter inserts an eight-character truncated SHA-256 content hash [...] before the file extension of compiled entrypoints and every file under `build/web/assets/**` » ; cache recommandé `public, max-age=31536000, immutable` pour les fichiers hashés et `no-cache` pour `index.html`, `flutter_bootstrap.js`, etc. Requiert 3.50 ([deployment/web](https://docs.flutter.dev/deployment/web), [what's new](https://docs.flutter.dev/release/whats-new)).

Sur o2switch (Apache/LiteSpeed), un `.htaccess` dans le dossier publié suffit : en-têtes `Cache-Control` par motif de fichier, `AddType application/wasm .wasm`, compression des `.wasm`/`.mjs`. « Serve all `.wasm` files [...] with `Content-Type: application/wasm`, and pre-compress `.wasm`, `.mjs`, `.js`, fonts, and `assets/**` manifests with Brotli (`br`) and Gzip (`gzip`). »

Gain : surtout pour les visites suivantes (retour après partage, aller-retour Stripe). Le premier chargement n'en profite pas. À noter : `--web-content-hash` ne gère pas encore les imports différés (« does not yet support deferred imports »).

## 7. Renderer : CanvasKit vs skwasm (WASM)

Le renderer HTML n'existe plus ; restent CanvasKit et Skwasm ([renderers](https://docs.flutter.dev/platform-integration/web/renderers)). `flutter build web --wasm` produit les deux cibles et `flutter_bootstrap.js` choisit au démarrage ([wasm](https://docs.flutter.dev/platform-integration/web/wasm)) :
- en 3.50, WASM par défaut seulement sur Chromium 137+ ; Safari 26.2+ et Firefox 147+ sont capables mais désactivés par défaut (`wasmAllowList.webkit: false`, `gecko: false`). **Tous les navigateurs iOS restent donc sur JS + CanvasKit**, alors qu'on vise le mobile d'abord.
- multi-thread uniquement avec `Cross-Origin-Opener-Policy` / `Cross-Origin-Embedder-Policy`. Stripe s'affiche dans des iframes tierces ; la doc indique que COEP bloque les iframes cross-origin qui n'y adhèrent pas et conseille alors d'omettre ces en-têtes, l'app tournant en mono-thread ([embedding](https://docs.flutter.dev/platform-integration/web/embedding-flutter-web)).

Test fait : `flutter build web --wasm` compile sans erreur sur `origin/master` (les dépendances, dont `flutter_stripe_web`, sont compatibles). Tailles :

| | brut | gzip -9 |
|---|---|---|
| `main.dart.js` (JS) | 6,23 Mo | 1,82 Mo |
| `main.dart.wasm` + `.mjs` | 5,58 Mo | 1,98 Mo |
| CanvasKit chromium (JS) | 5,76 Mo | 2,19 Mo (1,65 Mo en br sur gstatic) |
| `skwasm.wasm` (WASM) | 3,58 Mo | 1,53 Mo |

Le volume téléchargé est du même ordre ; le gain attendu porte sur la compilation et l'exécution, que la doc ne chiffre pas (« can use multiple threads to render your application faster, with less jank »). Prérequis : servir `main.dart.wasm` compressé avec le bon `Content-Type` (aujourd'hui o2switch envoie les `.wasm` bruts, ce qui ferait télécharger 5,6 Mo). À n'envisager qu'après 1 à 6, en mesurant (marques User Timing `flutter_first_frame`, [wasm](https://docs.flutter.dev/platform-integration/web/wasm)) sur un Android milieu de gamme.

## 8. Chargement différé

Le web supporte les imports différés (« The web creates deferred components as separate `*.js` files », [deferred-components](https://docs.flutter.dev/perf/deferred-components)). Mais dans ce bundle, le code propre à l'app ne pèse qu'environ 80 Ko mappés (admin et guide ~50 Ko) ; l'essentiel est le framework, l'engine, `flutter_localizations` (358 Ko) et `google_fonts`. Différer l'admin ne gagnerait presque rien, au prix de `loadLibrary()` partout et d'une incompatibilité avec `--web-content-hash`. Pour WASM, le différé est désactivé par défaut (`--enable-wasm-deferred-loading`). À écarter.

## Hors périmètre

La FAQ Flutter recommande de sortir la page d'accueil marketing de Flutter (« consider separating your primary application experience [...] from your landing page », [faq](https://docs.flutter.dev/platform-integration/web/faq)). La carte #20 l'exclut ; le shell HTML du §1 en est la version minimale compatible.

## Méthode

- En-têtes de prod relevés par `curl` (avec `Accept-Encoding: gzip, br`).
- Builds `flutter build web` (3.44.6) sur une worktree de `origin/master` (`337ac74`) : JS avec `--source-maps`, WASM avec `--wasm`, et JS avec la modification de `lib/util.dart` (non commitée). Attribution des octets par lecture de `main.dart.js.map` (segments rattachés à leur fichier source).
- Sources engine lues dans `flutter_web_sdk/lib/_engine` du SDK 3.44.6.
