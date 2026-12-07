# XLR8

Third alien in XenoShift’s build order. This original-series model uses the open-face helmet, lime eyes, white chest panel, two spherical rollers and five cyan tail bands visible in the [full-body reference](https://ben10hero.com/wp-content/uploads/2016/07/xlr8.png). Mesh, rig and palette were created for the XenoShift prototype in Blender. The lower jaw now projects beyond the cyan muzzle, three flat-sided claws fan from each hand, and the five-banded tail descends behind the rollers. The running study shows a single-wheel support pose.

![XLR8 in a running stride](XLR8_Stride.png)

## Files

| File | Use |
| --- | --- |
| [XLR8.blend](XLR8.blend) | Editable character in its neutral pose, with packed texture and preview stage |
| [XLR8.glb](XLR8.glb) | Rigged character and embedded color atlas for the Studio import |
| [XLR8_Color.png](XLR8_Color.png) | Eight-color palette used by the character material |
| [Neutral preview](XLR8_Preview.png) | Inspect the helmet, claws, chest dial and tail bands |

## Pose the rig

Open the Blender file, enable viewport overlays, select `XLR8_Rig` in the Outliner and enter Pose Mode. Rotate `Tail.02` to bend the tail through its downstream joints. The six tail bones run from the hips to the tip. Each leg has thigh, shin, foot and roller bones. Rotate `Roller.L` around its local X axis to test the wheel. Each hand has three separately weighted claws.

## Verification and handoff

The saved source and freshly imported GLB each contained one skinned character mesh, 11,400 triangles, 32 bones, one UV map and one material with the packed atlas. Vertex weights summed to one within 0.0002. Seven isolated rotations covered the head, tail, left and right thighs, left roller and both upper arms. In each check the intended geometry moved and the comparison geometry stayed in place.

Import the GLB beside Heatblast in a Studio test place. Check scale, wheel contact with the ground and tail clearance through a stride. Record the place checkpoint and asset IDs after import. Studio testing, locomotion animation and speed gameplay are pending.
