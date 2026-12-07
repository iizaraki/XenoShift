# Cannonbolt

Cannonbolt is the fifth alien in the XenoShift build order. His shoulders rise above his forehead, and his arms hang low enough for the gauntlets to cover his head as he tucks. The standing artwork guided his silhouette, forehead dial, facial markings and claws. The curled reference guided the black bands across the gold shell. The eight-plate layout and the motion between those views are interpretations for this rig. [Standing reference](https://ben10hero.com/wp-content/uploads/2016/07/cannonbolt.png) · [Closed-shell reference](https://ben10hero.com/wp-content/uploads/2016/07/cannonbolts-sphere-form.png)

![Cannonbolt in a standing three-quarter view](Cannonbolt_Preview.png)

## Files

| Asset | Use |
| --- | --- |
| [Blender source](Cannonbolt.blend) | Editable standing model, skeleton, curl shape keys, packed maps and render camera |
| [Standing and curling GLB](Cannonbolt.glb) | Seven skinned pieces, 35,852 triangles, 40 bones and the `Curl` clip |
| [Rolling GLB](Cannonbolt_Roll.glb) | Same visible shell as the closed pose, with 17,936 triangles and a two-bone rig |
| [Color atlas](Cannonbolt_Color.png) and [roughness map](Cannonbolt_Roughness.png) | 2048 × 2048 color and 512 × 512 roughness, shared across both exports |

## Inspect the model in Blender

Open the source in Blender 5.1. Move the playhead to frame **1** for the standing pose, **11** for the forearm tuck, **18** for the closing plates and **24** for the closed shell. The scene runs at 24 fps. The dark liner fills the seams where the eight plates meet.

![Front, three-quarter and back views above the tuck, closing and ball poses](Cannonbolt_Forms.png)

At frame 1, select `Cannonbolt_Rig` in the Outliner and enter Pose Mode. Rotate `Forearm.L` to move the left gauntlet, `Digit2.L` to curl its middle finger or `Jaw` to open the mouth. Clear rotations before playing the curl, which was authored from the neutral rig. The three shape keys on each piece have synchronized animation.

To test rolling, import the rolling GLB in a fresh scene. Rotate `Roll` in Pose Mode to spin the shell around its center. Move `Root` to position the whole character. The shell radius is 1.34 Blender units before any import scaling.

## Verification and Studio handoff

The saved source and a fresh import of the standing GLB each passed eight joint tests covering the two shoulders, forearm, hand, finger, jaw, thigh and foot. Each test also checked that a distant joint stayed still. Mesh positions matched between the files at all four marked frames within 0.00001 Blender units. The largest standing piece has 9,160 triangles, and each vertex has at most three bone influences.

Both GLBs embed the color and roughness textures. A fresh import of the rolling GLB matched the closed shell in the animated asset. A 90-degree turn around the roll joint preserved the shell radius.

Import both GLBs into the same Roblox Studio test place at the same scale, beside Diamondhead. Check standing height, foot contact, material appearance and the changeover to the closed shell. Confirm how the importer handles the curl clip and check pivot alignment with a test rotation before wiring up movement. Studio verification, asset IDs, the place checkpoint and rolling gameplay are pending.
