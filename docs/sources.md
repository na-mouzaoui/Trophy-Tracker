# Sources de données — étape A (spike)

Ce document résume comment l'application accède aux données, ce qui a été vérifié depuis
un appareil Android, les pièges connus et la stratégie de repli.

## Décision

**Go** : les deux sources publiques sont accessibles directement depuis l'application
(émulateur Android 15, `Pixel_dinar`), sans serveur ni clé d'API. L'accès reste isolé
derrière des interfaces (`TrophySource`, `GuideSource`) pour pouvoir ajouter un proxy
optionnel plus tard sans toucher au reste.

## PSN Trophy Leaders — listes de trophées

- Base : `https://psntrophyleaders.com`
- En-têtes : `User-Agent` explicite, `X-Requested-With: XMLHttpRequest` pour les POST.
- Délais : 15 s (connexion), 25 s (réception) ; 1 nouvel essai sur 5xx.

### `POST /game/autocomplete` (form : `search_char={texte}`)

Réponse JSON : `{ "success": true, "data": [ { "sort_title", "display_title", "platform",
"platinum", "gold", "silver", "bronze", "num_played", "image", … } ] }`.

- **`platform` est un masque de bits** : `1` PS3, `2` PS Vita, `4` PS4, `8` PS5, `16` PC.
  - `24` = PS5 + PC → **PS5** (cas de God of War Ragnarök PS5) ; `20` = PS4 + PC → PS4.
  - `12` = PS4 + PS5 : départager avec le suffixe du slug (`-ps4` / `-ps5`).
  - Ignorer tout ce qui n'a ni le bit PS4 ni le bit PS5.
- `sort_title` est le `slug` du jeu. Il peut déjà contenir des séquences encodées
  (`god-of-war-ragnar%c3%b6k-ps5`) : à utiliser tel quel dans l'URL, et à encoder une fois
  de plus quand il est passé dans un corps de formulaire (`%` → `%25`).
- Dédupliquer par titre + plateforme (garder le `num_played` le plus élevé).
- Attendu sur la fixture `psntl_search_astro_bot.json` : `astro-bot-ps5`, PS5, 63 trophées.

### `GET /game/view/{slug}` (HTML)

- Plateforme : `div.platformlabel.ps4` ou `.ps5` ; titre : `#gametitle` ; visuel : `img.gameImage`.
- Groupes : chaque ligne `<tr>` contenant `.dlc_header` ouvre un groupe (jeu de base puis
  packs DLC) ; le nom d'un DLC est dans `#dlctitle{n}`.
- Trophées : lignes `<tr class="trophyvalueN …">` avec `N` = 0 bronze, 1 argent, 2 or,
  3 platine. Dans chaque ligne :
  - nom : ancre `#trophytitle{id}` (un `*` suit parfois le nom des trophées secrets) ;
  - description : `#trophydescription{id}` ;
  - icône : `img.trophy-image.standard` ;
  - rareté : `td.sony_percent_earned` (pourcentage de joueurs) ;
  - trophée secret : classe `spoiler` sur la ligne.
- Attendu sur la fixture `psntl_game_astro_bot.html` : ASTRO BOT, PS5, **63 trophées**,
  **5 groupes** (44 + 6 + 3 + 5 + 5), **9 secrets**, platine #1 `Astro-nomical!` (EN),
  rareté 13.7.

### `POST /game/getTranslatedGameData` (form : `lang=2&game_id={slug}`)

Réponse JSON : `{ "success": true, "data": { "game_title", "trophies": [ { "trophy_id",
"title", "description" } ], "dlc": [ { "group_id", "title" } ] } }`.

- `game_id` doit être le slug **déjà encodé** (ex. `god-of-war-ragnar%25c3%25b6k-ps5` dans
  le corps) ; sinon la réponse est `{ "success": false }`.
- Couvre aussi les trophées et noms de DLC. Repli : textes anglais de la page.
- Attendu sur la fixture `psntl_game_astro_bot_fr.json` : 63 titres, #1 `Astro-nomique !`.

### Pièges et limites

- HTML non contractuel : tout parsing doit être couvert par des tests sur fixtures réelles.
- Cloudflare peut bloquer les rafales : pas d'appels concurrents, cache local agressif.
- Traductions parfois indisponibles ou partielles → repli anglais.

## PowerPyx — solutions et vidéos

- Base : `https://www.powerpyx.com`, API WordPress publique (`/wp-json/wp/v2/posts`).
- Recherche : `GET /wp-json/wp/v2/posts?search={titre} trophy guide&orderby=relevance&per_page=2`
  → articles avec `id`, `slug`, `link`, `title.rendered`, `content.rendered`.
  - `_fields` est ignoré et `/wp-json/wp/v2/search` répond 404 : la réponse est lourde
    (~250 Ko pour 3 articles). L'application limite `per_page`, classe les candidats par
    correspondance du titre et du slug, et ne garde que le meilleur guide.
  - Slugs fréquents : `{jeu}-trophy-guide-roadmap`, `{jeu}-trophy-guide`.
- Article complet (si la recherche ne renvoie pas le contenu) : `GET /wp-json/wp/v2/posts?slug={slug}` (~72 Ko de contenu pour Astro Bot).
- Le contenu contient les solutions par trophée (en anglais) et des vidéos intégrées
  (`youtube.com/embed/{id}` ou `youtube-nocookie.com/embed/{id}`).
- Attendu : recherche « Astro Bot trophy guide » → premier résultat
  `astro-bot-trophy-guide-roadmap`, contenu de 72 238 caractères, plusieurs vidéos, section
  platine présente.
