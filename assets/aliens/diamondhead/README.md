# Diamondhead

Diamondhead is roster entry four. This XenoShift model follows the original-series full-body illustration, including the sloped brow, narrow amber eyes, angular chin, tall paired back crystals and the Omnitrix on his left chest. The black half of the suit continues down his right leg and the white half down his left. [Visual reference](https://ben10hero.com/wp-content/uploads/2016/07/diamondhead_os.png)

![Diamondhead in a neutral stance](Diamondhead_Preview.png)

The brow, eye sockets, cheek planes and chin use modeled geometry. Narrow bevels catch light along the crystal facets. The chest panel, turned wrists and individually weighted fingers are visible in the [detail view](Diamondhead_Detail.png) and [posed view](Diamondhead_Pose.png).

## Files

| Asset | Use |
| --- | --- |
| [Blender source](Diamondhead.blend) | Editable neutral model, rig, packed color and surface maps, and presentation stage |
| [Rigged GLB](Diamondhead.glb) | Character with both maps embedded for import |
| [Base color atlas](Diamondhead_Color.png) | 512 × 512 atlas for the classic color palette |
| [Surface map](Diamondhead_Surface.png) | 512 × 512 packed map with crystal and cloth roughness in green and metallic in blue |
| [Rear view](Diamondhead_Back.png) | Placement and shape of the two back crystals |
| [Posed view](Diamondhead_Pose.png) | Shoulder, elbow and hand articulation |

## Pose and verify

Open the source in Blender, enable viewport overlays and select `Diamondhead_Rig` in the Outliner. Enter Pose Mode and rotate `Forearm.L` to bend the elbow. Rotate `Digit2.R` to curl the middle finger, or `Spire.L` to adjust the left back crystal independently.

The reopened source and freshly re-imported GLB each contained one character mesh, 7,212 triangles, 34 bones, one UV map and one material. Both retained two packed textures and normalized vertex weights. The exported material uses the surface map for roughness and metallic response. The sampled suit and crystal roughness values were 0.79 and 0.31 respectively. Ten isolated rotations covered the head, both back crystals, both upper arms, a forearm, a finger, both thighs and a shin. In each check the intended vertices moved while the comparison group stayed stationary within 0.0001 Blender units.

## Studio handoff

Import the GLB beside Four Arms in a Studio test place. Compare scale, check shoulder-to-spire clearance with the arms raised, and inspect the crystal highlights under the place lighting. Record the place checkpoint and asset IDs after import. Studio testing, animation clips and crystal abilities are pending.
