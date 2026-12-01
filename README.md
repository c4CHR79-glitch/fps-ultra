# FPS Ultra — armes visibles et animations

Ajout prototype des armes en vue première personne.

## Nouvelle vue arme
- Modèle procédural visible avec canon, garde-main, viseur, crosse, chargeur et poignée.
- Animation de tir avec recul du canon, flash lumineux et retour de l'arme.
- Animation de rechargement avec baisse de l'arme, bascule et remise en position.
- Animation d'équipement lors du changement entre fusil et pistolet.
- Balancement à la marche, balancement plus prononcé au sprint et baisse légère à l'accroupissement.
- Transition vers la visée droite (ADS) avec champ de vision réduit.
- Capsules distantes avec une arme simplifiée et flash synchronisé lors des tirs/rechargements réseau.

## Contrôles
- **Clic gauche** : tir + flash/recul
- **Clic droit** : ADS
- **R** : rechargement animé
- **1 / 2** : changement d'arme animé
- **ZQSD**, **Maj**, **Ctrl** : balancement adapté au mouvement

## Limites
Les modèles restent procéduraux et ne remplacent pas des assets 3D licenciés, rigs, animations FK/IK, IK des mains ou modèles d'arme haute fidélité. Le prototype vérifie les tirs côté serveur LAN mais nécessite plus de tests en temps réel.
