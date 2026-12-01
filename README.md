# FPS Ultra — prototype FPS jouable (Godot 4)

Prototype en cours : le projet fournit une petite arène jouable et des systèmes de base. Les décors/armes/ennemis sont des formes procédurales de remplacement, pas des assets AAA.

## Lancer
1. Installer Godot 4.
2. Importer `project.godot`.
3. Lancer avec **F5**.

## Commandes
- **ZQSD** : déplacement
- **Maj** : sprinter (consomme l'endurance)
- **Ctrl** : s'accroupir
- **Espace** : sauter
- **Clic gauche** : tirer
- **Clic droit** : viser (ADS)
- **R** : recharger; après défaite, recommencer
- **1 / 2** : sélectionner fusil / pistolet
- **M** : changer entre trois blockouts de cartes
- **Échap** : libérer la souris

## Inclus dans ce prototype
- Déplacement FPS, visée ADS, recul visuel, bob léger de l'arme, endurance, santé, munitions et rechargement.
- Fusil et pistolet avec cadence, dégâts, dispersion et capacité distincts.
- Quatre ennemis avec poursuite, ligne de vue, tir et déplacement latéral/retrait rudimentaires.
- Trois variantes de carte blockout; quelques caisses/débris sont destructibles par les tirs.
- HUD, victoire/défaite et redémarrage.

## À faire pour la suite
Ce dépôt ne contient pas encore d'assets 3D/sonores, d'animations d'articulations, d'IA utilisant NavigationAgent3D et couverture tactique, de campagnes/modes, d'effets météo, de destruction physique, ni de multijoueur. Le son réel, les modèles/animations et les cartes détaillées nécessitent des ressources à ajouter et des tests dans Godot. Le multijoueur doit être conçu à part (architecture réseau, réplication, validation serveur, tests) et n'est pas activé dans cette version.

C'est un prototype de départ extensible; il n'est pas réaliste de promettre une qualité AAA complète avec quelques scripts procéduraux.
