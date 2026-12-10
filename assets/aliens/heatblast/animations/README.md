# Heatblast combat animations

Heatblast has a left jab, a right hook, a left uppercut and a two-handed guard. All three punches start and end in the same ready stance. The guard has separate entry, hold and release clips so it can stay raised for as long as the player holds block.

![Heatblast demonstrating the three punches and guard](Heatblast_Combat.gif)

| Animation | Length at 24 fps | Timing in the source |
| --- | --- | --- |
| [Left jab](Heatblast_Punch01.fbx) | 0.542 s | Contact at frame 7, 0.250 s |
| [Right hook](Heatblast_Punch02.fbx) | 0.667 s | Contact at frame 9, 0.333 s |
| [Left uppercut](Heatblast_Punch03.fbx) | 0.750 s | Contact at frame 10, 0.375 s |
| [Raise guard](Heatblast_GuardEnter.fbx) | 0.292 s | Both forearms reach the guard pose at frame 8 |
| [Hold guard](Heatblast_GuardHold.fbx) | 0.750 s | Loop while held. The hands rise slightly with each breath |
| [Release guard](Heatblast_GuardExit.fbx) | 0.333 s | Returns to the shared ready stance at frame 9 |

Frame 1 is time zero. The contact times give the animation editor a visual cue for aligning future hit events. Designers can tune Heatblast’s playback speed and four-punch recovery during playtesting. The [combat rules](../../../../docs/PRODUCTION_PLAN.md) specify guard damage and combo recovery.

## Inspect in Blender

Open the [editable Heatblast source](../Heatblast.blend). Select **Heatblast_Rig**, open the Dope Sheet in **Action Editor** mode and choose a **Heatblast_** action. The file opens at bind pose. Each punch has a **Contact** pose marker.

Two text blocks in the source reproduce these assets in Blender 5.1. Run **heatblast_combat.py** to rebuild the six actions. Run **heatblast_export.py** to export one FBX per action beside the source in the **animations** directory.

## Test in Roblox Studio

1. Import the [Heatblast model](../Heatblast.glb) into a test place and select its custom rig in the Animation Editor.
2. Use the editor’s **Import** menu to load one FBX onto that rig. Play each punch, then test the guard entry, looping hold and release. Only the hold should loop. [Roblox custom character animation guide](https://create.roblox.com/docs/resources/beyond-the-dark/custom-characters)
3. Check alignment of the hands and elbows over a locomotion track. Verify entry and release at gameplay camera distance. Record the place checkpoint, owner and published animation IDs in the handoff.

## Verification

The combined Blender source preserves the wider chest and all six actions. All 5,059 rest vertices match the approved profile, with identical mesh topology, weights and bind matrices. All 86 authored frames were checked after saving and reopening the source. The three punches share their ready pose, the guard transitions match, and both ends of the hold loop coincide. Rebuilding the actions reproduced every sampled pose.

Each FBX was imported into an empty Blender scene. All 31 bones were present and only the 20 intended upper-body bones had animation tracks. The root, pelvis, legs and effect sockets have no tracks. Bone positions matched the source within 0.000003 Blender units, and each skin-transform matrix element matched within 0.000007. The mesh had zero unweighted vertices and zero measured drift at rest. The uppercut had the largest deformation count, with 36 of 9,708 edges outside the 0.45×–1.8× rest-length range on its worst frame.

In-game playback, animation priorities, hit events, interrupt timing and published IDs are pending a connected Studio place.
