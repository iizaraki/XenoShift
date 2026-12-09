# Jetray · Alien Force

Roster entry 13. The static Blender model is ready for likeness review before rigging.

The long yellow crests turn inward over narrow green eyes and meet at the bridge of the nose. The projecting beak exposes an uneven line of teeth. Both arms reach overhead. The gold wings stretch from the raised arms to the flanks with a bowed surface and an amber fold that grows wider toward the trailing edge.

![Jetray turnaround and detail](Jetray_Turnaround.png)

[Full-size detail](Jetray_Face.png) · [Portrait](Jetray_Preview.png) · [Editable Blender source](Jetray.blend) · [Static GLB](Jetray.glb)

## Open and review

1. Open `Jetray.blend` in Blender 5.1. Press F12 for the lit portrait. Select the character collection to inspect the meshes and their outlines.
2. In a fresh Blender scene, import `Jetray.glb` using **File → Import → glTF 2.0**. Inspect the beak in profile, then follow the wing from the wrist to the flank in the flight view.
3. To regenerate the character in a working copy of the source, run the embedded `jetray_rebuild.py` text in the Scripting workspace. It replaces the character collection using the two geometry scripts inside the file.

## Verification

The editable source rebuilt with matching vertex positions and triangle counts. Reimporting the GLB reproduced all character meshes within 0.00005 Blender units. The export contains 46,553 triangles across 41 meshes, including 22,280 triangles in 9 outline shells. The largest individual mesh has 7,406 triangles. The geometry check found zero zero-area triangles. Each outline shell has reversed face winding and outward vertex offsets. A render with the shells switched off confirmed a visible outline in the reference view. At the flight drawing’s camera angle the rendered gold wing area overlaps the drawing by 92.6% (intersection over union with the head excluded).

## Reference and next step

The flight drawing supplies the silhouette and wing edges. The face still supplies the brow and bite. The profile interprets how far the beak projects and how the membranes bow between the arm and flank. [Flight drawing](https://ben10hero.com/wp-content/uploads/2016/10/jetray.png) · [Face still](https://ben10hero.com/wp-content/uploads/2016/10/etatw_218.png)

Review the turnaround before adding an armature. Roblox Studio import, gameplay-distance outline checks and an asset ID are pending.