- Pièges : entités HTML dans les titres (`&#038;`, `&#8217;`), guides DLC ou d'un autre jeu à
  écarter (score de correspondance du titre et du slug), formats de guide hétérogènes
  (tableaux modernes et anciens paragraphes `Assets/Trophyguides/{type}.png`), contenu en
  anglais → cache local (7 jours) et lien vers la source.
- Appariement : les noms de trophées du guide (anglais) sont comparés aux noms anglais
  d'origine conservés dans la base (`trophies.name_en`), après normalisation (accents,
  ponctuation, alias orthographiques US/UK).
- Traduction : les solutions anglaises sont traduites en français sur l'appareil (ML Kit,
  modèles téléchargés au premier usage) ; le résultat est mis en cache en base locale.

## PSTHC — solutions en français

- Base : `https://www.psthc.fr`.
- Recherche : `GET /search?q={titre}` (HTML), cartes `div.horizontal-game-block.game` avec
  titre, plateforme (`jeu-pf-ps5`…), nombre de trophées et lien de guide éventuel.
- Guide : `GET /games/{slug}/guide`, puis pages DLC `GET /games/{slug}/guide/dlc/{id}`
  découvertes depuis les liens de la page de base. Chaque trophée est une
  `div.guide_line` (`data-name`, `data-niveau`, `.guide_trophy_guide`) ; les vidéos sont des
  `<div class="youtube" data-embed="{id}">`. Les pages DLC contiennent les trophées des
  extensions (Astro Bot : 44 entrées de base + 4 pages DLC = 63 entrées).
- Sélection : même score de correspondance titre/plateforme que PowerPyx, puis validation
  en vérifiant que le guide couvre réellement les trophées du jeu (≥ 25 % des trophées).
  Les noms français des trophées PSNTL sont utilisés pour l'appariement.
- Les solutions sont déjà en français : pas de traduction ML Kit pour cette source.
  Cache local 7 jours par source (`guide_cache`).
- Validation du 31/12/2026 : Astro Bot → `astro-bot-ps5` (63 entrées, 63/63 trophées
  appariés) ; God of War (PS4) → `god-war-ps4` (37 entrées, 37/37 appariés).
- Limites : HTML non contractuel, site français uniquement, pas d'API publique ; les jeux
  sans traduction française PSNTL peuvent avoir peu d'entrées appariées.

## Stratégie de repli

- Délais courts + 1 retry sur 5xx/408/429, puis erreur typée avec message clair.
- Dernière liste importée toujours consultable hors ligne (base locale).
- Guides consultés conservés hors ligne 7 jours en base locale, séparément par source.
- Si la source choisie échoue ou ne couvre pas le jeu : le panneau propose de réessayer et
  un lien de recherche YouTube, jamais bloquant. L'utilisateur peut changer de source dans
  les paramètres.
- Sources isolées derrière des interfaces : un proxy optionnel pourra être ajouté plus tard
  sans modifier le reste de l'application.

## Validation sur appareil

- Date : 30/12/2026 — émulateur Android 15 (`Pixel_dinar`, 1080×2400), réseau direct.
- Commande : `flutter test integration_test/source_spike_test.dart -d emulator-5554`.
- Résultat : voir la section « Journal du spike » ci-dessous (code de spike supprimé après
  validation, fixtures conservées).

### Journal du spike

Exécuté le 30/12/2026 sur l'émulateur `Pixel_dinar` (Android 15, 1080×2400), via
`flutter test integration_test/source_spike_test.dart -d emulator-5554` — réseau direct,
sans proxy :

```text
SPIKE psntl.search("astro bot") -> 2 résultats
SPIKE psntl.game(astro-bot-ps5) -> PS5 | ASTRO BOT | 63 trophées | 5 groupes | 9 trophées secrets
SPIKE psntl.fr(astro-bot-ps5) -> 63 titres | #1 = Astro-nomique !
SPIKE powerpyx.findGuide("Astro Bot") -> astro-bot-trophy-guide-roadmap | Astro Bot Trophy Guide & Roadmap | 72238 caractères | 21 vidéos | section platine : true
00:16 +2: All tests passed!
```

Conclusion : **go**. Les deux sources répondent et sont exploitables directement depuis
l'application. Le code de spike (clients HTTP et intégration) a été supprimé après
validation ; seules les fixtures et cette documentation sont conservées.

Remarque d'environnement (poste de développement) : Gradle utilisait un proxy d'entreprise
(`~/.gradle/gradle.properties`) injoignable sur le réseau Wi-Fi courant. Le build a été
relancé sans ce proxy ; penser à vider ce réglage si Gradle reste bloqué sur un autre réseau.

## Fixtures conservées (`test/fixtures/`)

| Fichier | Contenu |
| --- | --- |
| `psntl_search_astro_bot.json` | Réponse réelle de l'autocomplete pour « astro bot » |
| `psntl_game_astro_bot.html` | Page réelle du jeu ASTRO BOT (PS5) |
| `psntl_game_astro_bot_fr.json` | Traduction française réelle des 63 trophées |
| `powerpyx_search_astro_bot.json` | 3 premiers résultats réels de la recherche (champs id, slug, link, title) |
| `powerpyx_guide_astro_bot.json` | Article réel du guide Astro Bot (`slug=astro-bot-trophy-guide-roadmap`) |
| `powerpyx_guide_bloodborne.html` | Guide PowerPyx ancien format (Bloodborne) |
| `psthc_search_astro_bot.html` | Résultats réels de la recherche PSTHC pour « astro bot » |
| `psthc_guide_astro_bot.html` | Page réelle du guide PSTHC d'Astro Bot (jeu de base, 44 trophées) |
| `psthc_guide_astro_bot_dlc1.html` | Page réelle du premier DLC du guide PSTHC d'Astro Bot |
