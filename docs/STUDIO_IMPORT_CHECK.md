# Studio import check

XenoShift place `111745467845008`, saved version **9**. This is the original import baseline. [Checkpoint 10 outline removal and current geometry](OUTLINE_REMOVAL.md). The snapshot covers the 20 normal-form GLBs on `main`. Alternate exports, including Ultimate Alien X and cloaked Big Chill, were absent from this place.

## Size at import

Height is the world Y extent of the visible MeshPart bounds in the imported pose, including horns, crests and raised wings. The measurement omits invisible roots and rig helpers. The Play client’s R15 avatar measured about 5.29 studs across its body parts, excluding accessories. The imports retain their original scales.

| Alien | Visible height (studs) | Studio bones | Skinned MeshParts |
| --- | ---: | ---: | ---: |
| Heatblast | 3.68 | 28 | 1 |
| Four Arms | 4.53 | 56 | 2 |
| XLR8 | 4.25 | 32 | 2 |
| Diamondhead | 4.71 | 34 | 2 |
| Cannonbolt | 3.68 | 37 | 7 |
| Rath | 4.81 | 45 | 9 |
| Humungousaur | 6.94 | 50 | 11 |
| Swampfire | 6.48 | 41 | 9 |
| Big Chill | 8.73 | 51 | 22 |
| Echo Echo | 3.15 | 38 | 20 |
| Lodestar | 4.87 | 29 | 21 |
| Ghostfreak | 5.32 | 47 | 17 |
| Jetray | 5.75 | 38 | 45 |
| Chromastone | 5.62 | 44 | 138 |
| Feedback | 6.32 | 53 | 166 |
| Gravattack | 5.95 | 35 | 350 |
| Clockwork | 5.85 | 31 | 138 |
| Way Big | 8.11 | 42 | 173 |
| Atomix | 7.02 | 40 | 210 |
| Alien X | 7.00 | 30 | 11 |

Way Big measures 1.53 times the test avatar’s height. Big Chill’s open wings reach higher than Way Big. Heatblast and Four Arms are both shorter than the test avatar. Set gameplay heights against the same avatar and a city-block clearance test before tuning melee range, camera distance or giant collision.

## Rig checks

Studio reported skinning on all 1,354 mesh parts. Each model contained an AnimationController and its Motor6Ds had both endpoints. A Studio server playtest rotated all 801 imported bones individually, checked the world orientation of a child wherever one existed (526 checks), and restored the pose. Every check passed. The source GLB joint names and nonzero vertex weights matched the imported deforming joint set for all twenty forms.

Studio omitted unweighted controls from five normal-form exports:

| Export | Omitted controls |
| --- | --- |
| Big Chill, open wings | Hood, both Mantle and both Hem bones |
| Cannonbolt | FX_Impact and both FX_Palm bones |
| Four Arms | All four FX_Palm bones |
| Heatblast | FX_Crown and both FX_Palm bones |
| Rath | Both FX_Palm bones |

The open-wing Big Chill check does not cover the separate cloaked export. Recreate required attack-effect sockets as Attachments from the source offsets before wiring combat VFX. All 20 imports arrived without an Animator. Gameplay controllers, clip playback, collisions and full-body visual deformation still need testing. Atomix’s elbow bends were checked visually during the liquid test.

## Reviewing the place

Press **Play** and look across from SpawnLocation toward `Workspace.Atomix` at approximately `(0, 0, -17)`. Only his display root is anchored. The original imports for the other 19 normal forms are still stacked at the import location under models named `Scene`; their unanchored roots make that arrangement unsuitable for a gameplay lineup. Atomix’s non-reactor armor and outline meshes display in gray in the imported place. Restore those material colors from the Blender source during the character setup pass.

[See the Atomix setup and playtest recording](../assets/aliens/atomix/README.md#animated-liquid-in-roblox-studio).
