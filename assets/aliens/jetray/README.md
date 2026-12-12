# Jetray · Alien Force

**Current game asset.** The outline-free normal form has 24,273 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 13. The approved *Alien Force* model is rigged in Blender.

The long yellow crests turn inward over narrow green eyes and meet at the bridge of the nose. The projecting beak exposes an uneven line of teeth. Both arms reach overhead. The gold wings stretch from the raised arms to the flanks with a bowed surface and an amber fold that grows wider toward the trailing edge.

![Jetray turnaround and detail](Jetray_Turnaround.png)

[Full-size detail](Jetray_Face.png) · [Portrait](Jetray_Preview.png) · [Editable Blender source](Jetray.blend) · [Skinned GLB](Jetray.glb)

## Rig and motion preview

The rig retains the approved overhead flight pose. Each arm drives its wing attachment, and three ribs per wing control the curved membrane between the arm, flank and trailing edge. The left membrane also follows the tail where they meet. Each hand has three articulated digits and the tail has six linked segments.

![Jetray reference, posed, rear and profile views from the skinned GLB](Jetray_Rig.png)

[Play the front and rear motion preview](Jetray_Rig.gif) · [Skinned GLB](Jetray.glb) · [Editable Blender source](Jetray.blend)

Open the source in Blender 5.1, select `Jetray_Rig`, and enter Pose Mode. The Scripting workspace contains `jetray_pose_examples.py`. Running it applies the spread or reach pose. Set the last argument to `-1` for fold or recoil, or `0` to reset. The embedded `jetray_rebuild.py` reconstructs the mesh, rig and skin weights in a working copy. To check the exported rig, import the GLB in a fresh scene using **File → Import → glTF 2.0**.

## Verification

- Tested each of 38 bones separately in both the rebuilt source and a fresh GLB import. All 41 meshes are skinned. Each vertex has one to four normalized influences.
- The rest vertices match the approved model within 0.00008 Blender units. Rebuilding reproduced the mesh positions and weights. At the three matched test poses the maximum source-to-export vertex difference was 0.000034 Blender units.
- The six wing ribs moved their own trailing edges independently while their inner seams and opposite wings stayed still. Across 17 steps from fold to spread, the longest increase in distance from a sampled attachment to the body was 0.0341 Blender units. The membrane edge-length ratios ranged from 0.697 to 1.331 times the rest length.
- All 9 outline shells use their corresponding surface weights. The greatest measured increase in shell offset across the joint and compound tests was 0.000001 Blender units.
- Ran the Blender Character rest, weight and stretch gate on Patagium.L, Patagium.R, Trunk. The model has 46,553 triangles across 41 meshes, including 22,280 triangles in 9 outline shells. The largest individual mesh has 7,406 triangles.

## Reference and next step

The flight drawing supplies the silhouette and wing edges. The face still supplies the brow and bite. The profile interprets how far the beak projects and how the membranes bow between the arm and flank. [Flight drawing](https://ben10hero.com/wp-content/uploads/2016/10/jetray.png) · [Face still](https://ben10hero.com/wp-content/uploads/2016/10/etatw_218.png)

Import the GLB beside Big Chill in a Studio test place. Spread and fold both wings, check the membrane-to-tail junction, and inspect the outlines at gameplay camera distance. Studio verification, asset IDs and gameplay animations are pending.
