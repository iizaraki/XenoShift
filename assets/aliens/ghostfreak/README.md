# Ghostfreak

**Current game asset.** The outline-free normal form has 22,071 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 12 is Ben’s original-series Ghostfreak in his protective grey skin. The model follows the hunched pose in the series drawing, including the tilted cowl, single pink eye, classic chest dial, pointed elbows, long fingers and hooked tail. The episode frame guided the shoulder slope and the way the skin opens around the eye and dial. The rear markings and front-to-back depth are interpretations. [Full-body drawing](https://ben10hero.com/wp-content/uploads/2016/07/ghostfreak_os.png) · [Episode frame](https://ben10hero.com/wp-content/uploads/2016/07/ghostfreak_ghostfreaked_out_1.png)

![Original-series Ghostfreak in the reference pose](Ghostfreak_Preview.png)

## Open and pose

Open [Ghostfreak.blend](Ghostfreak.blend) in Blender 5.1. Select `Ghostfreak_Rig` in the character collection and enter Pose Mode. Rotate the cowl, either forearm, an individual finger or the ten-joint tail. The root moves the entire floating character. The embedded `gf_rebuild.py` rebuilds the mesh, armature and weights from the modeling stages.

Import the [skinned GLB](Ghostfreak.glb) into an empty scene to try the same poses. The neutral pose is the approved drawing pose. The left forearm and the flank have independent surfaces so the arm can reach away from the torso. Each of the five ink shells shares its paired skin influences. The eye, markings and dial also follow the rig.

![Ghostfreak in neutral front and profile views and two reaching poses, rendered from the GLB](Ghostfreak_Rig.png)

The [turnaround](Ghostfreak_Turnaround.png) and [eye, dial and finger study](Ghostfreak_Details.png) record the approved static likeness.

## Verification

| Check | Result |
| --- | --- |
| Skeleton and export | 47 bones, including 24 finger segments and ten tail segments. All 17 meshes are bound to one skin. Each vertex has one to four normalized influences. |
| Neutral likeness | The new GLB and the approved static GLB overlap across 99.93% of their combined front silhouettes in the matched view. |
| Deformation | All 47 controls moved the character when tested individually in the source and reimported GLB. The five shell-to-skin gaps stayed at or below 0.01467 Blender units. |
| Combined reach | Of 24,820 skin edges tested, one far-arm edge crossed the 0.45–1.8 stretch range. The source and export produced the same count. Eye and dial clearance held, and the maximum increase in fissure-to-skin distance was 0.0032 Blender units. |
| Rest pose and rebuild | The five skin regions passed the Blender Character rest and weight checks. Rebuilding the source reproduced mesh positions, connectivity counts and skin weights. |
| Export contents | 38,469 triangles including 16,398 outline triangles. The largest individual mesh has 5,300 triangles. |

## Handoff

Next, import the skinned GLB beside Lodestar in a Roblox Studio test place. Compare floating height and scale, flex both wrists and the tail, and inspect the contours at gameplay distance. The Studio checkpoint, asset IDs, gameplay animations and phasing effects are pending.
