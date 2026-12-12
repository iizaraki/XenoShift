# Diamondhead

**Current game asset.** The outline-free normal form has 4,126 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

The replacement character was built in an empty Blender scene from the original-series illustration selected for XenoShift. The crown, face, arm volumes, torso, legs and skeleton are new. The saved neutral camera follows the illustration’s three-quarter view. The geometry uses corresponding points on the two arms to establish their thickness. The single drawing leaves the rear surfaces open to interpretation. [Original-series reference](https://ben10hero.com/wp-content/uploads/2016/07/diamondhead_os.png)

![Diamondhead in the reference stance](Diamondhead_Preview.png)

## Side profile

The crystal torso has more depth through the sternum and upper back. The shoulder and gauntlet panels retain their single planar faces. Chest depth at the review point went from 0.712 to 0.911 Blender units (+28%). [Profile comparison](Diamondhead_ProfileReview.png) · [Measurements and rig checks](../../../docs/SIDE_PROFILE_REVIEW.md)

## Assets

| File | Use |
| --- | --- |
| [Blender source](Diamondhead.blend) | Editable mesh, FK rig, two packed textures and the reference camera |
| [Skinned GLB](Diamondhead.glb) | Neutral character with its skeleton and embedded PBR material |
| [Color atlas](Diamondhead_Color.png) and [surface map](Diamondhead_Surface.png) | 1024 × 512 maps for the crystal, costume and dial |
| [Close-up](Diamondhead_Detail.png) | Compare the swept crown, eyes, chin and shoulder plates with the drawing |
| [Rear](Diamondhead_Back.png) and [bent-arm pose](Diamondhead_Pose.png) | Inspect the model’s volume and shoulder movement under studio lights |

The reference-angle portrait and close-up use Blender render lines. The current GLB also carries a deep green silhouette around the crown, spires, arms and suit. The two views below use the same camera, pose and lighting, with the contour switched on in the second view.

![Diamondhead with the outline off and on](Diamondhead_Outlines.png)

## Inspect the arms

In Blender, select `Diamondhead`, enter Edit Mode and use Face Select. On each arm the broad shoulder plate is one five-sided face. The broad biceps face and each of the two long gauntlet panels are individual quads. They can be identified by the `Arm panel` integer face attribute and the matching numbered labels on the mesh object. GLB export triangulates those faces for rendering.

Select `Diamondhead_Rig` in Pose Mode to bend `Forearm.L`, curl `Digit2.R` or rotate `Spire.L`. The original surface has 4,126 triangles. The source and GLB also include a 2,718-triangle one-sided mesh named `Diamondhead_Ink`, for 6,844 triangles on the same 34-bone rig. Hide this object to inspect the original planes. Ten independent pose tests passed in each file. All eight labeled arm panels were checked in the saved Blender file for face count and flatness.

## Studio handoff

Import the GLB beside Four Arms, check scale, raise both arms and inspect shoulder clearance and material response in the test place. Four contour checks on the head, upper arm, forearm and spire passed in the saved source and a fresh GLB import. In Studio, inspect the crystal edges with backface culling enabled on the ink mesh. Studio verification, asset IDs, the place checkpoint and gameplay abilities are pending.
