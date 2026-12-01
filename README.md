# FPS Ultra — prototype FPS coop LAN (Godot 4)

Prototype coopératif en réseau local : les joueurs coopèrent contre les bots. Pas de PvP dans cette version.

## Lancer
1. Installer Godot 4 et importer `project.godot`.
2. Appuyer sur **F5**.
3. L'hôte clique **Héberger**; les autres saisissent l'adresse IP LAN de l'hôte et cliquent **Rejoindre**. Autoriser le port UDP **2456** dans le pare-feu local si nécessaire.

## Commandes
- **ZQSD** déplacer, **Maj** sprinter, **Ctrl** s'accroupir, **Espace** sauter
- Clic gauche tirer, clic droit viser, **R** recharger, **1/2** choisir arme
- **M** changer de carte (demande au serveur), **Échap** libérer la souris

## Synchronisation du prototype
- Positions/orientations et posture des joueurs distants, sons synthétiques de tir et animation visuelle des capsules.
- Bots simulés sur l'hôte, avec synchronisation périodique de leurs positions et de leur état vivant.
- Tirs des clients validés par le serveur avec cadence limite et raycast autoritaire contre bots/couvertures destructibles.
- Carte, score et destructions propagés depuis l'hôte.

## Limites importantes
Ce code est un prototype pédagogique : les bots attaquent actuellement le joueur local de l'hôte; santé/munitions des coéquipiers, matchmaking, interpolation avancée, prédiction réseau, anti-triche robuste et serveur dédié ne sont pas finalisés. Le mode coop LAN doit être testé avec plusieurs instances Godot sur un même réseau. Les sons restent synthétiques, les capsules et l'arme sont des placeholders, et aucune ressource AAA n'est fournie. Pas de PvP.
