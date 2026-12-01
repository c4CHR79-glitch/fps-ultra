# FPS Ultra — prototype jouable Godot 4

Ce dépôt contient un **prototype FPS jouable**, pas un jeu AAA fini. Il utilise des formes et matériaux procéduraux comme placeholders, sans modèles, textures ni sons externes.

## Lancer

1. Installer Godot 4.
2. Importer `project.godot` depuis le gestionnaire de projets.
3. Ouvrir le projet et appuyer sur **F6** (scène) ou **F5** (projet).

## Commandes

- **ZQSD** : déplacement (WASD fonctionne aussi selon la configuration clavier via les touches indiquées dans le script)
- **Maj** : sprint (consomme l'endurance)
- **Ctrl** : s'accroupir
- **Espace** : sauter
- **Clic gauche** : tirer
- **Clic droit** : viser (ADS)
- **R** : recharger / recommencer après la fin
- **1 / 2** : fusil / pistolet
- **Échap** : libérer la souris

## Fonctionnalités du prototype

- Arène 3D éclairée avec ombres, couvertures et collisions.
- Contrôles FPS, visée ADS, recul léger, deux profils d'armes, munitions et rechargement.
- Santé et endurance avec HUD.
- Ennemis qui poursuivent le joueur, tirent en ligne de vue et peuvent être neutralisés.
- Conditions de défaite et de victoire, avec redémarrage.

## Limites actuelles

Pas encore de campagne, multijoueur, navigation tactique avancée, animations d'armes, destructibilité, météo, audio spatial, ray tracing ni assets haute résolution. Ces éléments demandent du contenu, des outils et des tests supplémentaires. Le renderer est configuré en Compatibility pour favoriser la compatibilité; le ray tracing n'est pas activé.
