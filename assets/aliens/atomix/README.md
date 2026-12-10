# Atomix · Omniverse

Roster entry 19. The owner approved the Omniverse likeness. The Blender source and GLB now contain the 40-bone rig.

![Atomix from the front, side and back with a face detail](Atomix_Turnaround.png)

[Blender source](Atomix.blend) · [Skinned GLB](Atomix.glb) · [Portrait](Atomix_Preview.png) · [Detail](Atomix_Detail.png)

## Design

Atomix wears broad ivory chest armor over a black undersuit. The pointed helmet sits above a long jaw plate with two green fasteners. The chest hourglass, shoulder lenses and forearm canisters carry a packed green bubble pattern. The smaller Omnitrix sits on the belt. Raised knuckles, wrist bolts and flared shin armor carry the shape around to the profile.

[Omniverse design drawing](https://ben10hero.com/wp-content/uploads/2018/02/omniverseatomix.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2018/04/fafbm_661.png) · [Cartoon Network appearance](https://www.youtube.com/watch?v=8ExGSqxwjhA).

## Rig preview

![Atomix bending both arms and legs, from the front and in profile](Atomix_Rig.gif)

Open `Atomix.blend` in Blender 5.1. Frame 1 is the approved rest pose. Play frames 1–49 to see the canisters swing and the wrists, fingers, knees and ankles articulate. Select `Atomix_Rig` in Pose Mode to try individual joints. The embedded `atomix_rebuild.py` rebuilds the mesh, rig, weights and check action in a working copy. Import `Atomix.glb` in an empty scene to inspect the skinned rest asset. The demonstration action lives in the Blender source.

The pauldron and shoulder lens follow the upper arm. Each forearm canister, both end caps and their bolts follow the forearm. The hand turns independently at the wrist. Each digit has two joints. The chest dial follows the chest, the belt Omnitrix follows the pelvis, and the crest follows the helmet.

## Verification

The rebuild reproduced the saved mesh positions and weights. The GLB has one 40-bone skin, 210 skinned meshes and 66,386 triangles, including the 97 outline shells. All vertices have normalized weights. Every shell has the same weights as its corresponding surface. Each bone was exercised individually in the source and fresh GLB import.

The full-body check sampled 17 poses plus independent 90° bends of both elbows and knees. The upper arms, forearm caps, wrist flanges, knee bearings and boots stayed joined at the tested sockets. No tested edge passed the deformation thresholds of 45% and 180% of its rest length. The seven compared source and export poses matched within 0.000005 Blender units. The front and profile preview was rendered from the reimported GLB.

## Animated liquid in Roblox Studio

The owner wants the green liquid animated **in Studio after import**. The rest asset carries the UVs and the packed bubble pattern. The [512 × 512 reactor tile](Atomix_ReactorCells.png) is the same PNG embedded in the GLB. It is available separately for Studio setup.

| Exported surface | Follows |
| --- | --- |
| `Atomix_ChestEnergy` | Chest |
| `Atomix_CrownCore` | Head |
| `Atomix_ShoulderCell.L`, `Atomix_ShoulderCell.R` | Corresponding upper arm |
| `Atomix_ForearmCell.L`, `Atomix_ForearmCell.R` | Corresponding forearm |

After the owner imports the skinned GLB, locate the six surfaces using the `Atomix | energy chambers` material. Animate the bubble pattern within each surface while the casings, Omnitrix, optics and outline shells retain their own materials. Preview from the front and side while bending each arm. Check that the bubbles loop inside the lenses and around the cylinder seam at gameplay distance. Record the Studio place checkpoint, import scale and asset IDs after the in-game check.
