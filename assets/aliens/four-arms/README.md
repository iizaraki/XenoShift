# Four Arms

**Current game asset.** The outline-free normal form has 14,896 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Second alien in the XenoShift build order. This is the editable original-series Four Arms model and rig, version 2. The model has four independently articulated arms, four amber eyes, two toes on each foot, paired forearm spurs and the Omnitrix on the upper-left sleeve. The second pass gives the chin a squarer profile, adds a brow ridge above both pairs of eyes, deepens the pectorals and forearms, and enlarges the hands and split-toed feet.

![Four Arms in a relaxed three-quarter stance](FourArms_Preview.png)

## Side profile

The rib cage is deeper between the upper and lower shoulder pairs. The contour tapers at the lower arm sockets to leave room for the four arms to swing. Chest depth at the review point went from 0.914 to 1.175 Blender units (+29%). [Profile comparison](FourArms_ProfileReview.png) · [Measurements and rig checks](../../../docs/SIDE_PROFILE_REVIEW.md)

## Files

- [Blender source](FourArms.blend) opens in a neutral pose with the color texture packed. The Presentation collection contains the camera, lights and floor.
- [Rigged GLB](FourArms.glb) contains the character, skeleton and embedded texture.
- [Color atlas](FourArms_Color.png) is the editable 2048 × 2048 base color texture.
- [Front, side and back views](FourArms_Views.png) show the outline and suit markings. The [posed render](FourArms_Pose.png) shows all four arms bending independently.

## Arm silhouettes

A dark red-black contour separates the upper and lower arms in a flexed pose. The narrower finger outlines keep the glove openings legible. In Blender, hide `FourArms_Ink` to compare the original surface. The two renders below use the same pose, camera and lights.

![Four Arms with the contour off and on](FourArms_Outlines.png)

## Art reference

The model and its texture were made in Blender and painted for this XenoShift prototype. The design follows the original Ben 10 series. The black stripe across the head and chin, shoulder yoke, fingerless gloves, two-toed feet and hourglass placement follow the [original-series character image](https://spineonline.co/eek/2023/11/3/blog-2-luca) and the [2006 Comic-Con artbook reference](https://www.pinterest.com/pin/ben-10-original-series-xlr8-art-from-comic-con-06-artbook--8936899252129397/). Character permissions for public release have yet to be established.

## Rig and verification

Open the Blender source, select `FourArms_Rig` in the Outliner, enter Pose Mode and enable viewport overlays to see the bones. Select `UpperArm.High.L` and rotate it. Repeat with `UpperArm.Low.L`, `UpperArm.High.R` and `UpperArm.Low.R`. Each chain has a forearm, hand and finger bones. Each palm has an `FX_Palm` bone for effects. Use Pose > Clear Transform > All on the selected bones to restore their rest transforms.

Verified in Blender 5.1 by reopening the source and importing the GLB into an empty scene. The textured character has 14,896 triangles. The contour adds 5,256 triangles for a total of 20,152 across two meshes on the same 60-bone rig. All four arm chains and the head passed contour movement checks in the source and a fresh GLB import. Vertex weights summed to one. Rotating each upper arm moved the matching hand and left the other three stationary within 0.0001 Blender units. The GLB retained its embedded texture.

## Studio handoff

Import the GLB in the same Studio test place as Heatblast. Compare their scale, bend both arm pairs, and inspect the underarms and badge as the arms rise. Check the contour against a light and dark wall with backface culling enabled on the ink mesh. Record the place checkpoint and any asset IDs in the shared status. A Studio import, Roblox asset ID, animation clips and gameplay hitboxes are pending.
