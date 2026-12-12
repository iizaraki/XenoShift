# Studio roster lineup

At [city checkpoint 32](CITY.md), the 20 display rigs are parked in `ServerStorage.ParkedAlienRoster`. To inspect the previous street lineup, open XenoShift place `111745467845008` at historical checkpoint **15**. Press **Play** and look across from spawn. The 20 replacement imports stand in roster order from left to right, centered 28 studs in front of spawn. In Edit mode, choose a named model in Workspace and press **F** to frame it. A four-stud gap between the visible bounds keeps adjacent wings and shoulders apart. Each display root is anchored. The earlier copies are in `ServerStorage.PreviousAlienLineup`.

## Heights and materials

The city’s buildings are about 100 studs tall. The parked Way Big template is 70 studs. At reveal, the server scales his clone to 300 studs from ground to crest and to 500 studs at full Ultimate activation. The 5.29-stud R15 avatar sets street scale. XLR8 stands slightly taller than the avatar at 5.5 studs. Four Arms stands almost twice as tall at 10. Humungousaur (18) and Gravattack (15) are the largest ground forms after Way Big. These are normal-form gameplay sizes. Height includes visible crests and wings in the import pose. Hover clearance is measured separately from the lowest visible point to the baseplate. Collision, camera clearance and melee reach still need to be tuned on a playable character.

| Slot | Alien | Height (studs) | Hover (studs) | Solid-color meshes | Painted meshes | Base-color image ID |
| ---: | --- | ---: | ---: | ---: | ---: | --- |
| 1 | Heatblast | 6.5 | 0 | 0 | 1 | `76223097709409` |
| 2 | Four Arms | 10.0 | 0 | 0 | 1 | `133622374126170` |
| 3 | XLR8 | 5.5 | 0 | 0 | 1 | `112282920072123` |
| 4 | Diamondhead | 8.0 | 0 | 0 | 1 | `121311446650680` |
| 5 | Cannonbolt | 6.0 | 0 | 0 | 7 | `118269284543573` |
| 6 | Rath | 8.5 | 0 | 0 | 7 | `71110722295012` |
| 7 | Humungousaur | 18.0 | 0 | 0 | 8 | `104181814219915` |
| 8 | Swampfire | 7.5 | 0 | 0 | 6 | `115554651426317` |
| 9 | Big Chill | 9.5 | 0.8 | 0 | 11 | `132489262908030` |
| 10 | Echo Echo | 3.0 | 0 | 0 | 10 | `71240377629310` |
| 11 | Lodestar | 7.5 | 0 | 0 | 11 | `79372882432656` |
| 12 | Ghostfreak | 6.5 | 1 | 12 | 0 | — |
| 13 | Jetray | 6.0 | 1.2 | 36 | 0 | — |
| 14 | Chromastone | 9.0 | 0 | 96 | 0 | — |
| 15 | Feedback | 7.0 | 0 | 88 | 0 | — |
| 16 | Gravattack | 15.0 | 0 | 244 | 0 | — |
| 17 | Clockwork | 9.0 | 0 | 80 | 0 | — |
| 18 | Way Big (parked source, 300/500 in Play) | 70.0 | 0 | 123 | 0 | — |
| 19 | Atomix | 11.0 | 0 | 107 | 6 | `139048433205746` |
| 20 | Alien X | 8.0 | 1.35 | 5 | 6 | `115560434399138` |

The 791 solid-color MeshParts take their sRGB colors from the GLB material assigned to each primitive. This restores details such as Atomix’s green casing and ivory armor, Way Big’s red and white panels, and Chromastone’s magenta crystals. The other 76 use the thirteen imported base-color images. Their existing UVs, roughness maps and Atomix’s reactor animation carry through. Each part records its Blender material name in `SourceMaterial`. The display model attributes record roster index, target height and hover clearance.

![All twenty aliens in Studio alongside a temporary 100-stud height reference](studio-city-scale.jpg)

## Verification

Matched the entire replacement set against all 867 named MeshParts and their mesh asset IDs. Checked face counts on the 222 pieces produced when Studio split multi-material nodes. All thirteen base-color images could be opened and decoded in Studio. The saved lineup uses the owner’s replacement set for every slot.

A Studio server playtest found 20 anchored display roots, 801 bones, 867 MeshParts, and both endpoints on every Motor6D. In the checkpoint 15 playtest, the server and client independently measured Way Big at 70.0 studs next to a temporary 100.0-stud block. All twenty visible heights, hover clearances and the nineteen four-stud gaps matched their targets within 0.001 stud. The block existed only during the playtest. The client received all 20 replacements, six reactor tags and a moving chest texture on Atomix. The outline-free GLBs remain at their neutral export scale. The sizes and material assignments in this document belong to the Studio place.
