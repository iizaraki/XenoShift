# Rath

**Current game asset.** The outline-free normal form has 29,780 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Rath is the sixth alien in the XenoShift roster. This model follows his *Alien Force* appearance. The head sits low between sloping shoulders, the brows sweep past the temples, and a single black claw curves down the outside of each wrist. The three-quarter drawing guided the face, arm proportions and placements of the stripes. The rear pattern and the depth of the forearms are interpretations for this model. [Original reference illustration](https://ben10hero.com/wp-content/uploads/2016/12/rath_af.png)

![Rath standing in three-quarter view](Rath_Preview.png)

## Files

| File | Contents |
| --- | --- |
| [Editable Blender source](Rath.blend) | Neutral character, 47-bone rig, packed maps and presentation scene |
| [Rigged GLB](Rath.glb) | Skinned character and two skinned outline meshes in the neutral stance |
| [Color atlas](Rath_Color.png) and [roughness map](Rath_Roughness.png) | 2048 × 2048 coat markings and 512 × 512 surface roughness |
| [Face close-up](Rath_Face.png) | Brow profile, eye openings, angular nose, white muzzle and mouth corners |
| [Pose sheet](Rath_Poses.png) | Front, raised-arm guard and rear three-quarter views |

## Face and shoulders

The nose bridge, cheek planes and muzzle are shaped in the head mesh. The mouth opens along a cut in that mesh. The lower lip and chin follow the jaw joint. The shoulder surface extends from the collar over the deltoid, with a tapered insertion above the elbow. The two wrist claws can be posed independently of the fingers.

![Rath’s eyes, muzzle, jawline and shoulder contours](Rath_Face.png)

## Pose and inspect

Open the source in Blender 5.1. Select `Rath_Rig` in the Outliner and enter Pose Mode. Rotate `Jaw` to open the mouth. Rotate `Collar.R`, `UpperArm.R` and `Forearm.R` to raise an arm into guard. Rotate `WristClaw.R` to inspect its clearance against the knuckles. Clear rotations to return to neutral. The guard shown below is a test pose.

![Rath in neutral front, raised-arm guard and rear three-quarter poses](Rath_Poses.png)

The visible coat, face and emblem use 29,780 triangles. The black outlines add 11,976 triangles for a total of 41,756 across nine skinned meshes. `Rath_InkBody` and `Rath_InkHead` use reversed faces and a one-sided opaque material. Hide those two objects in Blender to inspect the surface beneath the outlines.

## Verification and next step

Fourteen isolated joint tests passed in the saved source and a fresh GLB import, including jaw movement, a collar lift, an elbow bend and independent movement of both wrist claws. The tests checked movement at the intended joint and stability at a separate control point. The exported neutral mesh matched the source within 0.00001 Blender units. The GLB embeds both textures. Exporting the saved source again preserved the one-sided outline material.

Import the GLB beside Cannonbolt in a Studio test place, check the outline from front and rear with backface culling enabled on the ink meshes, and raise both arms to check claw clearance at gameplay scale. Studio verification, the place checkpoint, asset IDs and gameplay animations are pending.
