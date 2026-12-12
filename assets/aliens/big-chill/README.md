# Big Chill

**Current game asset.** The outline-free normal form has 37,355 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry nine uses the lean, moth-like *Alien Force* design. The open-wing drawing guided the proportions, scalloped wing edges, blade-shaped antennae, spotted green eyes, three fingers and thumb, and two long front talons. The hood and overlapping blue wing panels follow the cloaked episode still. The rear markings and lower cloak hem are interpretations where the references leave the surface out of view. [Open-wing drawing](https://ben10hero.com/wp-content/uploads/2016/10/big_chill_render.png) · [Cloaked episode still](https://ben10hero.com/wp-content/uploads/2016/10/stld_57.png)

| Wings spread | Cloaked |
| --- | --- |
| [![Wings spread](BigChill_Preview.png)](BigChill_Preview.png) | [![Folded wing cloak](BigChill_Cloaked.png)](BigChill_Cloaked.png) |

## Open and pose the rig

- Open [BigChill.blend](BigChill.blend) in Blender 5.1. Press **F12** to render the open-wing portrait in the saved scene. The character collection contains the model and its outlines. The palette and build scripts are embedded. Scrub the **BigChill | rig review** action from frame **1** (neutral) to **13** (posed) and **25** (neutral).
- To see the cloak in Blender, open the Python Console and run the command below. Use **Spread** as the argument to return to the open wings. Both appearances share the head, torso, legs and feet. The folded appearance hides the forearms and hands underneath the wrap.
- To rebuild the checkpoint, run **bigchill_rebuild.py** from Blender’s Text Editor in a copy of the source. The script regenerates the 56-bone rig and the test action and restores the selected appearance.
- Import the [spread GLB](BigChill.glb) or the [cloaked GLB](BigChill_Cloaked.glb) separately. Each GLB contains the same 56-bone skeleton and opens in the neutral pose. The test action is stored in the Blender source.

~~~python
exec(bpy.data.texts["bc_appearance.py"].as_string())
set_appearance("Cloaked")
~~~

[Face close-up](BigChill_Face.png) · [Back of the wings](BigChill_Dorsal.png) · [Exported outlines on and off](BigChill_Outlines.png)

## Wing and cloak controls

Select **BigChill_Rig**, switch to Pose Mode and enable viewport overlays to see the bones. Use frame 1 for a manual pose. The **.L** and **.R** suffixes identify the character’s left and right sides.

| Appearance | Bones | Motion |
| --- | --- | --- |
| Spread | **Forewing**, **Hindwing** on each side | Rotate any one wing from its thorax attachment. |
| Spread | **ForewingTip**, **HindwingTip** on each side | Bend the outer membrane while its root stays in place. |
| Cloaked | **Mantle**, **Hem** on each side | Swing a panel from the shoulder or lift its lower edge. The collar stays attached to the chest. |
| Cloaked | **Head**, **Hood** | Turn the head with the hood or adjust the hood separately. |

![Wing, hood and cloak movement on both reimported GLBs](BigChill_Rig.gif)

## Verification

| Appearance | Surface triangles | Outline triangles | Largest mesh |
| --- | ---: | ---: | ---: |
| Spread | 37,355 | 16,628 | 5,892 |
| Cloaked | 27,905 | 15,762 | 6,052 |

Reopened the Blender source, rebuilt each appearance and matched mesh positions, face topology, palette UVs and visibility. Both GLBs reimported with the expected meshes and their single-sided outline hulls. Each contains one embedded palette. Triangle indices and coordinates passed validation, and every exported triangle had positive area.

The outline comparison uses matched renders of the imported GLBs. The dark contour is geometry and follows the wing edges, hood, claws and body silhouette. Toggle the **BigChill_Ink** meshes together to inspect it.

The rigged bind pose matched the approved static scene’s vertex positions, face topology and palette UVs. All 28 source meshes and all 36 reimported meshes passed the Blender Character rest, weight and edge-stretch checks at frames 1, 7, 13, 19 and 25.

Independent joint rotations passed 28 checks in the source, 23 in the spread GLB and 13 in the cloaked GLB. The wing and cloak isolation tests also checked that the other panels stayed still. Every outline vertex matched its corresponding surface skin weights. Across the sampled rotations, the largest deviation from the expected outline offset was under 0.000003 Blender units.

## Studio handoff

Import both GLBs into a Studio test place. Rotate each wing, flare each hem and check the moving outlines at the gameplay camera distance. Record the place checkpoint and asset IDs here. The flight cycle and animated transition between appearances are pending.
