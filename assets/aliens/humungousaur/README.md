# Humungousaur

**Current game asset.** The outline-free normal form has 32,404 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 7 is Humungousaur in his standard *Alien Force* form. The reference shows the neck leaning into a blunt muzzle, a broad tan chest tapering into belly plates, heavy four-digit hands and a low, hooked tail. The brow, jaw, muzzle and chest dial are modeled. The transverse folds across the hide are painted. The back and the depth of the skull are interpretations of the three-quarter drawing. [Character illustration](https://ben10hero.com/wp-content/uploads/2016/10/humungousaur_uaf_render.png) · [Reference page](https://ben10hero.com/additional-aliens/humungousaur/)

![Humungousaur in a three-quarter view](Humungousaur_Preview.png)

## Side profile

The rib cage projects farther beneath the tan chest plates and the upper back has a fuller slope into the neck. The shoulder sockets taper into the existing upper arms. Chest depth at the review point went from 2.213 to 2.624 Blender units (+19%). [Profile comparison](Humungousaur_ProfileReview.png) · [Measurements and rig checks](../../../docs/SIDE_PROFILE_REVIEW.md)

## Files

| File | Use |
| --- | --- |
| [Editable Blender source](Humungousaur.blend) | Neutral bind stance, armature, packed maps, portrait camera and lights |
| [Rigged GLB](Humungousaur.glb) | Character and three skinned outline meshes for import |
| [Color atlas](Humungousaur_Color.png) and [roughness atlas](Humungousaur_Roughness.png) | Editable texture maps, also embedded in the export |
| [Face close-up](Humungousaur_Face.png) | Compare the brows, muzzle and jaw with the illustration |
| [Turnaround and reach pose](Humungousaur_Turnaround.png) | Check the front, profile, back, arm bend and tail |
| [Exported outline comparison](Humungousaur_Outlines.png) | Matched renders of the re-imported GLB with its three outline meshes hidden and visible |

## Proportions

The revised chest flares from the waist into broader shoulders. The elbows sit farther out, the forearms taper toward larger hands, and the wider feet support the stance. The comparison uses the same camera, ground plane and framing for both revisions.

![Previous and revised Humungousaur at the same scale](Humungousaur_Proportions.png)

Measurements are in Blender units in the neutral pose, excluding the outline. Widths were sampled on horizontal slices at corresponding fractions of standing height.

| Dimension | Previous | Revised | Change |
| --- | ---: | ---: | ---: |
| Standing height | 6.34 | 6.92 | +9% |
| Shoulder span | 3.53 | 4.89 | +39% |
| Chest width | 2.20 | 3.11 | +42% |
| Upper-arm width | 0.58 | 0.95 | +65% |
| Forearm width | 0.83 | 1.22 | +47% |
| Palm width | 0.74 | 1.04 | +40% |

## Open and pose

1. Open the source in Blender 5.1. Press **F12** for the portrait. For the solid viewport, enable backface culling to see the outline. Turn on viewport overlays to see the bones, or select `Humungousaur_Rig` in the Outliner.
2. In Pose Mode, rotate `NeckBase` and `Neck` to tilt the neck. Use `Head` to turn the skull and `Jaw` to open the mouth. The chest dial follows `Chest`.
3. Bend `UpperArm.L` and `Forearm.L` to bring one hand forward. The fingers and thumbs have separate distal bones. `Tail1` through `Tail6` form a chain from base to tip. Select the posed bones and use **Alt+R** to clear their rotations.
4. Import the GLB into a clean scene to inspect the game export. Toggle `Humungousaur_InkCore`, `Humungousaur_InkArms` and `Humungousaur_InkHead` together. Their reversed faces use a single-sided dark material and the character armature. Facial creases and scute lines stay visible when these meshes are hidden.

![Three-quarter comparison from the re-imported GLB](Humungousaur_Outlines.png)

## Verification and next step

The Blender source and its re-imported GLB each contain 50 bones and 44,632 triangles across 11 skinned meshes. The character uses 32,404 triangles and the three outline meshes use 12,228. The largest individual mesh is the head at 6,392 triangles. Vertex weights are normalized, with up to four influences per vertex.

Seventeen isolated joint tests passed in each file. Each rotation moved both the intended skin and its outline while an unrelated control stayed still. Tests covered the two neck joints, head, jaw, collar, upper arm, forearm, hand, finger, thumb, thigh, shin, foot, toe and three tail joints. The two embedded textures and single-sided outline material survived export. The greatest rest-position difference after re-import was under 0.000003 Blender units.

The next check is to import the GLB beside Rath in a Studio test place. Check scale, grounded feet, tail clearance and outline thickness at the gameplay camera distance. Keep the outline MeshParts single-sided and record the place checkpoint and any asset IDs. Roblox Studio verification, animations, growth and gameplay integration are pending.
