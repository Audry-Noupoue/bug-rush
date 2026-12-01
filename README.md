# Bug Rush

**Créateur : Audry Noupoue**

## Introduction

Bug Rush est un jeu de plateforme et d’aventure en 2D développé avec Godot et GDScript. Le joueur incarne un criquet qui doit parcourir deux niveaux, ramasser des médailles, éviter les araignées et atteindre la sortie avant de perdre ses trois vies. Le deuxième niveau propose une quête dans un labyrinthe nocturne.

## Concepts utilisés

- Génération procédurale du terrain.
- Machine à états finis de l’araignée.
- Système de quête.
- Sauvegarde de la progression et des scores.

### 1. Génération procédurale du terrain

La génération procédurale consiste à créer automatiquement du contenu à l’aide d’un algorithme. Dans le premier niveau, des sections de sol, des plateformes fixes ou mobiles, des ponts, des médailles, des checkpoints et des obstacles sont générés automatiquement. Les positions sont déterminées selon les dimensions du terrain et des valeurs aléatoires. Un système de réservation des zones limite la superposition des éléments. Cette approche permet de varier le parcours à chaque partie.

**Emplacement :** `scripts/generateur_terrain.gd` et `scenes/main.tscn`.

**Source de référence :** [Documentation Godot — Génération de nombres aléatoires](https://docs.godotengine.org/en/stable/tutorials/math/random_number_generation.html).

![Génération procédurale](documentation/generation_procedurale.png)

*Figure 1 — Terrain généré automatiquement dans le niveau 1.*

### 2. Intelligence artificielle de l’araignée (FSM)

Dans Bug Rush, les araignées sont contrôlées par une intelligence artificielle basée sur une machine à états finis (Finite State Machine ou FSM). Cette technique permet aux ennemis d’adapter automatiquement leur comportement en fonction de la position du joueur et de leur environnement.

L’intelligence artificielle de l’araignée repose sur quatre états :

- **Patrouille :** elle se déplace dans une zone déterminée en recherchant le joueur.
- **Poursuite :** elle détecte le criquet et se dirige vers lui lorsqu’il entre dans sa zone de détection.
- **Attaque :** elle attaque le joueur lorsqu’il est suffisamment proche, lui faisant perdre une vie.
- **Retour :** elle revient vers sa position initiale lorsque le joueur sort de sa zone de détection.

Les transitions entre ces états sont déterminées principalement par la distance entre l’araignée et le criquet. Des RayCast2D permettent également à l’intelligence artificielle de détecter les obstacles et les limites du terrain afin d’adapter ses déplacements.

Cette approche permet de rendre les ennemis autonomes, dynamiques et plus réalistes, tout en augmentant la difficulté du jeu.

**Emplacement dans le projet :**
- `scripts/araignee.gd`
- `scenes/ennemis/araignee.tscn`

**Sources de référence :**
- [Game Programming Patterns — State](https://gameprogrammingpatterns.com/state.html)
- [Documentation Godot — RayCast2D](https://docs.godotengine.org/en/stable/classes/class_raycast2d.html)

![Intelligence artificielle de l’araignée](documentation/machine_etats.png)

*Figure 2 — Fonctionnement de l’intelligence artificielle et transitions entre les différents états de l’araignée.*

### 3. Système de quête

Le deuxième niveau utilise un labyrinthe fixe représentant une forêt nocturne. Contrairement au premier niveau, le terrain repose sur une image complète munie de collisions. Le joueur doit récupérer cinq lucioles et libérer trois insectes prisonniers avec une touche d’interaction. La sortie reste verrouillée tant que la quête est incomplète. Le HUD affiche la progression des objectifs.

**Emplacement :** `scripts/quete.gd`, `scripts/niveau_2.gd` et `scenes/niveau_2.tscn`.

**Source de référence :** [Documentation Godot — Les signaux](https://docs.godotengine.org/en/stable/getting_started/step_by_step/signals.html).

![Quête du niveau 2](documentation/quete.png)

*Figure 3 — Exploration du labyrinthe nocturne.*

### 4. Sauvegarde de la progression et des scores

Le deuxième niveau se déverrouille après une victoire au premier niveau. Le joueur peut obtenir trois étoiles : une pour la victoire, une pour avoir ramassé au moins 70 % des médailles et une pour avoir respecté le temps objectif (120 secondes au niveau 1 et 180 secondes au niveau 2).

Le système de sauvegarde conserve les trois meilleurs scores de chaque niveau, les étoiles et le meilleur temps de victoire dans un fichier JSON situé dans `user://`. Les scores sont présentés dans le menu de fin de partie.

**Emplacement :** `scripts/progression.gd`, `scripts/main.gd` et `scripts/game_over_menu.gd`.

**Source de référence :** [Documentation Godot — Sauvegarde des parties](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html).

![Résultats et meilleurs scores](documentation/resultats.png)

*Figure 4 — Écran de fin de partie et récompenses.*

## Aide intégrée

Un menu Instructions distinct du menu principal présente les objectifs, les récompenses et les commandes du clavier, des manettes Xbox et PlayStation ainsi que de la borne arcade. Il indique également les raccourcis de débogage K (fin aléatoire) et F12 (statistiques RAM et FPS). Le menu Paramètres permet de régler le volume de la musique, les effets sonores et le plein écran.
