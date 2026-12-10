# Alien X

The project owner selected the lean UAF design in the first supplied picture for **normal Alien X** and the broad OV design in the second for **XenoShift’s ultimate form**. Normal is approved. The revised ultimate physique is ready for art review. Each has its own 30-bone rig and skinned GLB for roster entry 20.

![Normal Alien X on the left and Ultimate Alien X on the right, rendered at the same scale](AlienX_Forms.png)

| Form | Blender source | Skinned export | Review views |
| --- | --- | --- | --- |
| Normal | [AlienX.blend](AlienX.blend) | [AlienX.glb](AlienX.glb) | [Portrait](AlienX_Preview.png) · [Turnaround](AlienX_Turnaround.png) · [Face](AlienX_Detail.png) |
| Ultimate | [AlienXUltimate.blend](AlienXUltimate.blend) | [AlienXUltimate.glb](AlienXUltimate.glb) | [Portrait](AlienXUltimate_Preview.png) · [Turnaround](AlienXUltimate_Turnaround.png) · [Face](AlienXUltimate_Detail.png) |

[Compare the profiles and straight-back views of both forms](AlienX_SideBack.png).

## Rig previews

| Normal Alien X | Ultimate Alien X |
| --- | --- |
| [![Normal Alien X hover rig in motion](AlienX_Rig.gif)](AlienX_Rig.gif) | [![Ultimate Alien X hover rig in motion](AlienXUltimate_Rig.gif)](AlienXUltimate_Rig.gif) |

Each loop shows the reimported GLB from the front, in profile and from behind. The back view overlays the moving skeleton. Watch the fingers during the wrist turn and the far knee as the character shifts in the air.

## Distinguishing features

Normal Alien X has a long swept center horn, a tapered jaw, lean shoulders, long legs and fine individual stars. His open hands rest at his sides. The ultimate has a shorter crown relative to his head, a projecting angular chin, wider deltoids and forearms, and multi-ray stars across his face and body. Both have green eyes and a chest Omnitrix. A dark galaxy texture wraps across the head, crown, hands and limbs. The source and export omit white edge paint and outline geometry. The owner will import the models into Roblox Studio, where the white outlines can be added. The crowns sweep back in depth. Paired shoulder blades and a spinal groove shape the back, with a taper through the lower back into the hips. The ultimate has deeper shoulders and triceps. The thighs, calves and suspended feet have distinct side profiles.

## Ultimate physique review

![Normal, previous ultimate and revised ultimate from exactly 90 degrees, with neutral-material studies of the revised anatomy below](AlienXUltimate_ProfileComparison.png)

The top row uses the same orthographic camera, scale and lighting for all three GLBs. The lower row uses a temporary neutral material to show the pectorals, shoulder blades, gluteal muscles and calves. The game export uses the galaxy material.

| Cross section | Normal | Previous ultimate | Revised ultimate |
| --- | ---: | ---: | ---: |
| Chest | 1.550 × 0.988 | 2.155 × 1.493 | 2.363 × 2.184 |
| Hips | 0.950 × 0.557 | 1.082 × 0.797 | 1.617 × 1.477 |
| Right mid-thigh | 0.523 × 0.663 | 0.385 × 0.573 | 0.828 × 1.129 |
| Left mid-thigh | 0.480 × 0.591 | 0.457 × 0.667 | 0.936 × 1.263 |
| Right calf | 0.388 × 0.476 | 0.440 × 0.558 | 0.720 × 0.947 |
| Left calf | 0.345 × 0.450 | 0.428 × 0.626 | 0.701 × 1.033 |

Values are width × front-to-back depth in Blender units. Each row intersects the exported mesh with a horizontal plane in the hovering rest pose. Chest and hip readings exclude the arms. Thigh and calf readings measure each leg separately at the same anatomical station.

## Open and verify

Open the appropriate source in Blender 5.1. Frame 1 shows the hovering rest pose. Play frames 1–65 to see the rig check, or select the armature in Pose Mode to try a joint. `Root` moves the whole character. Each side has a clavicle, upper arm, forearm, hand, five finger controls, thigh, shin and foot. The eyes and crown follow the head. The Omnitrix follows the chest.

In a working copy, run the embedded `alienx_rebuild.py` or `alienxultimate_rebuild.py` to regenerate the character, skin weights and preview action. Each GLB contains the skeleton, skinned meshes and packed galaxy atlas. The preview action lives in the Blender source. Import the two GLBs at the same scale and move one sideways to compare them.

| Check | Normal | Ultimate |
| --- | ---: | ---: |
| Height in Blender units | 6.871 | 8.236 |
| Front-to-back depth in Blender units | 1.075 | 2.221 |
| Shoulder width at upper-arm height in Blender units | 2.344 | 3.984 |
| Lowest character surface above the origin in Blender units | 0.454 | 0.558 |
| Bones including root | 30 | 30 |
| Exported meshes | 11 | 11 |
| Maximum bone influences per vertex | 4 | 4 |
| Triangles | 18,051 | 17,729 |
| Exported outline shells | 0 | 0 |


Both rigs rebuild their geometry and skin weights from their embedded scripts. Each of the 30 controls was exercised individually in Blender and after GLB import. All vertices had normalized weights with at most four influences. Across 17 hover poses, the revised ultimate matched the source within 0.000154 Blender units. Both eyes, the crown and the refitted Omnitrix followed their respective bones. The relaxed wrists were moved outward to clear the new hips. The sampled finger surfaces stayed at least 0.147 Blender units from the torso and legs throughout the same 17 poses. The lowest point on the revised ultimate stayed at least 0.558 Blender units above the ground throughout those samples.

The stretch check flags edges below 45% or above 180% of resting length. The worst sampled body counts were 15 on normal and 19 on ultimate. The revised ultimate hand counts were 0 on the left and 0 on the right. Check the shoulder creases during the Studio arm-raise test.

## Studio handoff

After the owner imports the skinned GLBs, check a hover, arm raise, wrist turn and knee bend at gameplay-camera distance, then add the white outlines. Pay particular attention to the shoulder and thumb creases on deep bends. Record the Studio checkpoint, asset IDs and import scale.
