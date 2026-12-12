# Chromastone · Alien Force

**Current game asset.** The outline-free normal form has 5,277 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 14. The approved *Alien Force* model is rigged in Blender.

The single green eye sits beneath a heavy brow, above a tapered magenta face crystal. Two short crystals rise from the chest and three pairs sweep back from the shoulders and ribs. Dark bands run across the faceted violet torso. The hands rest on the hips to expose the front crystals and elbows in silhouette.

![Chromastone turnaround and detail](Chromastone_Turnaround.png)

[Full-size detail](Chromastone_Details.png) · [Portrait](Chromastone_Preview.png) · [Editable Blender source](Chromastone.blend) · [Skinned GLB](Chromastone.glb)

## Rig and motion preview

The rig retains the approved hands-on-hips pose. The clavicles, forearms, hands, finger joints and legs articulate independently. The head carries the eye and crown. The two chest crystals and six dorsal crystals follow the chest and have individual controls for secondary motion.

![Chromastone reference, posed, rear and profile views from the skinned GLB](Chromastone_Rig.png)

[Play the front and rear motion preview](Chromastone_Rig.gif) · [Skinned GLB](Chromastone.glb) · [Editable Blender source](Chromastone.blend)

Open the source in Blender 5.1, select `Chromastone_Rig`, and enter Pose Mode. The Scripting workspace contains `chromastone_pose_examples.py`. Running it applies the spread or reach pose. Set the last argument to `-1` for fold or recoil, or `0` to reset. The embedded `chromastone_rebuild.py` reconstructs the mesh, rig and skin weights in a working copy. To check the exported rig, import the GLB in a fresh scene using **File → Import → glTF 2.0**.

## Verification

- Tested each of 44 bones separately in both the rebuilt source and a fresh GLB import. All 103 meshes are skinned. Each vertex has one to four normalized influences.
- The rest vertices match the approved model within 0.00008 Blender units. Rebuilding reproduced the mesh positions and weights. At the three matched test poses the maximum source-to-export vertex difference was 0.000032 Blender units.
- In 17 poses from recoil to reach, the torso, pelvis, upper arms and forearms stayed between 0.771 and 1.223 times their rest edge lengths.
- All 42 outline shells use their corresponding surface weights. The greatest measured increase in shell offset across the joint and compound tests was 0.000001 Blender units.
- Ran the Blender Character rest, weight and stretch gate on Torso, UpperArm.L, Forearm.R, Head. The model has 8,077 triangles across 103 meshes, including 2,800 triangles in 42 outline shells. The largest individual mesh has 716 triangles.

## Reference and next step

The drawing and episode still supply the proportions, facial markings and crystal arrangement. The profile interprets the depth of the slabs and the angle of the rear shards. [Character drawing](https://ben10hero.com/wp-content/uploads/2016/10/chromastone.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2016/11/tg_517.png)

Import the GLB beside Diamondhead in a Studio test place. Pose the hands away from the hips, turn the shoulders and inspect the rear crystals and outlines at gameplay camera distance. Studio verification, asset IDs and gameplay animations are pending.
