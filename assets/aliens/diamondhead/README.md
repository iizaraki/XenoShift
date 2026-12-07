# Diamondhead

Diamondhead is roster entry four. This XenoShift model follows the original-series full-body illustration, including the sloped brow, narrow amber eyes, angular chin, tall paired back crystals and the Omnitrix on his left chest. The black half of the suit continues down his right leg and the white half down his left. [Visual reference](https://ben10hero.com/wp-content/uploads/2016/07/diamondhead_os.png)

![Diamondhead in a neutral stance](Diamondhead_Preview.png)

## Files

| Asset | Use |
| --- | --- |
| [Blender source](Diamondhead.blend) | Editable neutral model, rig, packed palette and presentation stage |
| [Rigged GLB](Diamondhead.glb) | Character and embedded color palette for import |
| [Color palette](Diamondhead_Color.png) | Eight swatches used by the character material |
| [Rear view](Diamondhead_Back.png) | Placement and shape of the two back crystals |
| [Posed view](Diamondhead_Pose.png) | Shoulder, elbow and hand articulation |

## Pose and verify

Open the source in Blender, enable viewport overlays and select `Diamondhead_Rig` in the Outliner. Enter Pose Mode and rotate `Forearm.L` to bend the elbow. Rotate `Digit2.R` to curl the middle finger, or `Spire.L` to adjust the left back crystal independently.

The reopened source and freshly re-imported GLB each contained one character mesh, 4,134 triangles, 34 bones, one UV map and one material. Both retained the packed palette and normalized vertex weights. Ten isolated rotations covered the head, both back crystals, both upper arms, a forearm, a finger, both thighs and a shin. In each check the intended vertices moved while the comparison group stayed stationary within 0.0001 Blender units.

## Studio handoff

Import the GLB beside Four Arms in a Studio test place. Compare scale and check shoulder-to-spire clearance with the arms raised. Record the place checkpoint and asset IDs after import. Studio testing, animation clips and crystal abilities are pending.
