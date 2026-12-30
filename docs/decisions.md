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
- **Choix :** SQLite via Drift (schéma v1 : `games`, `trophy_groups`, `trophies` avec `earned_at` nullable), dépôt `LibraryRepository` exposant des flux réactifs.
- **Conséquence :** la base locale est la source de vérité côté application ; le réseau ne sert qu'à importer un jeu. Les codes générés (`app_database.g.dart`) sont versionnés.

## 0004 — Accès direct aux sources publiques

- **Contexte :** pas de serveur à héberger ; l'application doit être autonome sur le téléphone.
- **Choix :** appels HTTP directs depuis l'application vers PSN Trophy Leaders et l'API WordPress de PowerPyx, isolés derrière des interfaces de dépôt.
- **Conséquence :** à valider par le spike de l'étape A (accès réseau, formats, limites) ; si une source devient inaccessible depuis mobile, un proxy optionnel pourra être ajouté sans toucher au reste.

## 0005 — Dépendances d'interface

- **Contexte :** Flutter 3.50 fournit les composants Material via le paquet `material_ui`.
- **Choix :** importer `package:material_ui/material_ui.dart` (comme le modèle Flutter actuel) et utiliser Material 3.
- **Conséquence :** pas d'import de `package:flutter/material.dart` dans le code de l'application.
