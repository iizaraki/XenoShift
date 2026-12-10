# Alien X

The project owner selected the lean UAF design in the first supplied picture for **normal Alien X** and the broad OV design in the second for **XenoShift’s ultimate form**. The owner approved both forms. Each has its own 30-bone rig and skinned GLB for roster entry 20.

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

## Open and verify

Open the appropriate source in Blender 5.1. Frame 1 shows the approved hovering rest pose. Play frames 1–65 to see the rig check, or select the armature in Pose Mode to try a joint. `Root` moves the whole character. Each side has a clavicle, upper arm, forearm, hand, five finger controls, thigh, shin and foot. The eyes and crown follow the head. The Omnitrix follows the chest.

In a working copy, run the embedded `alienx_rebuild.py` or `alienxultimate_rebuild.py` to regenerate the character, skin weights and preview action. Each GLB contains the skeleton, skinned meshes and packed galaxy atlas. The preview action lives in the Blender source. Import the two GLBs at the same scale and move one sideways to compare them.

| Check | Normal | Ultimate |
| --- | ---: | ---: |
| Height in Blender units | 6.871 | 8.233 |
| Front-to-back depth in Blender units | 1.075 | 1.539 |
| Shoulder width at upper-arm height in Blender units | 2.344 | 3.648 |
| Lowest character surface above the origin in Blender units | 0.454 | 0.561 |
| Bones including root | 30 | 30 |
| Exported meshes | 11 | 11 |
| Maximum bone influences per vertex | 4 | 4 |
| Triangles | 18,051 | 17,729 |
| Exported outline shells | 0 | 0 |


Both sources reproduced their geometry and skin weights after rebuilding. To let touching arms and legs move independently, the limb junctions were rebuilt in a spread pose and then restored to the approved hovering silhouette. The new rest silhouettes overlapped the approved ones by more than 99% at each of five viewing angles.

All 30 controls moved geometry on both the source and reimported GLB. Every vertex had normalized skin weights. Seventeen samples of the hover gesture matched between source and export within 0.00015 Blender units on both forms. The two eyes, all three horns and the three Omnitrix pieces followed their intended bones. Both models stayed above the ground plane throughout the sampled motion.

The deformation check flagged no edges on either hand. At the most extreme sampled gesture it flagged up to 15 body edges on normal and 21 on ultimate, mainly around the shoulders. A flagged edge fell below 45% or exceeded 180% of its resting length. Check those creases again during the Studio pose test.

## Studio handoff

After the owner imports the skinned GLBs, check a hover, arm raise, wrist turn and knee bend at gameplay-camera distance, then add the white outlines. Pay particular attention to the shoulder and thumb creases on deep bends. Record the Studio checkpoint, asset IDs and import scale.
