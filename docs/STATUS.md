# XenoShift status

## Current milestone

Studio checkpoint **75** has [Heatblast’s remodel](../assets/aliens/heatblast/remodel/README.md) in slot 1 at 6.5 studs. [Draft PR #45](https://github.com/iizaraki/XenoShift/pull/45) builds on [#44](https://github.com/iizaraki/XenoShift/pull/44). The place is saved and unpublished. Heatblast now has an isolated animator to prevent head flips and hand resets. Both [thumbs](../assets/aliens/heatblast/remodel/Heatblast_Studio_Hands.jpg) face forward at rest, with the palms toward the thighs. The [run and sprint](../assets/aliens/heatblast/remodel/Heatblast_Studio_Run.mp4) lower his torso and alternate his arms. The [noon and midnight comparison](../assets/aliens/heatblast/remodel/Heatblast_Studio_Lighting.mp4) shows the relaxed idle, attached crown fire and retuned crack glow. All 15 clips passed in Solo Play. Reverting removed the controller and fire. The original template and import remain in `ServerStorage.HeatblastBeforeRemodel`. **Next, check the rig from a second client and measure phone performance before publishing.**

Studio checkpoint **68** adds [Heatblast’s 15 playable animations](../assets/aliens/heatblast/animations/README.md) on top of [draft PR #43](https://github.com/iizaraki/XenoShift/pull/43). The Heatblast branch is `codex/heatblast-animations`. The [Studio video](../assets/aliens/heatblast/animations/Heatblast_Studio.mp4) covers running, sprinting, three punches, guard, all five casts and Fire Surf. Solo Play confirmed the mounted joints, cooldowns, flame cleanup and the fourth-hit reaction on both starters. The place is saved without publishing. After the art check, wire Fireball’s palm release at 10/60 s to server-validated aim and impact. Cast damage, powered traversal, Heatblast Ultimate, PvP and physical-device testing remain open.

[PR #40](https://github.com/iizaraki/XenoShift/pull/40), [#41](https://github.com/iizaraki/XenoShift/pull/41) and [#42](https://github.com/iizaraki/XenoShift/pull/42) merged into main at `cf72d7f`. Studio checkpoint **67** introduced the [XLR8 playtest](XLR8_COMBAT.md) in [draft PR #43](https://github.com/iizaraki/XenoShift/pull/43). Slot 1 delivers 11 normal or 13 Ultimate passes in 2.88 seconds. All four attacks last 80% of their previous duration and have distinct Ultimate motion on the mounted rig. Both forms cross the Redline lane 18 times in six combos. Vortex expands over 12 laps normally and 16 in Ultimate. Ultra Speed reaches 224 or 600 studs/s and widens the field of view to 98° or 106° at full speed. It runs for 15 seconds before a 25-second recharge. After 500 damage, press G or tap Activate for 45 seconds of Ultimate. Four consecutive punch hits trigger a short shove and a half-second ragdoll on eligible NPCs. The special sits beside the watch on desktop and on the touch pad on mobile. The solo test checked physical laps, hit counts, charge and recovery. The checkpoint is saved without publishing. [Watch the Studio preview](../assets/aliens/xlr8/animations/XLR8_Ultimate_Studio.mp4). Check multiplayer movement and phone performance next.

The project uses a [slightly realistic visual style](PRODUCTION_PLAN.md#visual-direction). Keep the HUD readable against the city, with dark panels, subtle depth and colored energy cues.

[PR #39](https://github.com/iizaraki/XenoShift/pull/39) merged the HUD into main. The [transformation branch](TRANSFORMATIONS.md) connects confirmation to server-side rig selection, reversion, watch timing and camera framing. Studio checkpoint **57** saves these changes without publishing, with Way Big at 300 studs and his Ultimate at 500. All 20 imported templates passed the mount check. Each form has its own speed, green reveal and temporary sound. Heatblast, Four Arms and XLR8 start unlocked. Fixed camera distance scales with each form and field of view increases with actual horizontal speed. XLR8 is the first animated form. Two-player replication still needs review.

Studio checkpoint **49** contains the [editable HUD and two-page selector](OMNITRIX_UI.md#studio-watch-checkpoint) at 70% scale on PC and mobile. Both meters are continuous. The angled ultimate bar spans 70% of the move row and is the only control that takes the alien’s color. The server now admits one numbered move at a time and tracks [97 individual cooldowns](NORMAL_FORM_MOVESETS.md#normal-move-cooldowns) across 20 forms. Dark shading clears from top to bottom. The [10 HUD models](../assets/ui/combat-hud/), [28 selector parts](../assets/ui/selector/) and source files are on this branch. The place is saved without publishing. Hit resolution for the other forms, Figma sync and physical phone testing remain open.

Studio checkpoint **32** contains the [10,000 × 10,000-stud city](CITY.md) with 99 dispersed skyscrapers, 88 whole-lot complexes and a visible 40-stud boundary. Xeno Square spans two blocks east of spawn. Checkpoint 53 updates the tower, district and both public signs. The 24-minute day and night cycle fades the lamps, sign lighting and office windows at dusk and dawn. See the [Studio guide](CITY.md#rebuild-and-test) for the build order and test scripts. All 20 display rigs are stored in `ServerStorage.ParkedAlienRoster`. The next playable encounter is the Heatblast robbery in Meridian Bank. [PC and mobile simulation tests](CITY_PERFORMANCE.md) cover the optimized window lighting. Physical phone performance remains to be measured before release.

All 20 roster aliens have normal-form movesets, Blender models and rigs on the default branch, including [Ghostfreak](../assets/aliens/ghostfreak/README.md). The [Atomix gallery](../README.md#atomix) shows his approved rig in motion. All 20 normal forms have outline-free Blender sources and GLBs. Studio checkpoint 10 removes 487 outline MeshParts. [Geometry and performance check](OUTLINE_REMOVAL.md). Atomix’s six reactor chambers animate in Play. Studio checkpoint 15 scales the replacement roster for a city with roughly 100-stud buildings. The parked Way Big template stands 70 studs tall, Humungousaur 18 and Gravattack 15. [Current heights, materials and Play verification](STUDIO_ROSTER_LINEUP.md). The [original import check](STUDIO_IMPORT_CHECK.md) records the baseline rigs and sizes. The [main README gallery](../README.md#alien-x) shows both approved Alien X forms and their fixed-glide previews. The next gameplay milestone is the one-block Heatblast robbery and guard test.

The detailed [production plan](PRODUCTION_PLAN.md) is now recorded in the repository, with its [original version 0.1 PDF](reference/Alien_City_Game_Production_Plan.pdf) retained for reference. It covers the full gameplay and asset plan, proposed systems and tools, six build milestones, quality gates, and decisions still open. The first gameplay encounter still needs implementation and a Studio playtest.

The detailed modeling entries below record earlier milestones. Use the current geometry table above for import counts and rendering requirements.

### Setup progress — 2026-12-07

- Connected this workspace to `https://github.com/iizaraki/XenoShift` and verified read and push permissions for the current GitHub sign-in.
- Reviewed `main` at `028a552` (initial README commit). No open pull requests or issues existed before this setup change, and there were no existing repository instruction files to merge.
- Added the supplied `AGENTS.md` and this status document on `codex/xenoshift-workflow-setup`, preserving the README and the supplied workflow instructions.

## Agreed game direction

- XenoShift is a third-person Roblox game about transforming into aliens and responding to city crimes. Players can respond solo or cooperate against NPCs. PvP is deferred.
- The city environment is in Studio. Start encounter scripting with the Meridian Bank block, then use the existing roads and districts for later missions.
- Aliens are unlockable and need distinct models, rigs, animations, abilities, VFX, and sounds.
- Leaving an alien early returns the player to human form. Using half the charge means waiting half the full Omnitrix recharge time. The previous alien starts its own reduced cooldown immediately. After recharge, the next eligible alien starts at 100% Omnitrix charge. See the [switching rules](PRODUCTION_PLAN.md#supported-transitions). Return control to the third-person camera after the sequence.
- The [offline cooldown rule](PRODUCTION_PLAN.md#supported-transitions) is agreed. Time offline counts toward both the watch recharge and each alien’s cooldown. Persistence and rejoin playtesting are pending.

### Jetray rig handoff

Jetray’s approved *Alien Force* model has a 38-bone rig with 9 skinned outline shells. The Blender source and reimported GLB passed individual bone and compound pose checks. [Source, skinned GLB and motion preview](../assets/aliens/jetray/README.md).

Next, import the GLB beside Big Chill in a Studio test place. Spread and fold both wings, check the membrane-to-tail junction, and inspect the outlines at gameplay camera distance. Studio asset IDs and a place checkpoint are pending.

### Feedback rig handoff

Roster entry 15 has a 53-joint Blender rig. The source and reimported GLB passed the individual joint and compound pose checks. [Source, export and previews](../assets/aliens/feedback/README.md).

Import the skinned GLB in a Studio test place. Check the elbow, fingertip contacts and cable tips through a reach, then record the checkpoint and relative scale.

### Normal-form combat design — 2026-12-09

The [normal-form moveset design](NORMAL_FORM_MOVESETS.md) covers all 20 aliens, the two unblockable attacks per kit, the separate specials, and each alien’s boss role and PvP counters. It uses the selected S-tier Lodestar from [PR #15](https://github.com/iizaraki/XenoShift/pull/15). XLR8’s special is Ultra Speed. Alien X always hovers, uses Space Fold as his chargeable teleport special, and has Celestial Verdict in normal slot 5. All twenty forms have proposed [gameplay weights for impact damage](NORMAL_FORM_MOVESETS.md#weight-and-impact-damage). The next combat task is to test Heatblast in the one-block robbery and check his guard interactions against a training dummy. Damage, timing and multiplayer feel still need Studio playtests.

[Heatblast’s six punch and guard clips](../assets/aliens/heatblast/animations/README.md) are included in the Studio animation library. [Ghostfreak’s asset record](../assets/aliens/ghostfreak/README.md) covers his skinned export and Studio checks.

## Next milestone after setup

### Starter model revisions

XLR8, Four Arms and Heatblast have a second Blender art pass. Use the revised sources and GLBs linked below for Studio testing. XLR8 has a projecting jaw, blade-shaped claws and a longer tail. Four Arms has a squared chin, fuller forearms and larger hands and feet. Heatblast has raised basalt plates, wider molten channels and a reshaped flame crown. All three exports passed their deformation checks. The next shared art task is to compare scale and ground contact in one Studio test place.

### XLR8 animation handoff

Grounded aliens run whenever moving. Hovering forms keep their glide. [XLR8’s animation library](../assets/aliens/xlr8/animations/README.md) has 17 packed clips, including the archived Quick Step. The current rig plays 16 using local joint keys. [Server movement and damage](XLR8_COMBAT.md) drive the four attacks. Check remote motion with two clients next.

### Heatblast art handoff

The [current Blender source](../assets/aliens/heatblast/remodel/Heatblast_Remodel.blend) has 8,812 triangles and 31 bones. The [previous 9,888-triangle version](../assets/aliens/heatblast/README.md#earlier-skin) remains available for rollback. Keep the animation library as the source of the original clips. [Compare the remodel from four angles](../assets/aliens/heatblast/remodel/Heatblast_Remodel_Turnaround.png).

Heatblast has [three normal punches and a two-handed guard](../assets/aliens/heatblast/animations/README.md). The six FBX clips passed Blender round-trip and transition checks on the wider model. Its editable source matches the approved rest mesh exactly. The packed clips run on the mounted rig without published animation IDs. See the current milestone for the place checkpoint.

Prototype third-person movement on one city block with **Heatblast** as the first alien, one robbery, and a saved reward. Add **Four Arms** second to test early switching and both cooldowns and **XLR8** third for traversal and rescue gameplay before expanding the map and roster.

### Four Arms art handoff

**Blender model and rig complete.** Reuse the [Four Arms source, GLB and previews](../assets/aliens/four-arms/README.md) for the second alien. The original-series model has four independent arm chains. The four-hand rig has 60 bones. The character and contour total 20,152 triangles, including 14,896 on the character surface. Next, import it beside Heatblast in a Studio test place, compare scale, and check shoulder deformation. The Studio checkpoint and asset IDs are pending. XLR8 art is available in the handoff below.

### Atomix rig handoff

The approved Omniverse Atomix has a 40-bone rig in [PR #32](https://github.com/iizaraki/XenoShift/pull/32). The source and skinned GLB passed all individual joint checks. The 97 outline shells followed their meshes through the sampled poses and separate 90° elbow and knee bends. [Front and profile rig preview](../assets/aliens/atomix/Atomix_Rig.gif).

Studio checkpoint 9 has the animated reactor liquid and an anchored Atomix beside spawn. Both forearm canisters held the moving pattern through elbow bends. At checkpoint 15 the replacement Atomix stands 11 studs tall and carries the source material colors on all 107 non-reactor meshes. [Studio liquid handoff](../assets/aliens/atomix/README.md#animated-liquid-in-roblox-studio).

### Clockwork rig handoff

Clockwork’s approved model now has a 31-joint rig and 58 skinned outline shells. The winding key, both arms and all eight two-part fingers can be posed. The source and exported GLB passed the individual joint and two-hand guard checks. [Source, export and previews](../assets/aliens/clockwork/README.md).

Import Clockwork beside an existing alien in a Roblox Studio test place. Check the key, hand clearance, scale and outlines from the gameplay camera, then record the place checkpoint and asset IDs.

### Alien roster decision - 2026-12-07

- The initial planned roster is **20 Ben 10 aliens**, documented with power tiers, strengths, and signature abilities in [ALIEN_ROSTER.md](ALIEN_ROSTER.md).
- Confirmed first-three build order: **Heatblast -> Four Arms -> XLR8**. **Alien X is a late-game unlock.** This settles the previous open question of which alien to build first.
- The 7 December list included Upgrade. On 8 December, S-tier Lodestar took slot 11.
- Power tiers are XenoShift design rankings, not official canon rankings. The current [combat design](NORMAL_FORM_MOVESETS.md) records the kits. Later build order, unlock costs and balance values remain open.
- The [main README](../README.md#current-state) links the 20 model and rig handoffs. Playable transformations and combat still need Studio integration.

### XLR8 art handoff

**XLR8 modeling and rigging are complete in Blender.** The [asset record](../assets/aliens/xlr8/README.md) contains the editable source, the skinned GLB, the classic design reference and pose previews. Seven deformation checks passed in both files, including the articulated tail and roller. The next traversal task is to import XLR8 into a Studio test place, compare scale with Heatblast, and check wheel contact and tail clearance before authoring the run cycle. The [Four Arms asset record](../assets/aliens/four-arms/README.md) contains its current version.

### Diamondhead art handoff

**Replacement model and rig merged in [PR #8](https://github.com/iizaraki/XenoShift/pull/8).** The new character was built from an empty Blender scene using the confirmed original-series illustration. The [asset record](../assets/aliens/diamondhead/README.md) includes the reference, four previews, Blender source and GLB. The character and contour total 6,844 triangles, including 4,126 on the character surface, on one 34-bone rig. Eight broad arm panels are single planar polygons in the source. Ten isolated pose tests passed in both the saved source and the re-imported export. Next, check scale and shoulder clearance beside Four Arms in Studio. Place checkpoint and asset IDs are pending.

### Cannonbolt art handoff

**Cannonbolt is modeled and rigged in Blender.** Reuse the [source, two GLBs and curl previews](../assets/aliens/cannonbolt/README.md) for roster entry five. The standing model has 35,852 triangles and 40 bones. Eight joint tests passed in both the source and the re-imported standing GLB. The separate rolling GLB matches the closed shell and spins around its center. Next, import both forms beside Diamondhead in Studio, check scale and curl playback, and record the test-place checkpoint. Studio asset IDs and rolling gameplay are pending.

### Rath art handoff

**Rath’s approved Blender model is rigged.** For roster entry six, reuse the [editable source, rigged GLB, face close-up and pose sheet](../assets/aliens/rath/README.md). The face has an articulated muzzle and jaw. The rebuilt shoulders and forearms have skinned ink contours. Fourteen joint checks passed in the source and re-imported GLB. Next, check scale, outlines and claw clearance beside Cannonbolt in Studio. The place checkpoint and asset IDs are pending.

### Outline review after Rath

Rath is on `main` through [PR #11](https://github.com/iizaraki/XenoShift/pull/11). Five earlier characters were inspected in Blender and in their GLBs. [Diamondhead’s matched renders](../assets/aliens/diamondhead/Diamondhead_Outlines.png) show the new exportable crystal contour. The Four Arms and XLR8 outlines landed in [PR #12](https://github.com/iizaraki/XenoShift/pull/12), which merged into [PR #9](https://github.com/iizaraki/XenoShift/pull/9). Both refined models reached main through #9. Diamondhead’s outline reached main through [PR #13](https://github.com/iizaraki/XenoShift/pull/13). The Blender source, GLB and outline comparison for each of the three characters on main matched its reviewed version. Heatblast’s emissive channels separate the basalt plates, and Cannonbolt’s modeled dark rims separate the armor through the curl. Their existing treatments were retained.

Next, check the three outlined exports at normal gameplay camera distance in a Studio test place and record the checkpoint.

### Humungousaur art handoff

**The standard Alien Force Humungousaur model and rig are approved.** Reuse the existing [Blender source, GLB and reference](../assets/aliens/humungousaur/README.md) for roster entry seven. The [outline comparison](../assets/aliens/humungousaur/Humungousaur_Outlines.png) uses a fresh import of the GLB. All 17 joint checks passed on both the source and the export, including motion of the outline with the jaw, fingers, toes and tail.

Next, compare Humungousaur with Rath in a Studio test place and record the checkpoint, scale, tail clearance and gameplay-distance outline result. Studio asset IDs and the growth mechanic are pending. Swampfire is roster entry eight.

### Alien X rig handoff

[PR #33](https://github.com/iizaraki/XenoShift/pull/33) contains the new ultimate mesh and both skinned Alien X exports in their fixed GALVAN-style glide stance. Both 30-bone rigs passed individual joint and root-only glide checks. The owner approved the rebuilt ultimate shown in the [four-view turnaround](../assets/aliens/alien-x/AlienXUltimate_Turnaround.png) and [glide preview](../assets/aliens/alien-x/AlienXUltimate_Rig.gif).

Every alien now has a species-specific reveal sound in the design. The server audio hook and the fixed-hover visual mount passed local checks with Studio API doubles. The owner will provide the audio. No Studio session or gameplay controller was available for live integration. [Integration and playtest steps](TRANSFORMATION_PRESENTATION.md).

For the Alien X Studio pass, import both GLBs into the test place. Set the visible hover gap, wire the reveal on successful transformations, and test with the owner’s recordings and a second client. Use the galaxy surface alone and record the checkpoint and asset IDs.

### Way Big rig handoff

The approved model has a 42-bone rig and 50 skinned outline shells. Both elbows and both knees passed independent bends from 0° to 90° in Blender and the reimported GLB. [Motion preview and repeatable checks](../assets/aliens/way-big/README.md).

Import this GLB in a Studio test place, set Way Big beside a player avatar and repeat the elbow and knee bends at the intended giant scale. Record the checkpoint, scale and gameplay-camera result.

### Lodestar roster decision — 8 December 2026

Lodestar replaces Upgrade at entry 11 of the [20-alien roster](ALIEN_ROSTER.md). His XenoShift power tier is S, with magnetism as his combat and rescue specialty.

Humungousaur reached main through [PR #14](https://github.com/iizaraki/XenoShift/pull/14). The 20 normal-form kits are now recorded in the [combat design](NORMAL_FORM_MOVESETS.md).

### Swampfire art handoff

Swampfire, roster entry eight, has an approved *Alien Force* look and a 41-bone Blender rig. Reuse the [editable source and GLB](../assets/aliens/swampfire/README.md) for further work. Fourteen movement checks passed on the character and its skinned outlines in both files. The [turnaround](../assets/aliens/swampfire/Swampfire_Turnaround.png) includes a bent-arm pose.

Next, import Swampfire beside Heatblast in Studio and record root contact, relative scale and outline visibility at gameplay distance. The Studio checkpoint, asset IDs and gameplay animations are pending.

### Big Chill art handoff

Big Chill’s approved *Alien Force* model has a 56-bone rig in both the spread and cloaked exports. The four wing roots and tips, hood, and two cloak panels and hems carry their outline meshes. See the [Blender source and rigged GLBs](../assets/aliens/big-chill/README.md) and [motion preview from both exports](../assets/aliens/big-chill/BigChill_Rig.gif).

The source passed 28 independent joint checks. The reimported spread and cloaked GLBs passed 23 and 13 respectively. Next, import both GLBs into a Studio test place and check wing clearance and the cloak silhouette at gameplay distance. The place checkpoint, asset IDs and gameplay animations are pending.

### Echo Echo art handoff

Echo Echo’s approved *Alien Force* model has a 38-bone rig. Both shoulder cables flex with the head, clavicles and arms while their ends follow the ear receivers and backpack. The [asset handoff](../assets/aliens/echo-echo/README.md) includes the Blender source, neutral and open-mouth rigged GLBs, and a [front and rear motion preview](../assets/aliens/echo-echo/EchoEcho_Rig.gif).

The source and both reimported GLBs each passed 38 independent joint checks and a 53-frame deformation test across all ten outlined regions. Next, import both forms into a Studio test place and check cable clearance and outline visibility at gameplay distance. The place checkpoint, asset IDs and gameplay effects are pending.

### Lodestar art handoff

Lodestar’s *Alien Force* model and 29-bone rig are complete in Blender. The shoulder arch is 27% deeper in profile. The [asset record](../assets/aliens/lodestar/README.md) links the source, skinned GLB, profile comparison, motion preview and series references. Both the source and reimported GLB passed 29 individual bone checks and a 49-frame pose test across all 21 meshes. The floating head cleared the shoulders and all ten outlines followed their surfaces.

Next, import Lodestar beside Echo Echo in a Studio test place and check scale, head clearance and pincer outlines at gameplay distance. The place checkpoint and asset IDs are pending. Lodestar occupies slot 11 at tier S in the [current roster](ALIEN_ROSTER.md).

### Earlier alien side profiles

All ten models preceding Lodestar were reviewed from the front and side. Humungousaur’s chest is 19% deeper at the ribs. Four Arms, Diamondhead, Heatblast and Swampfire also have deeper torsos. The [profile review](SIDE_PROFILE_REVIEW.md) links the matched renders and records the five source and export checks, Humungousaur’s reach tests and the Heatblast animation handoff.

Next, test the revised GLBs at gameplay distance in Studio, starting with Humungousaur beside Rath. The [Heatblast Blender source](../assets/aliens/heatblast/Heatblast.blend) already combines the approved profile with the six combat actions.

### Chromastone rig handoff

Chromastone’s approved *Alien Force* model has a 44-bone rig with 42 skinned outline shells. The Blender source and reimported GLB passed individual bone and compound pose checks. [Source, skinned GLB and motion preview](../assets/aliens/chromastone/README.md).

Next, import the GLB beside Diamondhead in a Studio test place. Pose the hands away from the hips, turn the shoulders and inspect the rear crystals and outlines at gameplay camera distance. Studio asset IDs and a place checkpoint are pending.

### Gravattack rig handoff

Roster entry 16 has a 35-joint Blender rig. The source and reimported GLB passed the individual joint and compound pose checks. [Source, export and previews](../assets/aliens/gravattack/README.md).

Import the skinned GLB in a Studio test place. Raise both arms and inspect the shoulder, elbow, wrist and outlines at gameplay distance. Record the checkpoint and scale.

### Ghostfreak art handoff

Ghostfreak’s approved original-series model has a 47-bone rig, individual finger controls, a ten-joint tail and five weighted outline shells. The [asset record](../assets/aliens/ghostfreak/README.md) links the editable source, skinned GLB and pose sheet. Source and export passed all 47 individual movement checks. Next, compare scale, hover height and outline visibility with Lodestar in Studio.
