# Outline-free alien models

![Rath, Way Big and Atomix rendered from the updated Blender sources](outline-free-roster.jpg)

XenoShift place `111745467845008`, saved checkpoint **10**. Open any current Blender source or import its GLB to see the character without an outline shell. The earlier rig and turnaround images in the galleries document modeling and animation history.

## Geometry

The 20 normal forms together went from **704,260 to 454,650 triangles**, a reduction of **249,610 (35.4%)**. Seventeen Blender sources and twenty exports contained outline geometry. Heatblast, Cannonbolt, his rolling form and both Alien X forms already used their character surfaces alone. Cannonboltâ€™s shell liner, Rathâ€™s stripes, suit details and Omnitrix markings are part of the character designs.

| Normal form | Before | Current | Removed |
| --- | ---: | ---: | ---: |
| Heatblast | 9,888 | 9,888 | 0 |
| Four Arms | 20,152 | 14,896 | 5,256 |
| XLR8 | 14,264 | 11,400 | 2,864 |
| Diamondhead | 6,844 | 4,126 | 2,718 |
| Cannonbolt | 35,852 | 35,852 | 0 |
| Rath | 41,756 | 29,780 | 11,976 |
| Humungousaur | 44,632 | 32,404 | 12,228 |
| Swampfire | 29,774 | 15,966 | 13,808 |
| Big Chill | 53,983 | 37,355 | 16,628 |
| Echo Echo | 35,012 | 18,618 | 16,394 |
| Lodestar | 32,118 | 19,500 | 12,618 |
| Ghostfreak | 38,469 | 22,071 | 16,398 |
| Jetray | 46,553 | 24,273 | 22,280 |
| Chromastone | 8,077 | 5,277 | 2,800 |
| Feedback | 41,588 | 22,364 | 19,224 |
| Gravattack | 43,799 | 29,107 | 14,692 |
| Clockwork | 32,258 | 18,090 | 14,168 |
| Way Big | 84,804 | 49,434 | 35,370 |
| Atomix | 66,386 | 36,198 | 30,188 |
| Alien X | 18,051 | 18,051 | 0 |

The cloaked Big Chill export now contains 27,905 triangles. Sonic Echo Echo contains 18,618, and the optional sonic head contains 5,106. The headâ€™s shell shared a mesh with its mouth morph. Only the shell faces and their vertices were removed.

## Verification

All 25 GLBs reopened in Blender. Each modelâ€™s triangle count matched the retained primitives. The binary data for the retained vertex attributes, weights, morph targets, animations, inverse bind matrices and images matched the earlier exports. The edited Blender files reopened with matching body vertices, skin weights, shape coordinates, joint hierarchy and action frame ranges.

All twelve embedded rebuild entry points with a shell-removal stage completed successfully.

In Studio, 487 outline MeshParts and their dedicated motors were removed from the 20 normal forms. Echo Echoâ€™s second head MeshPart was identified by its 3,982 triangles and mesh ID. All 867 remaining MeshParts report skinning, all 801 bones remain, and the surviving motors have both endpoints. All six Atomix chambers still animate in Play.

## Frame time

A Studio Play client faced the same 5 Ã— 4 lineup before and after shell removal. Each run warmed the camera for 1.6 seconds and measured three batches of 75 rendered frames. Median frame time per batch was 67.0â€“67.2 ms before removal and 99.2â€“99.9 ms on the first pass afterward. A second session with the outline-free lineup measured 66.6â€“66.8 ms after a restaging test. The editor results do not establish a frame-rate improvement. Profile a standalone client on the target device once the gameplay lineup and camera are available.
