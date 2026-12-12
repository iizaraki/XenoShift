# XLR8

**Current game asset.** The outline-free normal form has 11,400 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Third alien in XenoShift’s build order. This original-series model uses the open-face helmet, lime eyes, white chest panel, two spherical rollers and five cyan tail bands visible in the [full-body reference](https://ben10hero.com/wp-content/uploads/2016/07/xlr8.png). Mesh, rig and palette were created for the XenoShift prototype in Blender. The lower jaw now projects beyond the cyan muzzle, three flat-sided claws fan from each hand, and the five-banded tail descends behind the rollers. The running study shows a single-wheel support pose.

![XLR8 in a running stride](XLR8_Stride.png)

## Animation

The [17-clip library](animations/README.md) includes the run and sprint cycles, all five normal moves, Ultra Speed, three punches and the guard sequence. [Watch the motion study](animations/XLR8_Motion.mp4).

## Files

| File | Use |
| --- | --- |
| [XLR8.blend](XLR8.blend) | Editable character in its neutral pose, with packed texture and preview stage |
| [XLR8.glb](XLR8.glb) | Rigged character and embedded color atlas for the Studio import |
| [XLR8_Color.png](XLR8_Color.png) | Eight-color palette used by the character material |
| [Neutral preview](XLR8_Preview.png) | Inspect the helmet, claws, chest dial and tail bands |

## Running silhouette

A thin blue-black contour follows the helmet, jaw, arms, claws and tail. The dark suit, five tail bands and wheels retain their existing material treatment. In Blender, toggle `XLR8_Ink` to compare the two treatments on the same stride.

![XLR8 in a running stride with the contour off and on](XLR8_Outlines.png)

## Pose the rig

Open the Blender file, enable viewport overlays, select `XLR8_Rig` in the Outliner and enter Pose Mode. Rotate `Tail.02` to bend the tail through its downstream joints. The six tail bones run from the hips to the tip. Each leg has thigh, shin, foot and roller bones. Rotate `Roller.L` around its local X axis to test the wheel. Each hand has three separately weighted claws.

## Verification and handoff

The textured character has 11,400 triangles. The skinned contour adds 2,864 for a total of 14,264 triangles across two meshes on the same 32-bone rig. The saved source and GLB include the color atlas. The contour followed the head, articulated tail and both arms in the source and a fresh GLB import. Vertex weights summed to one within 0.0002. Seven isolated rotations covered the head, tail, left and right thighs, left roller and both upper arms. In each check the intended geometry moved and the comparison geometry stayed in place.

The current [Studio lineup](../../../docs/STUDIO_ROSTER_LINEUP.md) has the outline-free XLR8 at 5.5 studs. Verify the [animation library](animations/README.md) on that import when Studio is available.
