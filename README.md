# Trophy Tracker

Application mobile Flutter pour suivre manuellement ses trophées PS4 et PS5 : chercher un jeu, ajouter sa liste de trophées, cocher ceux que l'on obtient et suivre sa progression — avec solutions, vidéos et statistiques, le tout stocké sur le téléphone et utilisable hors ligne.

> **État :** recherche de jeux (PSN Trophy Leaders), page trophées pour chaque jeu (jeu de base + DLC, traduction française), bibliothèque locale (Drift) avec filtres, tri, retrait d'un jeu et cochage persistant, écran statistiques, solutions et vidéos par trophée (PowerPyx ou PSTHC au choix dans les paramètres, cache local 7 jours ; traduction française sur l'appareil pour PowerPyx). Les notes personnelles et la sauvegarde arrivent aux étapes suivantes.

## Périmètre V1

- Recherche de jeux PS4 / PS5, consultation libre des trophées et ajout explicite à la bibliothèque.
- Fiche jeu : trophées du jeu de base et des DLC en sections séparées et repliables, platine / or / argent / bronze, rareté, trophées secrets, traduction française quand disponible.
- Cochage manuel, filtres Tous / Obtenus / Manquants, tout cocher / décocher par groupe, progression (pourcentage pondéré par type de trophée, comme sur PlayStation) et points trophées (15 / 30 / 90 / 300).
- Détail d'un trophée : solution du guide, vidéos, astuce personnelle, liens externes.
- Statistiques, export / import JSON, réinitialisation.
- Stockage local (SQLite) et fonctionnement hors ligne.

Hors périmètre V1 : compte PSN et import automatique, synchronisation cloud, tablettes et ordinateur.

## Stack

| Rôle | Choix |
| --- | --- |
| Framework | Flutter 3.50+ / Dart 3.14+ (Android et iOS) |
| État | `flutter_riverpod` |
| Navigation | `go_router` |
| Réseau | `dio` + `html` (analyse des pages) |
| Traduction | `google_mlkit_translation` (ML Kit, sur l'appareil) |
| Base locale | Drift (SQLite), flux réactifs |
| Qualité | `flutter_lints`, `flutter_test`, `integration_test` |
| CI/CD | GitHub Actions (format, analyse, tests, build APK) |

## Structure

```text
lib/
  main.dart
  app/            application, thème, routeur, coque à onglets
  core/           domaine (jeux, trophées, guides, progression), réseau PSNTL, PowerPyx et PSTHC, formatage, widgets
  features/
    library/      bibliothèque locale (Drift), dépôt et écran Bibliothèque (filtres, tri)
    search/       recherche de jeux
    game_detail/  page trophées d'un jeu (cochage, filtres, secrets, retrait, solutions)
    guides/       guides PowerPyx/PSTHC : cache local, appariement des solutions aux trophées
    settings/     préférences locales (source des solutions) et écran Paramètres
    stats/        écran Statistiques (palmarès global)
test/             tests unitaires et de widgets + fixtures réelles
integration_test/ tests d'intégration (étapes ultérieures)
docs/             décisions techniques et documentation des sources
```

## Développement

Prérequis : Flutter 3.50 ou plus récent (Dart 3.14+), SDK Android ou Xcode.

```bash
flutter pub get
flutter run                 # lance l'application sur l'appareil ou l'émulateur connecté
flutter analyze             # analyse statique (doit rester à 0 problème)
flutter test                # tests unitaires et de widgets
dart format lib test        # formatage
flutter build apk --debug   # APK de développement
```

La CI GitHub Actions rejoue formatage, analyse, tests et build APK à chaque poussée.

## Sources de données

- Listes de trophées : pages publiques de [PSN Trophy Leaders](https://psntrophyleaders.com).
- Solutions et vidéos : [PowerPyx](https://www.powerpyx.com) (anglais, traduit sur l'appareil) ou [PSTHC](https://www.psthc.fr) (français), source choisie dans les paramètres.

Le suivi est **manuel** : l'application ne se connecte pas à un compte PSN. Les listes et solutions sont en anglais lorsqu'aucune traduction n'est disponible.

Projet non officiel, sans affiliation avec Sony Interactive Entertainment. PlayStation, PS4 et PS5 sont des marques de Sony Interactive Entertainment.

## Feuille de route

| Étape | Contenu | Jalon |
| --- | --- | --- |
| 0 | Dépôt, socle Flutter, CI, écran Bibliothèque | `v0.0.1` |
| A | Spike des sources externes (PSNTL, PowerPyx) + fixtures + doc | fait |
| B | Domaine, base Drift, dépôt local, fiche jeu et cochage | fait |
| C | Source PSNTL, recherche, ajout de vrais jeux | fait |
| D | Statistiques, filtres et tri de la bibliothèque | fait |
| E | Guides, détail d'un trophée (solutions, vidéos, liens) | fait |
| F | Sauvegarde JSON, import / export, réglages | `v0.5.0` |
| G | Finition, accessibilité, performances, bugs terrain | `v0.9.x` |
| H | Tests d'intégration, signature, release | `v1.0.0` |

Les notes personnelles par trophée sont reportées à une étape ultérieure.

## Licence

Distribué sous licence MIT. Voir [LICENSE](LICENSE).
