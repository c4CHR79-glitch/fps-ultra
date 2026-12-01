# FPS Ultra — prototype FPS jouable (Godot 4)

Prototype en cours : petite arène jouable, systèmes FPS de base, trois variantes de blockout, et premier mode de connexion LAN expérimental. Les formes sont procédurales; ce n'est pas un jeu AAA fini.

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

## Réseau LAN (prototype)
Dans le panneau en haut à droite, un joueur clique **Héberger** et les autres entrent l'adresse IP locale de l'hôte puis cliquent **Rejoindre**. Le port UDP 2456 doit être accessible sur le réseau local et autorisé par le pare-feu.

Cette première intégration ENet synchronise la présence et la position des capsules des joueurs. Elle ne synchronise pas encore les tirs, dégâts, ennemis, armes, changement de carte, ni les conditions de victoire. Ce n'est pas un système prêt pour Internet/production; il faut ajouter réplication serveur autoritaire, validation complète, interpolation, reconnexion et tests réseau avant de l'exposer à des inconnus.

## Améliorations techniques de cette étape
- Brouillard atmosphérique et éclairage avec ombres.
- Sons synthétiques temporaires pour les tirs et le rechargement (pas des enregistrements réalistes).
- Feedback d'arme avec ADS, recul visuel, balancement à la marche et animation de rechargement simplifiée.
- Lobby LAN expérimental et capsules distantes.

## Limites / ressources à ajouter
Le dépôt ne contient pas de modèles 3D haute résolution, textures PBR, enregistrements audio réalistes, rig/animations avancées ni effets AAA. Il faut intégrer des assets avec licences compatibles et remplacer les placeholders. Le renderer actuel est Compatibility pour favoriser la compatibilité; pas de ray tracing activé. Aucun test de build Godot n'a été exécuté dans cette modification.
