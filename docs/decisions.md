# Décisions techniques

Journal court des choix structurants. Une décision = un titre, un contexte, un choix, une conséquence.

## 0001 — État : Riverpod

- **Contexte :** plusieurs écrans partagent la bibliothèque, la progression et les réglages ; les tests doivent être simples.
- **Choix :** `flutter_riverpod` (providers et `Notifier`), sans génération de code pour l'instant.
- **Conséquence :** pas de dépendance à `BuildContext` dans la logique ; les contrôleurs se testent isolément.

## 0002 — Navigation : go_router

- **Contexte :** trois onglets persistants (Bibliothèque, Recherche, Statistiques) et une page trophées par jeu à ouvrir par-dessus.
- **Choix :** `go_router` avec `StatefulShellRoute.indexedStack` pour les onglets et une route racine `/game?slug=…` pour la page trophées (paramètre en query pour préserver les slugs encodés de PSNTL).
- **Conséquence :** chaque onglet garde son état ; la page trophées couvre la navigation basse et se ferme avec le bouton retour.

## 0003 — Stockage local : Drift

- **Contexte :** la progression doit survivre au redémarrage et fonctionner hors ligne.
- **Choix :** SQLite via Drift (schéma v4 : `games`, `trophy_groups`, `trophies` avec `earned_at` nullable et `name_en`, `guide_cache`, `translations`, `app_settings`), dépôt `LibraryRepository` exposant des flux réactifs.
- **Conséquence :** la base locale est la source de vérité côté application ; le réseau ne sert qu'à importer un jeu et ses guides. Les migrations sont explicites (`onUpgrade`). Les codes générés (`app_database.g.dart`) sont versionnés.

## 0004 — Accès direct aux sources publiques

- **Contexte :** pas de serveur à héberger ; l'application doit être autonome sur le téléphone.
- **Choix :** appels HTTP directs depuis l'application vers PSN Trophy Leaders et l'API WordPress de PowerPyx, isolés derrière des interfaces de dépôt.
- **Conséquence :** à valider par le spike de l'étape A (accès réseau, formats, limites) ; si une source devient inaccessible depuis mobile, un proxy optionnel pourra être ajouté sans toucher au reste.

## 0005 — Dépendances d'interface

- **Contexte :** Flutter 3.50 fournit les composants Material via le paquet `material_ui`.
- **Choix :** importer `package:material_ui/material_ui.dart` (comme le modèle Flutter actuel) et utiliser Material 3.
- **Conséquence :** pas d'import de `package:flutter/material.dart` dans le code de l'application.

## 0006 — Guides PowerPyx et cache local

- **Contexte :** les solutions par trophée proviennent de guides anglais PowerPyx ; la réponse de recherche est lourde et certaines listes ont été importées avant l'ajout des noms anglais.
- **Choix :** appels `dio` directs à l'API WordPress publique, parsing `html` en texte brut, appariement sur `trophies.name_en` (complété à la demande depuis PSNTL en anglais), cache Drift de 7 jours par jeu.
- **Conséquence :** les solutions restent consultables hors ligne une semaine ; la source ou les liens externes sont proposés en cas d'échec. Pas de notes personnelles à cette étape.

## 0007 — Traduction française des solutions sur l'appareil

- **Contexte :** les guides PowerPyx sont rédigés en anglais ; l'application n'a pas de backend et les API de traduction web publiques sont limitées ou peu fiables.
- **Choix :** traduction anglais → français avec ML Kit sur l'appareil (`google_mlkit_translation`), découpage par ligne et par phrase, résultat mis en cache en base locale (`translations`) et en mémoire.
- **Conséquence :** la traduction fonctionne hors ligne après le téléchargement automatique des modèles au premier usage (premier affichage plus lent) ; en cas d'échec, la solution source reste affichée avec un bouton « Réessayer la traduction ».

## 0008 — Source des solutions au choix : PowerPyx ou PSTHC

- **Contexte :** PowerPyx couvre largement les jeux mais en anglais ; PSTHC propose des guides en français, sans API publique et avec des slugs parfois différents de PSNTL (`god-war-ps4`).
- **Choix :** réglage « Source des solutions » dans l'écran Paramètres (accessible depuis la Bibliothèque), persisté dans `app_settings`. PowerPyx reste la source par défaut. Le cache des guides est séparé par source (`gameSlug::source`), et la traduction ML Kit est ignorée pour PSTHC (solutions déjà en français).
- **Conséquence :** l'utilisateur choisit la langue/le fournisseur ; chaque source est validée par appariement des trophées avant d'être retenue, et un changement de source recharge le guide à la prochaine ouverture d'un trophée.
