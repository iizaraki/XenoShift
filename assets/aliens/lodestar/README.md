# Lodestar

This is the first Blender model for Lodestar, the S-tier magnetic alien selected for roster slot 11. It follows his *Alien Force* appearance. The metal head floats inside the open shoulder arch. Angular gold bands wrap the shoulders, forearms and shins. Both hands are open pincers and both feet have forked toes. The full-body drawing guided the silhouette. Frames from *Simple* guided the face plates, eye shape and claw profile. The standing pose and rear markings are interpretations. [Series drawing](https://ben10hero.com/wp-content/uploads/2016/12/lodestar_af_ua.png) · [Episode close-up](https://ben10hero.com/wp-content/uploads/2016/12/simple_101.png) · [Full-body episode frame](https://ben10hero.com/wp-content/uploads/2016/12/simple_107.png)

![Lodestar in his neutral standing pose](Lodestar_Preview.png)

## Open and inspect

- Open the [editable Blender file](Lodestar.blend) in Blender 5.1. The **Lodestar | character** collection contains the model. Press **F12** for the portrait. The separate **Presentation** collection contains the camera, floor and lights.
- Import the [static GLB](Lodestar.glb) into an empty scene to inspect the game asset. The color atlas is embedded. The ten **Lodestar_Ink** objects supply single-sided outlines. Toggle them to compare the silhouette.
- The [turnaround](Lodestar_Turnaround.png) shows the front, profile and rear. The [detail sheet](Lodestar_Details.png) shows the floating face and the openings in a hand and a foot. Both sheets were rendered from the reimported GLB.
- To regenerate the model and color atlas, run the embedded **lodestar_rebuild.py** in a copy of the Blender file.

## Verification

| Check | Result |
| --- | --- |
| Blender rebuild | Reproduced positions, topology, palette UVs and packed image. |
| GLB import | 11 painted meshes and 10 outline meshes. 19,500 surface triangles and 12,618 outline triangles. The largest mesh has 6,668 triangles. |
| Floating head | The head and shoulder outlines did not intersect. The nearest sampled head vertex was 0.184 Blender units from the shoulder outline in the source and export. |
| Claws and feet | In both files, test rays passed through each of the four openings and struck the prongs on either side, including their outlines. |
| Outline visibility | Matched renders from the imported GLB showed a visible contour change with the outlines switched on. |

## Handoff

The model is ready for likeness review. After approval, rig the floating head and pincers and verify that their outlines follow. The magnetic aura and gameplay effects, Studio scale check and asset IDs are pending. The roster decision is tracked in [PR #15](https://github.com/iizaraki/XenoShift/pull/15).
