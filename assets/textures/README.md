# FPS Ultra — textures de cartes

Le projet peut charger des matériaux PBR photographiques à partir des dossiers ci-dessous. Les images doivent être présentes localement dans le dépôt/projet; les références de fichiers `.mtlx` ou `.tres` seules ne contiennent pas les pixels de texture.

## Texture du sol fournie
Place les images de PavingStones152 dans `assets/textures/asphalt/` avec ces noms exacts :

```text
PavingStones152_4K-JPG_Color.jpg
PavingStones152_4K-JPG_NormalGL.jpg
PavingStones152_4K-JPG_Roughness.jpg
PavingStones152_4K-JPG_AmbientOcclusion.jpg
PavingStones152_4K-JPG_Displacement.jpg
```

Le code charge automatiquement les cartes disponibles pour le matériau du sol. Les fichiers `albedo.jpg/png`, `normal.jpg/png`, `roughness.jpg/png`, `ao.jpg/png` et `height.jpg/png` restent acceptés comme noms génériques. La texture d'asphalte est répétée sur la surface afin de préserver l'échelle des pavés. Si une carte est absente, le matériau fonctionne avec les cartes disponibles et conserve une couleur de remplacement pour l'albedo.

Sources recommandées pour textures CC0 :
- ambientCG : https://ambientcg.com/ — vérifier la licence du paquet téléchargé.
- Poly Haven : https://polyhaven.com/textures — textures CC0.

Conserve les fichiers de licence/crédit livrés avec le paquet. Les fichiers `.mtlx` et `.tres` fournis comme texte ne remplacent pas les images référencées par ces ressources.

Autres dossiers attendus : `concrete/`, `metal/` et `wood/`, chacun pouvant contenir `albedo`, `normal`, `roughness`, `ao` et `height` en JPG ou PNG.
