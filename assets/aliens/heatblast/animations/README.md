# Heatblast combat animations

## Play the 15 clips in Studio

[Watch the Studio take](Heatblast_Studio.mp4) · [Editable actions](Heatblast_Actions.blend) · [Client playback](../../../../src/client/HeatblastMotion.client.luau)

Open XenoShift place **111745467845008**, Team Create checkpoint **68**. Press Play, click the watch and confirm the first slot on page one. Stand still to see the breathing loop. Moving starts a run immediately. Shift changes the stride and raises speed from 23 to 34.5 studs/s. On touch, use the right-hand pad.

| Input | Motion |
| --- | --- |
| Click or Punch | Jab, hook, uppercut, then jab again. Four consecutive hits push a practice target back with a half-second tumble. |
| Hold F or Guard | Raise both arms, hold with a breathing loop and lower them on release. Keep moving to check the legs under guard. |
| 1 · Fireball | Draw the right shoulder back and throw from the palm. |
| 2 · Flame Burst | Sink into a two-handed push and recoil. |
| 3 · Jet Dash | Lean forward, trail both hands and tuck the legs. |
| 4 · Flame Pillar | Crouch, scoop with both hands and lift overhead. |
| 5 · Firebreak | Shift weight and sweep the right hand across the body. |
| R · Fire Surf | Step onto a staggered stance and bank with flames at both feet. Move to steer. |

Punch contacts use the original frame timings below. Damage uses the current practice values of 7, 8 and 10 HP. Guard, sprint and punch recovery use the server action gate. The five casts and Fire Surf preview the motion and local flame cues. Projectile hits, area damage, dash propulsion, surf travel and Heatblast Ultimate remain future work. Fire Surf currently has a three-second animation and seven seconds of recharge. The special sits beside the watch on desktop and has its own button on touch.

Run [play-heatblast.luau](../../../../tools/studio/play-heatblast.luau) in a fresh solo Play client after selecting Heatblast on a clear street. Leave at least 55 studs open toward world −Z. The test samples bone motion, held guard, action cues and recovery. The recorded take uses a closer review camera, daytime lighting and a cleared practice lane in Play only. Normal gameplay retains the locked camera and city cycle.

## Rebuild the Studio library

Open the project root in a shell with Blender 5.1 available.

```sh
blender --background --factory-startup --disable-autoexec assets/aliens/heatblast/Heatblast.blend --python-exit-code 1 --python assets/aliens/heatblast/animations/pack_studio.py
```

The [packer](pack_studio.py) reads the existing rig, adds the [three locomotion loops](locomotion.py) and [six casting actions](casts.py) and writes a separate editable Blender copy and [packed clip module](../../../../src/shared/HeatblastClips.luau). The source model remains unchanged. Preview the original six actions at 24 fps and the nine additions at 60 fps. Studio interpolates the ready stance and surf at 30 samples per second and retains the native rate for other actions. The 28 mounted bones use rest-relative rotations with pelvis translation. No published animation IDs are required.

## Original punch and guard sources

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

## Optional FBX import check

1. Import the [Heatblast model](../Heatblast.glb) into a test place and select its custom rig in the Animation Editor.
2. Use the editor’s **Import** menu to load one FBX onto that rig. Play each punch, then test the guard entry, looping hold and release. Only the hold should loop. [Roblox custom character animation guide](https://create.roblox.com/docs/resources/beyond-the-dark/custom-characters)
3. Check alignment of the hands and elbows over a locomotion track. Verify entry and release at gameplay camera distance. Record the place checkpoint, owner and published animation IDs in the handoff.

## Verification

The combined Blender source preserves the wider chest and all six actions. All 5,059 rest vertices match the approved profile, with identical mesh topology, weights and bind matrices. All 86 authored frames were checked after saving and reopening the source. The three punches share their ready pose, the guard transitions match, and both ends of the hold loop coincide. Rebuilding the actions reproduced every sampled pose.

Each FBX was imported into an empty Blender scene. All 31 bones were present and only the 20 intended upper-body bones had animation tracks. The root, pelvis, legs and effect sockets have no tracks. Bone positions matched the source within 0.000003 Blender units, and each skin-transform matrix element matched within 0.000007. The mesh had zero unweighted vertices and zero measured drift at rest. The uppercut had the largest deformation count, with 36 of 9,708 edges outside the 0.45×–1.8× rest-length range on its worst frame.

In solo Play the mounted model passed all 15 clips. The guard moved both hands while held. Four punch contacts left a 120 HP target at 88 HP, two studs back. Fire Surf kept both foot effects through the active window, cleared the emitters and trails, and rejected an early recast. Check latency with a second client and performance on a physical phone next.
