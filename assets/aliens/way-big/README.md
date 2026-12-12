# Way Big · Secret of the Omnitrix

**Current game asset.** The outline-free normal form has 49,434 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 18. The approved original-series model now has a 42-bone rig. Its 50 outline shells share the skin weights of the surfaces underneath. The shoulder fins, forearm blades, hands, split toes and the continuous mesh from the hips into the knees follow the rig.

![Way Big stepping on either side with close-ups of each elbow and knee](WayBig_Rig.gif)

[Blender source](WayBig.blend) · [Skinned GLB](WayBig.glb) · [Front and profile pose sheet](WayBig_Rig.png) · [Turnaround](WayBig_Turnaround.png) · [Likeness comparison](WayBig_Revision.png)

## Design

The black eye sockets sit inside raised ivory rims. The gold eyes slope toward the temples, the cheek eyes have recessed collars, and the white lower face follows the surface down to a projecting chin. The dark shoulder fins extend across the chest. The chest Omnitrix follows the pectoral surface. The torso and both legs share a continuous mesh across the hips. The elbows flex forward and the knee silhouette has a projecting kneecap and a crease beneath it.

[Original-series design drawing](https://ben10hero.com/wp-content/uploads/2016/09/way_big_render.png) · [Front view from Secret of the Omnitrix](https://ben10hero.com/wp-content/uploads/2016/09/waybig.jpg) · [Film close-up](https://ben10hero.com/wp-content/uploads/2016/09/hrvqc1.gif).

## Open and test

Open the source in Blender 5.1, select `WayBig_Rig` and enter Pose Mode. Rotate `Forearm.L` or `Forearm.R` to bend an elbow and `Shin.L` or `Shin.R` to bend a knee. For the poses in the preview, run the embedded `waybig_pose_examples.py` with `AMOUNT` set to `1` for the left step, `-1` for the right step or `0` for rest. Running `waybig_rebuild.py` in a working copy rebuilds the geometry, armature and weights.

To repeat the four outline checks, open a terminal in this asset folder with Blender on the executable path. The [verification script](verify_waybig_outlines.py) reads both delivered files.

```sh
blender --background --factory-startup --python-exit-code 1 --python verify_waybig_outlines.py
```

## Verification

All 42 bones moved geometry in the source and the reimported GLB. The approved rest geometry and weights reproduced after a source rebuild. We checked 17 stepping poses and swept each elbow and knee independently from 0° through 90° in 10° increments. Every sampled outline vertex at those four joints stayed outside the skin. The narrowest shell-to-skin distance was 70.7% of its rest thickness at the deepest bend. The opposite hand or heel stayed still. The elbow and knee crease markings changed distance from their skin by less than 0.0059 Blender units.

Across the 17 stepping poses, all tested skin and outline edges stayed within the 0.45–1.8 rest-length range. The preview uses the reimported GLB. Hiding just the arm or leg outline in a matching render confirmed visible contour pixels at both bent elbows and both bent knees.

The chest measures 20% wider and 32% deeper across the same section as the previous model. The knee measures 15% wider. The hip join passed a closed-surface check. The source rebuild and fresh GLB import matched within 0.00005 Blender units. The export has 156 meshes and 84,804 triangles, including 35,370 triangles across 50 outline shells. The largest mesh has 9,342 triangles. The export passed zero-area, shell winding and shell thickness checks. The exported contours remained visible in an outlines-on/off render comparison.

The GLB contains the skinned model at rest. The stepping poses exercise the rig. Roblox Studio import, giant scale, gameplay-camera outlines, place checkpoint and asset IDs are pending.

## Next step

Import this GLB in a Studio test place, set Way Big beside a player avatar and repeat the elbow and knee bends at the intended giant scale. Record the checkpoint, scale and gameplay-camera result.
