# FPS Ultra — textures de cartes

Le projet peut charger des matériaux PBR photographiques à partir de ces dossiers. Les fichiers d'image ne sont pas inclus dans le dépôt : télécharge des textures dont la licence est CC0, puis place les cartes sous les noms indiqués.

Sources recommandées :
- ambientCG : https://ambientcg.com/ — textures CC0; vérifier la page de licence et les conditions du paquet choisi.
- Poly Haven : https://polyhaven.com/textures — textures CC0; télécharger une texture de béton, asphalte, bois et métal.

Organisation attendue :

```text
assets/textures/
  asphalt/albedo.jpg       (ou albedo.png)
  asphalt/normal.jpg       (ou normal.png)
  asphalt/roughness.jpg    (ou roughness.png)
  concrete/albedo.jpg
  concrete/normal.jpg
  concrete/roughness.jpg
  metal/albedo.jpg
  metal/normal.jpg
  metal/roughness.jpg
  wood/albedo.jpg
  wood/normal.jpg
  wood/roughness.jpg
```

Télécharge les textures PBR de préférence en 1K ou 2K pour garder le prototype léger. Renomme les maps diffuse/base color en `albedo`, normal en `normal`, roughness en `roughness`; conserve également le fichier de licence/crédit fourni par la source. Le script `scripts/map_materials.gd` les charge automatiquement quand elles existent. S'il manque une texture, le jeu conserve ses couleurs de remplacement sans bloquer.

Catégories appliquées automatiquement : sol → asphalte, caisses/débris → bois, barrières/conteneurs → métal, autres structures → béton. Ce dépôt fournit le branchement des matériaux mais pas les fichiers photo binaires.
