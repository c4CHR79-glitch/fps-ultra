# FPS Ultra — prototype FPS coop LAN

Prototype Godot 4 en cours de développement. Les ennemis ont maintenant une silhouette cubique façon personnage voxel, avec tête/visage, casque, uniforme, bras/jambes animés et fusil visible. Les éléments sont des meshes procéduraux temporaires.

## Jouer
- Importer `project.godot` dans Godot 4 puis lancer avec **F5**.
- **ZQSD** déplacer, **Maj** sprinter, **Ctrl** s'accroupir, **Espace** sauter.
- Clic gauche tirer, clic droit viser, **R** recharger, **1/2** changer d'arme, **M** changer de carte.
- Coop LAN : l'hôte clique **Héberger** (UDP 2456), les autres saisissent l'IP de l'hôte et cliquent **Rejoindre**.

## Ennemis
Les ennemis possèdent un corps block-style composé de cubes, un visage en pixels, un casque, un uniforme et un fusil visible. Une animation procédurale fait osciller jambes et bras lors du déplacement, avec un léger mouvement vertical du corps. Le fusil pointe vers le joueur et son flash s'allume lors des tirs. L'animation est calculée depuis les positions afin de fonctionner aussi sur les clients qui interpolent les bots.

Ces modèles et animations sont des placeholders légers, pas des assets Minecraft officiels ni des animations mocap. Aucun asset externe n'est requis.
