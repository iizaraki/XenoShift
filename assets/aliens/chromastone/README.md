# Chromastone · Alien Force

Roster entry 14. The static Blender model is ready for likeness review before rigging.

The single green eye sits beneath a heavy brow, above a tapered magenta face crystal. Two short crystals rise from the chest and three pairs sweep back from the shoulders and ribs. Dark bands run across the faceted violet torso. The hands rest on the hips to expose the front crystals and elbows in silhouette.

![Chromastone turnaround and detail](Chromastone_Turnaround.png)

[Full-size detail](Chromastone_Details.png) · [Portrait](Chromastone_Preview.png) · [Editable Blender source](Chromastone.blend) · [Static GLB](Chromastone.glb)

## Open and review

1. Open `Chromastone.blend` in Blender 5.1. Press F12 for the lit portrait. Select the character collection to inspect the meshes and their outlines.
2. In a fresh Blender scene, import `Chromastone.glb` using **File → Import → glTF 2.0**. Inspect the face and chest, then rotate behind the shoulders to see the spacing of the six dorsal crystals.
3. To regenerate the character in a working copy of the source, run the embedded `chromastone_rebuild.py` text in the Scripting workspace. It replaces the character collection using the two geometry scripts inside the file.

## Verification

The editable source rebuilt with matching vertex positions and triangle counts. Reimporting the GLB reproduced all character meshes within 0.00005 Blender units. The export contains 8,077 triangles across 103 meshes, including 2,800 triangles in 42 outline shells. The largest individual mesh has 716 triangles. The geometry check found zero zero-area triangles. Each outline shell has reversed face winding and outward vertex offsets. A render with the shells switched off confirmed a visible outline in the reference view.

## Reference and next step

The drawing and episode still supply the proportions, facial markings and crystal arrangement. The profile interprets the depth of the slabs and the angle of the rear shards. [Character drawing](https://ben10hero.com/wp-content/uploads/2016/10/chromastone.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2016/11/tg_517.png)

Review the turnaround before adding an armature. Roblox Studio import, gameplay-distance outline checks and an asset ID are pending.
