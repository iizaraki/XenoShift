# Heatblast remodel

[Blender source](Heatblast_Remodel.blend) · [Skinned GLB](Heatblast_Remodel.glb) · [Portrait](Heatblast_Remodel_Hero.png) · [Previous art pass](../README.md#earlier-skin)

![Front, three-quarter, profile and back views](Heatblast_Remodel_Turnaround.png)

This pass adapts XenoShift’s [animated Heatblast source](../animations/Heatblast_Actions.blend). The skull markings, high collar, flame silhouette, curved hands and split toes follow the [classic turnaround](https://fc00.deviantart.net/fs71/f/2010/048/a/a/Ben_10_HeatBlast_design_by_Devilpig.jpg) and [Dave Johnson’s concept](https://x.com/TheDevilpig/status/1007968869397483523). The chest dial retains its original modeled inlays. No outline shell is required.

![Sprint, two-hand guard, right hook and Fireball release in Blender](Heatblast_Remodel_Action.png)

![Flame tip motion sampled in Studio and rendered in Blender](Heatblast_Crown.gif)

The close-up replays rotations sampled from the Studio controller on the Blender ready pose. The test switches from idle to 34.5 studs/s and back over 2.4 seconds. In-game fire, particles and light are separate from the weighted mesh shown here.

| Property | Value |
| --- | --- |
| Geometry | One mesh, 4,498 source vertices, 8,812 triangles. Previous mesh had 9,888 triangles. |
| Skin | 31 Blender bones. No changes to joint origins or parents. The 28 animated bones still use the [15 clips](../animations/README.md). Only the flame tips take additional weight from `FX_Crown`. |
| Surface | Single material with embedded 2,048 × 2,048 [color](Heatblast_Crust.png) and [emission](Heatblast_Fissures.png) textures. The UV layout differs from the previous skin. |
| Scale | 3.665 m high in Blender, Z up, facing −Y. Slot 1 is 6.5 studs including the flame. |
| Playback | Actions stay in the Blender file and in the game’s packed clips. The GLB holds the skinned rest pose. |

## Studio movement and lighting

[Watch the run and sprint](Heatblast_Studio_Run.mp4) · [Compare the idle pose at noon and midnight](Heatblast_Studio_Lighting.mp4)

[![Heatblast standing in the city at noon and midnight](Heatblast_Studio_Lighting.jpg)](Heatblast_Studio_Lighting.mp4)

The player's avatar animator could turn the head nearly 180° and reset the arms between animation and simulation. `HeatblastMotion` now isolates the mounted rig under a local `AnimationController`. The default animator stays with the player's avatar. A rest pose lowers the hands and steadies the head while the chest breathes. Heatblast keeps his guard between punches and then eases back to rest.

The in-game run and sprint add forward lean through the spine and chest. The arms alternate against the legs and the palms turn inward. These adjustments apply to the remodeled skin in Studio. The packed Blender clips still supply the foot contacts and combat timing.

The imported thumbs sit on the wrong edges of the palms relative to the finger curl. The Studio controller reflects each posed thumb across the line from wrist to middle knuckle, then uses a neutral wrist during the arm swing. Keep this correction only for this import. If the source hands are rebuilt, check the thumb side before using the controller again. The GLB and Blender files retain the original pivots.

![Right and left hands from opposite sides at rest](Heatblast_Studio_Hands.jpg)

The crown and vents use the mesh's local bind pose so the first frame of a turn cannot displace them. The chest emblem renders on both sides. The fissures use emission strength 0.91 and tint RGB (255, 104, 66). The recordings use the same camera position for both lighting conditions. The city's normal day length and start hour are unchanged.

## Studio import

**Already installed in place `111745467845008`, checkpoint 75**. Start Play and select Heatblast to use `ServerStorage.ParkedAlienRoster.Heatblast`. The installer below is for a fresh copy of the place with the earlier skin. No further upload is needed in this project.

| Asset | Roblox ID |
| --- | --- |
| Model package | `99992079711920` |
| Skinned MeshPart | `118165540766732` |
| Color image created at import | `111713701766133` |
| Approved grayscale emission mask | `130329584314413` |
| Previous mesh, saved for restore | `90934030025643` |

The Cloud importer brought in a 3.665-stud character with an invalid emission reference (`rbxassetid://3`). [export_mask.py](export_mask.py) generates the grayscale mask from the packed emission texture in Blender. The replacement image is assigned in this place. Inserting the original package again can restore the invalid reference. The installer applies the fix to the known MeshPart, sets the target height, aligns the feet and forward direction, anchors the template and leaves the previous model available for rollback. No package update was published.

### Recovering or testing a fresh import

1. To test another import in a place with the older template, import **Heatblast_Remodel.glb** as one skinned mesh with textures. Preserve bone names including `.L` and `.R`. Verify a color map or texture is present. Leave the original roster entry in place.
2. Select just the outer imported Model. In Edit mode use [prepare-heatblast-remodel.luau](../../../../tools/studio/prepare-heatblast-remodel.luau) in the Command Bar with `MODE = "check"` first. Verify orientation, height, the 28 required bones and the flame joint. Then use `MODE = "install"` once. The script clones the imported MeshPart, sets `HeatblastRemodel` on the new template and preserves the previous template and raw import under `ServerStorage.HeatblastBeforeRemodel`.
3. Start a fresh solo Play session. Select Heatblast. Watch the crown at idle and while holding **Shift** to sprint. Hold **F** to guard, punch, try **1–5** and **R**, then revert to check cleanup. Use the [Studio animation test](../../../../tools/studio/play-heatblast.luau) on the client with fresh cooldowns and at least 70 studs of flat street clear toward world −Z.
4. To roll back, stop Play and run the same installer with `MODE = "restore"`. The original returns to slot 1, the raw import to its previous Workspace parent and the retired skin to ServerStorage.

[HeatblastMotion](../../../../src/client/HeatblastMotion.client.luau) runs [HeatblastFire](../../../../src/client/HeatblastFire.luau) after posing the rig. [HeatblastVents](../../../../src/shared/HeatblastVents.luau) maps three crown jets and twelve body seams into the animated bone frames. Close up, the client adds sparks and one small light. Beyond 64 studs it keeps the head beams and one emitter. Beyond 155 studs it disables all fire effects. Reduced motion keeps steady beams and removes the sway. Keep the [Rojo package](../../../../tools/studio/transformations.project.json) and vent positions together.

## Rebuild and check

Run from the repo root with Blender 5.1.2. The first command replaces the remodel, maps and generated vent data. It reads the animation source and saves a separate copy. To regenerate the Studio mask, run the same Blender command on the remodel with `--python assets/aliens/heatblast/remodel/export_mask.py -- <output_folder>`.

```sh
blender -b --factory-startup --disable-autoexec assets/aliens/heatblast/animations/Heatblast_Actions.blend --python-exit-code 1 --python assets/aliens/heatblast/remodel/rebuild.py
blender -b --factory-startup --disable-autoexec assets/aliens/heatblast/remodel/Heatblast_Remodel.blend --python-exit-code 1 --python tools/tests/heatblast_remodel.py -- --glb assets/aliens/heatblast/remodel/Heatblast_Remodel.glb
blender -b --factory-startup --disable-autoexec assets/aliens/heatblast/remodel/Heatblast_Remodel.blend --python-exit-code 1 --python assets/aliens/heatblast/remodel/present.py -- --hero --quality final --samples 8
blender -b --factory-startup --disable-autoexec assets/aliens/heatblast/remodel/Heatblast_Remodel.blend --python-exit-code 1 --python assets/aliens/heatblast/remodel/present.py -- --pose action --quality final --samples 8
```

The [Blender test](../../../../tools/tests/heatblast_remodel.py) checked 685 frames across all 15 actions. The worst frame had 22 of 13,249 edges outside 0.45–1.8 times rest length. All vertices have normalized weights with at most two influences. The GLB reimport matched the source weights, positions, triangles and joint origins. The rebuild reproduced the mesh hash.

In Studio, the importer kept the 28 motion bones and weighted `FX_Crown`. The two unused palm marker bones stayed in Blender. The game uses the animated hand bones for its cast effects. In checkpoint 75 the solo test sampled 814 poses across 15 clips in 17.47 seconds. A separate pass checked both thumbs on all 523 packed samples, with inward palms through idle, running and sprinting. It detected 0° of unwanted head or wrist rotation across the animation step. The hands settled at the hips after Fire Surf. Peak front-to-back wrist separation on the weaker side was 2.41 studs running and 2.58 sprinting. The crown tipped 1.51–9.53° at idle and 22.47–27.79° in sprint. All three flames stayed attached. A separate check at seven headings kept the flame bases within 0.44 studs of the crown.

At 8, 80 and 160 studs the earlier distance test enabled 16, 1 and 0 emitters respectively. Returning to 6 studs re-enabled all 16. Reverting to human removed the skin, isolated controller and fire while retaining the avatar animator. The city and glow were checked at noon and midnight. A physical phone and a second player still need testing.
