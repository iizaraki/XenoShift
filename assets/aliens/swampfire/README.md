# Swampfire

**Current game asset.** The outline-free normal form has 15,966 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry eight is Swampfire in his standard *Ben 10: Alien Force* form. The swept gold petal, red cheek blades, black mask and narrow eyes follow the front illustration. The olive roots curve around dark stones at the feet. The back of the crown and the depth of the limbs are interpretations for the third-person camera. [Character drawing](https://ben10hero.com/wp-content/uploads/2016/09/swampfire_uaf_official.png) · [Reference page](https://ben10hero.com/additional-aliens/swampfire/)

![Rigged Swampfire in three-quarter view](Swampfire_Preview.png)

## Side profile

The chest bark and shoulders now project farther in profile, tapering into the long neck stem and the narrow waist. Chest depth at the review point went from 0.496 to 0.635 Blender units (+28%). [Profile comparison](Swampfire_ProfileReview.png) · [Measurements and rig checks](../../../docs/SIDE_PROFILE_REVIEW.md)

## Open the model

- Open [Swampfire.blend](Swampfire.blend) in Blender 5.1. Press **F12** for the portrait. The source contains the packed color palette, camera, lights and editable character meshes.
- Select **Swampfire_Rig** in the Outliner, enable overlays and switch to **Pose Mode**. Bend **Forearm.L**, turn **Head**, or rotate **IndexTip.R**. **Alt+R** clears selected bone rotations.
- The source includes the modeling scripts in Blender's Text Editor. Running **swampfire_rebuild.py** regenerates the character in its bind pose. Save a separate copy before rebuilding a hand-edited version.
- Import [Swampfire.glb](Swampfire.glb) into a clean scene for the game mesh. **Swampfire_InkBody**, **Swampfire_InkArms** and **Swampfire_InkCrown** carry the silhouette. Toggle them together for the comparison below.

## Art review

[Face close-up](Swampfire_Face.png) · [Front, profile, back and arm pose](Swampfire_Turnaround.png) · [GLB outline comparison](Swampfire_Outlines.png)

![Front, profile, back and arm bend](Swampfire_Turnaround.png)

## Verification

| Check | Result |
| --- | --- |
| Geometry | 15,966 surface triangles and 13,808 outline triangles across nine meshes. The largest mesh has 6,800 triangles. |
| Rig | 41 deform bones, including both thumb and finger chains and separate foot and toe pivots. Each vertex has one or two normalized weights. |
| Blender and GLB | Reopened the saved source and imported the GLB into an empty scene. Fourteen individual rotations moved the expected character region and its outline in each file. |
| Deformation | All nine meshes in each file passed the Blender Character rest, weight and edge-stretch checks in neutral, bent-arm and return poses. Zero unweighted vertices or edges outside the sampled 0.45–1.8× range. |
| Rebuild and export | Rebuilding from the embedded scripts reproduced the saved mesh coordinates and topology. The GLB contains one skin, an embedded palette and three single-sided outline meshes. |
| Outline appearance | Rendered the imported GLB twice with the same pose and camera. Toggling the hulls changed 3,829 of 216,000 pixels by more than 20/255 in at least one channel. |

## Studio handoff

Import the GLB beside Heatblast in a Studio test place. Check the standing scale, root contact, finger bends and outline thickness with the gameplay camera. Record the place checkpoint and asset IDs here after import. Studio testing, gameplay animations and abilities are pending.
