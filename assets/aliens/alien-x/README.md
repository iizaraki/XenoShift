# Alien X

The project owner selected the lean UAF design in the first supplied picture for **normal Alien X** and the broad OV design in the second for **XenoShift’s ultimate form**. Both are static likeness-review models for roster entry 20.

![Normal Alien X on the left and Ultimate Alien X on the right, rendered at the same scale](AlienX_Forms.png)

| Form | Blender source | Static export | Review views |
| --- | --- | --- | --- |
| Normal | [AlienX.blend](AlienX.blend) | [AlienX.glb](AlienX.glb) | [Portrait](AlienX_Preview.png) · [Turnaround](AlienX_Turnaround.png) · [Face](AlienX_Detail.png) |
| Ultimate | [AlienXUltimate.blend](AlienXUltimate.blend) | [AlienXUltimate.glb](AlienXUltimate.glb) | [Portrait](AlienXUltimate_Preview.png) · [Turnaround](AlienXUltimate_Turnaround.png) · [Face](AlienXUltimate_Detail.png) |

[Compare the profiles and straight-back views of both forms](AlienX_SideBack.png).

## Distinguishing features

Normal Alien X has a long swept center horn, a tapered jaw, lean shoulders, long legs and fine individual stars. His open hands rest at his sides. The ultimate has a shorter crown relative to his head, a projecting angular chin, wider deltoids and forearms, and multi-ray stars across his face and body. Both have green eyes and a chest Omnitrix. A dark galaxy texture wraps across the head, crown, hands and limbs. The source and export omit white edge paint and outline geometry. The owner will import the models into Roblox Studio, where the white outlines can be added. The crowns sweep back in depth. Paired shoulder blades and a spinal groove shape the back, with a taper through the lower back into the hips. The ultimate has deeper shoulders and triceps. The thighs, calves and suspended feet have distinct side profiles.

## Open and verify

Open either source in Blender 5.1 and press F12 for its portrait. The embedded `alienx_rebuild.py` or `alienxultimate_rebuild.py` regenerates that form in a working copy. Each GLB embeds one galaxy atlas. Check the arms, fingers and crown from the front and side to see where the starfield continues across the skin. Import the two GLBs at the same origin and scale, then move one sideways to compare sizes. Both hover above the ground plane.

| Check | Normal | Ultimate |
| --- | ---: | ---: |
| Height in Blender units | 6.874 | 8.230 |
| Front-to-back depth in Blender units | 1.075 | 1.539 |
| Shoulder width at upper-arm height in Blender units | 2.344 | 3.654 |
| Lowest character surface above the origin in Blender units | 0.450 | 0.563 |
| Exported meshes | 11 | 11 |
| Triangles | 18,051 | 17,729 |
| Exported outline shells | 0 | 0 |


Both embedded rebuilds reproduced the source geometry. Fresh Blender imports of the two GLBs matched the source meshes within 0.00005 Blender units. Both exports passed checks for triangle area and a single packed galaxy texture shared by the body, both hands and all three horns. Each export contains zero outline meshes, skins or animation clips. The turnarounds show the reference angle, both side profiles, the straight back, a back three-quarter and a face detail rendered from those imports.

## Next step

The owner reviews the two silhouettes, crowns, faces, hands and star patterns before rigging. After the owner imports the approved models, add the outlines in Studio and test them at player-camera distance. Gameplay scale and Studio asset IDs are pending.
