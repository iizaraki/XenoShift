# XLR8 animation library

[Watch the half-speed review](XLR8_Motion.mp4) · [Blender actions](XLR8_Actions.blend) · [Timing data](clips.json)

![Run, sprint, combat, guard and speed poses from the motion review](XLR8_Motion.jpg)

The source is a copy of the project's outline-free [32-bone XLR8](../XLR8.blend). The neutral model and its GLB are unchanged. Every action is baked at 60 fps. Frame 1 is time zero. The last frame of each loop repeats its first pose. Use the loop period in seconds for playback.

| FBX | Motion | Seconds | Loop | Marker and source frame |
| --- | --- | ---: | --- | --- |
| [Ready](XLR8_Ready.fbx) | Low ready stance and breathing | 1.800 | Yes | — |
| [Run](XLR8_Run.fbx) | Normal travel on alternating rollers | 0.467 | Yes | LeftContact 1, RightContact 15 |
| [Sprint](XLR8_Sprint.fbx) | Longer stride with a lower torso | 0.333 | Yes | LeftContact 1, RightContact 11 |
| [QuickStep](XLR8_QuickStep.fbx) | Push sideways and brake | 0.250 | No | Push 5, Brake 12 |
| [PassingStrike](XLR8_PassingStrike.fbx) | Reach across the passing lane | 0.350 | No | Contact 11 |
| [VortexRun](XLR8_VortexRun.fbx) | Bank into a turn and straighten on release | 0.800 | No | Bank 10, Release 40 |
| [RedlineRush](XLR8_RedlineRush.fbx) | Compress, launch, then brake | 0.750 | No | Launch 14, Brake 38 |
| [SkidSweep](XLR8_SkidSweep.fbx) | Sweep the outside wheel through a low turn | 0.600 | No | Contact 20 |
| [UltraSpeedEnter](XLR8_UltraSpeedEnter.fbx) | Load the legs and launch | 0.300 | No | Launch 9 |
| [UltraSpeed](XLR8_UltraSpeed.fbx) | Stream both arms back at top speed | 0.267 | Yes | LeftContact 1, RightContact 9 |
| [UltraSpeedExit](XLR8_UltraSpeedExit.fbx) | Recover into the ready pose | 0.300 | No | Brake 6 |
| [Punch01](XLR8_Punch01.fbx) | Left jab | 0.333 | No | Contact 8 |
| [Punch02](XLR8_Punch02.fbx) | Right hook | 0.383 | No | Contact 10 |
| [Punch03](XLR8_Punch03.fbx) | Left uppercut | 0.450 | No | Contact 12 |
| [GuardEnter](XLR8_GuardEnter.fbx) | Raise both forearms | 0.183 | No | Guard 12 |
| [GuardHold](XLR8_GuardHold.fbx) | Hold both hands in front of the face | 1.000 | Yes | — |
| [GuardExit](XLR8_GuardExit.fbx) | Drop the guard and recover | 0.200 | No | — |

## Playback

Use **Run** whenever XLR8 travels normally. **Sprint** is faster and **UltraSpeed** uses its own entry, loop and exit. XLR8 has no walking clip. The [movement rule](../../../../docs/PRODUCTION_PLAN.md) applies across the roster. Hovering characters retain their own movement style.

The five moves follow [the normal kit](../../../../docs/NORMAL_FORM_MOVESETS.md) and fit the 0.25, 0.35, 0.80, 0.75 and 0.60 second server action windows. Each clip is in place. The game controller supplies the dash, passing path, vortex orbit, rush and skid displacement. The character stays centered in the preview. Trails, target effects and damage belong to gameplay.

1. Open the Blender action file. Select **XLR8_Rig**, then choose an action in the Action Editor. The file opens on Sprint. The embedded **xlr8_rebuild.py** script regenerates the actions and **xlr8_export.py** exports each one separately.
2. Rebuild [XLR8Clips](../../../../src/shared/XLR8Clips.luau) by running Blender with `--background XLR8_Actions.blend --python pack_studio.py` from this directory. The [packer](pack_studio.py) reads all 543 samples from the Blender actions and stores hip translations and signed 16-bit quaternions. Keep clips.json in sync with frame counts and loop flags.
3. In XenoShift place **111745467845008**, checkpoint **57**, press Play and confirm XLR8. The [installation table](../../../../docs/TRANSFORMATIONS.md#install-in-the-existing-place) lists the services and scripts. The client applies the keys in the imported bind basis to visible rigs within 320 studs. The server validates inputs and replicates action timestamps. No uploaded animation IDs are required.

## Play controls

| Input | Result |
| --- | --- |
| Move / hold Left Shift | Run at 36 or sprint at 56 studs/s |
| Left mouse | Three punch variants, then repeat the jab with 0.38 seconds of extra recovery |
| Hold F | Guard enter, hold and release |
| 1–5 | The five animations in the move table, after server acceptance |
| R | Ultra Speed entry, 84 studs/s while active and exit after five seconds. The next activation opens 14 seconds after the first. |

[Guard in Play](../../../../docs/images/xlr8-guard-in-play.jpg) · [Touch controls](../../../../docs/images/xlr8-mobile-controls.jpg). Guard, Sprint, Punch and Ultra Speed have separate touch targets. Speeds and timing are provisional. The [combat playtest](../../../../docs/XLR8_COMBAT.md) adds server movement, punch contacts, guard checks, practice enemies and local effects.

Run [play-xlr8.luau](../../../../tools/studio/play-xlr8.luau) on a Play client with XLR8 idle, all cooldowns clear and 550 studs of empty space toward world −Z. A temporary 1,500-stud platform above the map was used in testing. This drives inputs and movement, checks recovery and guard, samples the forearm relative to the player root and records field of view. The test observed 17 clips, over two studs of forearm travel, and FOV near 77°, 82° and 86°. Guard and sprint are held controls. Test two-client visibility separately.

## Blender checks

The sprint deformation check found zero rest drift and zero unweighted vertices. Regeneration reproduced the evaluated sprint mesh. Across all 543 source frames the lowest wheel stayed on the floor, the tail tip stayed above it, all loop endpoints matched and all action transitions matched their intended ready, guard or Ultra Speed pose. The largest count of edges outside the 0.45×–1.8× rest-length range was 38 of 11,060, during Skid Sweep.

Every FBX reimported with 32 bones and the intended frame count. The largest absolute error in the evaluated skinning matrices was below 0.000006. To repeat the check, open a disposable copy with Blender 5.1 in background mode and run [verify_exports.py](verify_exports.py). The verifier replaces the in-memory scene while checking the files.
