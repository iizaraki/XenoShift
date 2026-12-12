# Alien X

Normal uses the approved UAF design. XenoShift’s ultimate is a new model built from the broad OV drawing, posed after the owner’s GALVAN references. The ultimate has a square jaw, three swept horns, broad shoulders, a tapered rib cage, full thighs and a paired calf silhouette. The chest dial is seated against the pectorals. Both forms carry their own packed galaxy texture.

![Normal and ultimate Alien X at the same camera scale](AlienX_Forms.png)

| Form | Editable Blender source | Skinned GLB | Inspect |
| --- | --- | --- | --- |
| Normal | [AlienX.blend](AlienX.blend) | [AlienX.glb](AlienX.glb) | [Portrait](AlienX_Preview.png) · [Turnaround](AlienX_Turnaround.png) · [Face](AlienX_Detail.png) |
| Ultimate | [AlienXUltimate.blend](AlienXUltimate.blend) | [AlienXUltimate.glb](AlienXUltimate.glb) | [Portrait](AlienXUltimate_Preview.png) · [Four views](AlienXUltimate_Turnaround.png) · [Face and dial](AlienXUltimate_Detail.png) |

[Compare the bodies from the side and rear](AlienX_SideBack.png) · [Inspect the ultimate in neutral material](AlienXUltimate_ProfileComparison.png).

## Fixed glide

| Normal | Ultimate |
| --- | --- |
| ![Normal Alien X gliding in a stationary pose](AlienX_Rig.gif) | ![Ultimate Alien X gliding in a stationary pose](AlienXUltimate_Rig.gif) |

Each GIF shows a fresh GLB import translated over a stationary floor. The camera stays fixed. The preview toe clearance is 18% of each model’s height, a starting value for the Studio test. The arms hang beside the hips, the legs stay close and the toes point down. This is the rest pose for standing still and traveling. Both exports contain zero animation clips. The normal form’s geometry design and materials carry forward in the updated stance.

## Verification

| Fresh GLB import | Normal | Ultimate |
| --- | ---: | ---: |
| Rig bones | 30 | 30 |
| Skinned meshes | 11 | 22 |
| Triangles | 18,051 | 23,350 |
| Height in Blender units | 6.997 | 8.230 |
| Toe clearance above the export origin | 0.327 | 0.550 |
| Maximum influences on a vertex | 4 | 4 |

Each of the 30 bones moved at least one skinned vertex when exercised individually. All weights summed to one within 0.000001. Over 18 glide positions per form, all joint matrices stayed fixed and each skinned vertex followed the same root translation within 0.000002 Blender units. The front, both ultimate profiles and back were rendered from the export. Both forms use the galaxy surface alone in Studio.

## Opening and importing

Open either source in Blender 5.1. Frame 1 shows the authored stance. Select the armature to inspect joints in Pose Mode. The normal source includes `alienx_rebuild.py`. The ultimate includes `Rebuild Ultimate Alien X.py` and its packed starfield.

Import the GLBs as separate visual templates at matching scale. Use the fixed hover attachment on the movement root and tune the toe clearance using the in-game character pivot. The next check is an in-place glide, turn, stop and Space Fold with a second player watching. Record the scale, test place checkpoint and asset IDs after import. [Studio setup and reveal sound](../../../docs/TRANSFORMATION_PRESENTATION.md).
