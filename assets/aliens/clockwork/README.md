# Clockwork · Ultimate Alien

**Current game asset.** The outline-free normal form has 18,090 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 17. The approved model has a 31-joint mechanical rig.

![Clockwork at rest, reaching, guarding and in profile](Clockwork_Rig.png)

[Blender source](Clockwork.blend) · [Skinned GLB](Clockwork.glb) · [Motion preview](Clockwork_Rig.gif) · [Turnaround](Clockwork_Turnaround.png) · [Chest and key detail](Clockwork_Detail.png)

## Design

The winding key rotates independently of the head. The barrel, chest window and gears move as one casing. Each shoulder, elbow, wrist and finger segment pivots independently. The flared boots turn at the knees as one piece, and the brass trim and black outline shells follow their armor plates.

[Ultimate Alien drawing](https://ben10hero.com/wp-content/uploads/2017/03/clockwork_ua.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2017/03/cafs_189.png).

## Open and test

Open the source in Blender 5.1. Select `Clockwork_Rig` and enter Pose Mode. Run `clockwork_pose_examples.py` in the Scripting workspace. Set `AMOUNT` to `1` for a reach, `-1` for a two-hand guard or `0` for rest. `clockwork_rebuild.py` regenerates the character, controls and weights in a working copy. Import the GLB into an empty scene to inspect the rest rig.

## Verification

The editable rig rebuilds from the embedded scripts. The source and freshly imported GLB each passed 31 individual joint checks and a sweep through 17 poses. All 138 meshes have normalized weights, and all 58 outlines follow their corresponding surfaces. The sampled fingers and palms cleared the barrel in every pose. Rest, reach and guard matched between source and export within 0.000005 Blender units. The model has 32,258 triangles including outlines.

The GLB contains the skinned character in the rest pose. The GIF shows Blender pose tests. Studio import and gameplay animation clips are pending.

## Next step

Import Clockwork beside an existing alien in a Roblox Studio test place. Check the key, hand clearance, scale and outlines from the gameplay camera, then record the place checkpoint and asset IDs.
