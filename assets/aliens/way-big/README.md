# Way Big · Secret of the Omnitrix

Roster entry 18. Static model ready for owner review before rigging.

![Way Big turnaround](WayBig_Turnaround.png)

[Blender source](WayBig.blend) · [Static GLB](WayBig.glb) · [Turnaround](WayBig_Turnaround.png) · [Portrait](WayBig_Preview.png) · [Detail](WayBig_Detail.png)

## Design

The original-series model stands upright so the tall crown fin, paired cheek eyes and shoulder, forearm and hip fins can be read together. The red mantle tapers around the chest Omnitrix and down the torso. The arms carry striped guards, the wrists and ankles have studded bands, and the feet have split toes.

Compare the taper of the torso and height of the crown fin from the front. Use the profile for the fin depth and the close-up for the primary and cheek eyes. The neutral pose keeps both feet on the same plane for later Studio scale checks. [Original-series design drawing](https://ben10hero.com/wp-content/uploads/2016/09/way_big_render.png) · [Secret of the Omnitrix still](https://ben10hero.com/wp-content/uploads/2016/09/waybig.jpg).

## Open and test

Open the source in Blender 5.1. Use the portrait camera for F12 and orbit around the character to compare the profile and back. In a working copy, `waybig_rebuild.py` regenerates the character. To inspect the GLB independently, import it in an empty scene using **File → Import → glTF 2.0**.

## Verification

The model has 145 meshes and 81,638 triangles, including 35,124 triangles in 53 outline shells. The largest mesh has 6,532 triangles. Rebuilding the source and reimporting the GLB reproduced the geometry within 0.00005 Blender units. The export has zero zero-area triangles. Shell winding and thickness passed, and rendering the reimport with outlines enabled and hidden confirmed visible contours.

The export is static for likeness review. Rigging follows owner approval. Studio import, final game scale, performance at gameplay distance and asset IDs are pending.

## Next step

Owner reviews the crown, facial markings, forearms and silhouette in the turnaround before rigging. His in-game giant scale still needs a Studio test.
