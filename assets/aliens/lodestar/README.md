# Lodestar

**Current game asset.** The outline-free normal form has 19,500 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

This is the first Blender model for Lodestar, the S-tier magnetic alien selected for roster slot 11. It follows his *Alien Force* appearance. The metal head floats inside the open shoulder arch. Angular gold bands wrap the shoulders, forearms and shins. Both hands are open pincers and both feet have forked toes. The full-body drawing guided the silhouette. Frames from *Simple* guided the face plates, eye shape and claw profile. The standing pose and rear markings are interpretations. [Series drawing](https://ben10hero.com/wp-content/uploads/2016/12/lodestar_af_ua.png) · [Episode close-up](https://ben10hero.com/wp-content/uploads/2016/12/simple_101.png) · [Full-body episode frame](https://ben10hero.com/wp-content/uploads/2016/12/simple_107.png)

![Lodestar in his neutral standing pose](Lodestar_Preview.png)

## Profile and rig

The shoulder arch is 27% deeper front to back and 4.5% wider across the front. The waist is 21% deeper and the upper arms are 16% deeper. The shoulder tips still taper around the floating head. The comparison uses the same orthographic camera and standing pose for both versions.

![Previous and revised side profiles at the same scale](Lodestar_Profile.png)

The 29-bone rig has separate controls for the floating head, both shoulder poles, each pincer jaw and each forked toe. The face plates follow the head, the badge follows the chest and each outline shares its surface’s skin weights.

![Rig inspection showing the head, pincers, shoulders and legs moving](Lodestar_Rig.gif)

## Open and inspect

- Open the [Blender source](Lodestar.blend) in Blender 5.1. Select **Lodestar_Rig** in the **Lodestar | character** collection. In the Action Editor, select **Lodestar | articulation inspection** and play frames 1–49. Frames 13 and 37 show the two reach poses. In Pose Mode, enable viewport overlays to see the bones.
- Import the [skinned GLB](Lodestar.glb) into an empty scene. It opens in the neutral pose with a skeleton and embedded color atlas. Toggle the ten **Lodestar_Ink** meshes to inspect the contours.
- The [turnaround](Lodestar_Turnaround.png) shows the front, side and rear. The [detail sheet](Lodestar_Details.png) shows the head, a pincer and a forked foot. The sheets and motion preview use the reimported GLB.
- Press **F12** in the source for the portrait. To regenerate the character, skin weights, atlas and inspection action, run the embedded **lodestar_rebuild.py** in a copy of the file.

## Verification

| Check | Result |
| --- | --- |
| Rebuild and export | The Blender rebuild reproduced vertex positions, topology, UVs, packed image, bone hierarchy, rest transforms and skin weights. The GLB contains one skin across 11 painted meshes and 10 outline meshes. |
| Geometry | 19,500 surface triangles and 12,618 outline triangles. The largest mesh has 6,668 triangles. Rays passed through the openings of both hands and both feet, and hit the prongs on each side in the source and GLB. |
| Articulation | All 29 bones moved independently in both files. Each jaw and toe test left its sibling tip in place. Moving the head carried the face and its outline. |
| Deformation | All 21 meshes passed all 49 frames in both files. Every vertex had normalized weights. No tested edge fell below 45% or rose above 180% of its rest length. |
| Outlines and head clearance | Each outline vertex matched its surface weights. No pair exceeded its rest separation by more than 0.000001 Blender units during the pose test. The minimum sampled head-to-arch clearance was 0.185 units. |

## Handoff

Next, import the skinned GLB beside Echo Echo in a Roblox Studio test place. Check scale, the floating-head gap and the moving pincer outlines at gameplay distance. Studio verification, a place checkpoint, Roblox asset IDs and magnetic effects are pending. The S-tier roster swap is tracked in [PR #15](https://github.com/iizaraki/XenoShift/pull/15).
