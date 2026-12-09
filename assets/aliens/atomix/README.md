# Atomix · Omniverse

Roster entry 19. Static model for owner review.

![Atomix from the front, side and back with a face detail](Atomix_Turnaround.png)

[Blender source](Atomix.blend) · [Static GLB](Atomix.glb) · [Portrait](Atomix_Preview.png) · [Detail](Atomix_Detail.png)

## Design

Atomix wears broad ivory chest armor over a black undersuit. The pointed helmet sits above a long jaw plate with two green fasteners. The chest hourglass, shoulder lenses and forearm canisters carry a packed green bubble pattern. The smaller Omnitrix sits on the belt. Raised knuckles, wrist bolts and flared shin armor carry the shape around to the profile.

[Omniverse design drawing](https://ben10hero.com/wp-content/uploads/2018/02/omniverseatomix.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2018/04/fafbm_661.png) · [Cartoon Network appearance](https://www.youtube.com/watch?v=8ExGSqxwjhA).

## Open and test

Open `Atomix.blend` in Blender 5.1 and use F12 to render the portrait. In a working copy, the embedded `atomix_rebuild.py` regenerates the model. Import `Atomix.glb` in an empty scene to inspect the export.

## Verification

The source rebuild reproduced the geometry. A fresh GLB import matched the source within 0.00005 Blender units and contained no armature or animation clips. The model has 210 meshes and 66,386 triangles, including 30,188 triangles in 97 outline shells. The largest mesh has 2,012 triangles. The export had zero zero-area triangles. Outline winding and shell thickness passed their checks. The GLB embeds the reactor texture. Hiding the dark outline shells changed 1,390 front-view pixels by the contrast threshold.

## Next step

Check the helmet and jaw in the detail view, then compare the size of the hands, forearm canisters and flared boots against the reference. Likeness review is pending. Rigging follows owner approval. Studio import, gameplay scale, camera-distance performance and asset IDs are pending. The reactor pattern is static in Blender and the GLB. The owner will import the model into Roblox Studio. Animate the liquid in the shoulder lenses, forearm canisters and chest reactor there after import.
