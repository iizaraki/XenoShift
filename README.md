# XenoShift

XenoShift is a planned third-person Roblox city adventure about unlocking unique alien characters and abilities, transforming, responding to crimes, fighting enemy NPCs, and rescuing civilians. The first playable release supports solo and cooperative PvE. Boss encounters and PvP are planned for later.

## Visual direction

XenoShift has a **slightly realistic** look. City streets, lighting and surface materials give the world a sense of scale. The HUD uses square graphite controls, recessed displays and brushed metal edges. Watch charge, move indicators and the touch controls keep their green accents across the entire roster. **Only the ultimate meter changes color with the alien.** See the [art and UI guide](docs/PRODUCTION_PLAN.md#visual-direction).

## City in Studio

[![Xeno Square tower](docs/images/xeno-square-tower.jpg)](docs/CITY.md)

Walk east from Civic Commons to [Xeno Square](docs/images/xeno-square.jpg), renamed in Studio checkpoint **53**. The red steps and tower face a two-block pedestrian district. Beyond the square, 122 billboards appear across 121 blocks. A 24-minute day and night cycle brings up the lights at dusk and fades them at dawn.

The **10,000 × 10,000-stud** city has 99 skyscrapers, 88 large-footprint buildings, 17 landscaped parks and a 40-stud perimeter wall. [See the plazas, parks, lighting controls and build instructions](docs/CITY.md).

## Heatblast remodel

[![Heatblast from the front, three-quarter view, side and back](assets/aliens/heatblast/remodel/Heatblast_Remodel_Turnaround.png)](assets/aliens/heatblast/remodel/README.md)

[Watch the flame tips bend](assets/aliens/heatblast/remodel/Heatblast_Crown.gif) · [Inspect the new rig in action](assets/aliens/heatblast/remodel/Heatblast_Remodel_Action.png) · [Blender source, GLB and Studio setup](assets/aliens/heatblast/remodel/README.md). The 8,812-triangle model keeps all 15 clips. Select Heatblast in Studio checkpoint **74**. The fire on his head bends back as he sprints, and smaller flames follow 12 body cracks.

[Watch the revised run and sprint](assets/aliens/heatblast/remodel/Heatblast_Studio_Run.mp4) · [Compare idle at noon and midnight](assets/aliens/heatblast/remodel/Heatblast_Studio_Lighting.mp4)

[![Heatblast at noon and midnight in Roblox Studio](assets/aliens/heatblast/remodel/Heatblast_Studio_Lighting.jpg)](assets/aliens/heatblast/remodel/Heatblast_Studio_Lighting.mp4)

## Project documentation

- [Watch the earlier skin’s 15-clip Studio preview](assets/aliens/heatblast/animations/Heatblast_Studio.mp4) or [open his animation library](assets/aliens/heatblast/animations/README.md). At checkpoint **68**, select Heatblast, move to run, hold **Shift** to sprint, click to punch and hold **F** to guard. **1–5** and **R** preview the casts and Fire Surf. Punches deal practice damage. The cast effects are visual only.
- [Play XLR8's combat kit](docs/XLR8_COMBAT.md) in Studio checkpoint **67**. Select the third symbol, face Civic Exchange and use **1–4** on the practice targets. Land four punches to knock a target back and briefly stagger it. **R** beside the watch launches Ultra Speed at 224 studs/s. After dealing 500 damage, press **G** or tap **Activate** for a 45-second Ultimate with a 600 studs/s boost.
- [XLR8’s animation library](assets/aliens/xlr8/animations/README.md) contains 17 clips. The current kit uses 16 clips and four additional Ultimate animation layers. See [Passing Strike and all four Ultimate attacks in Studio](assets/aliens/xlr8/animations/XLR8_Ultimate_Studio.mp4), [guard](docs/images/xlr8-guard-in-play.jpg) and the [touch controls](docs/XLR8_COMBAT.md#controls).
- [Selector transformations](docs/TRANSFORMATIONS.md) with server-side rig selection, return to human and watch recharge. Studio checkpoint **57** locks zoom per body and changes field of view with speed. See Way Big at [300 studs](docs/images/way-big-normal-in-play.jpg) and [500 studs](docs/images/way-big-in-play.jpg).

- [Omnitrix selector and combat HUD](docs/OMNITRIX_UI.md#studio-watch-checkpoint) with a two-page preview, [server-checked move cooldowns](docs/NORMAL_FORM_MOVESETS.md#normal-move-cooldowns), [10 HUD controls](assets/ui/combat-hud/), [28 selector parts](assets/ui/selector/) and a rebuild guide.
- [Production plan](docs/PRODUCTION_PLAN.md): game direction, scripting systems, transformations, art pipeline, city content, tools, milestones, and playtest requirements.
- [20-alien roster](docs/ALIEN_ROSTER.md) with power tiers, strengths, build order and proposed unlock stages.
- [Normal-form movesets for all 20 aliens](docs/NORMAL_FORM_MOVESETS.md) with special abilities, unblockables, impact weights, boss roles and PvP counters.
- [Project status](docs/STATUS.md): current milestone, setup progress, and next shared priority.
- [Contributor instructions](AGENTS.md): checks before each task and the PR handoff format.
- [Original production brief (PDF)](docs/reference/Alien_City_Game_Production_Plan.pdf): the unchanged nine-page version 0.1 source, dated 7 December 2026.

## First playable target

Use the existing Meridian Bank block for Heatblast’s first robbery, transformation sequence, NPC combat, and saved reward. Add Four Arms second to verify switching through human form and Omnitrix recharge, then XLR8 third for fast traversal and rescue gameplay. Expand playable encounters after that loop works reliably.

The roster includes **S-tier Lodestar in slot 11** and **Alien X as a late-game unlock**. XLR8’s special is Ultra Speed. Alien X always hovers, uses Space Fold as his teleport special and calls for Celestial Verdict with his fifth move. Gameplay implementation and Studio balance tests are pending.

[Jetray model and rig](assets/aliens/jetray/README.md) · [See the wing spread and fold from front and back](assets/aliens/jetray/Jetray_Rig.gif).

## Current state

All 20 roster aliens have Blender sources and skinned exports. The twenty display rigs are parked in `ServerStorage.ParkedAlienRoster` during the city build. The [Studio lineup record](docs/STUDIO_ROSTER_LINEUP.md) lists their sizes and materials. The current models use their original surfaces without outline shells. [See fresh Blender renders, triangle counts and the Studio performance check](docs/OUTLINE_REMOVAL.md). The earlier gallery images show rig and art milestones. [Compare the revised side profiles](docs/SIDE_PROFILE_REVIEW.md).

| [Heatblast](assets/aliens/heatblast/README.md) | [Four Arms](assets/aliens/four-arms/README.md) | [XLR8](assets/aliens/xlr8/README.md) |
| --- | --- | --- |
| [![Heatblast remodel in Blender](assets/aliens/heatblast/remodel/Heatblast_Remodel_Hero.png)](assets/aliens/heatblast/remodel/README.md) | [![Four Arms](assets/aliens/four-arms/FourArms_Preview.png)](assets/aliens/four-arms/README.md) | [![XLR8](assets/aliens/xlr8/XLR8_Stride.png)](assets/aliens/xlr8/README.md) |

[See the previous skin’s three punches and two-handed guard](assets/aliens/heatblast/animations/Heatblast_Combat.gif) · [Studio controls, editable actions and six source FBXs](assets/aliens/heatblast/animations/README.md).

| [Diamondhead](assets/aliens/diamondhead/README.md) | [Cannonbolt](assets/aliens/cannonbolt/README.md) | [Rath](assets/aliens/rath/README.md) |
| --- | --- | --- |
| [![Diamondhead](assets/aliens/diamondhead/Diamondhead_Preview.png)](assets/aliens/diamondhead/README.md) | [![Cannonbolt](assets/aliens/cannonbolt/Cannonbolt_Preview.png)](assets/aliens/cannonbolt/README.md) | [![Rath](assets/aliens/rath/Rath_Preview.png)](assets/aliens/rath/README.md) |

[**Humungousaur**](assets/aliens/humungousaur/README.md)

<a href="assets/aliens/humungousaur/README.md"><img src="assets/aliens/humungousaur/Humungousaur_Preview.png" width="220" alt="Humungousaur in his standard Alien Force form"></a>

### Alien X

**Ultimate Alien X has been rebuilt from scratch.** Both forms float in a fixed pose with relaxed hands and pointed feet. The previews show the imported rigs gliding over a stationary floor. The normal design follows the lean UAF reference and the ultimate follows the broader OV drawing. Both have a packed galaxy texture.

<a href="assets/aliens/alien-x/AlienX_Forms.png"><img src="assets/aliens/alien-x/AlienX_Forms.png" width="550" alt="Normal and rebuilt ultimate Alien X at matching scale"></a>

| Normal glide | Ultimate glide |
| --- | --- |
| [![Normal Alien X gliding](assets/aliens/alien-x/AlienX_Rig.gif)](assets/aliens/alien-x/AlienX_Rig.gif) | [![Ultimate Alien X gliding](assets/aliens/alien-x/AlienXUltimate_Rig.gif)](assets/aliens/alien-x/AlienXUltimate_Rig.gif) |

[Ultimate turnaround](assets/aliens/alien-x/AlienXUltimate_Turnaround.png) · [Compare the profiles and backs](assets/aliens/alien-x/AlienX_SideBack.png) · [Sources, exports and rig checks](assets/aliens/alien-x/README.md) · [Transformation sound and fixed-hover setup](docs/TRANSFORMATION_PRESENTATION.md).

### Way Big

**Rigged in Blender.** The motion preview shows left and right steps with close-ups of each bending elbow and knee. The rig passed independent 90° bends on all four joints.

<a href="assets/aliens/way-big/WayBig_Rig.gif"><img src="assets/aliens/way-big/WayBig_Rig.gif" width="820" alt="Way Big stepping with close-ups of the moving elbow and knee outlines on both sides"></a>

[Source, skinned GLB and verification](assets/aliens/way-big/README.md) · [Front and profile poses](assets/aliens/way-big/WayBig_Rig.png) · [Likeness comparison](assets/aliens/way-big/WayBig_Revision.png).

[**Swampfire**](assets/aliens/swampfire/README.md)

<a href="assets/aliens/swampfire/README.md"><img src="assets/aliens/swampfire/Swampfire_Preview.png" width="220" alt="Swampfire in his original Alien Force form"></a>

[**Big Chill**](assets/aliens/big-chill/README.md)

<a href="assets/aliens/big-chill/README.md"><img src="assets/aliens/big-chill/BigChill_Preview.png" width="220" alt="Alien Force Big Chill with four spread wings"></a>

### Atomix

**Rigged in Blender.** The forearm canisters stay attached through elbow bends, the fingers curl independently, and the reactor surfaces follow the armor. All six reactor chambers now circulate in Roblox Studio. [Watch the Studio playtest](assets/aliens/atomix/Atomix_Studio_Liquid.mp4).

<a href="assets/aliens/atomix/Atomix_Rig.gif"><img src="assets/aliens/atomix/Atomix_Rig.gif" width="692" alt="Atomix moving his arms, wrists, fingers and knees in front and profile views"></a>

[Blender source, skinned GLB and Studio liquid handoff](assets/aliens/atomix/README.md) · [Model turnaround](assets/aliens/atomix/Atomix_Turnaround.png).

### Feedback

<a href="assets/aliens/feedback/README.md"><img src="assets/aliens/feedback/Feedback_Rig.png" width="520" alt="Feedback in rest and posed views"></a>

[Feedback model and rig](assets/aliens/feedback/README.md) · [See the motion preview](assets/aliens/feedback/Feedback_Rig.gif).

### Gravattack

<a href="assets/aliens/gravattack/README.md"><img src="assets/aliens/gravattack/Gravattack_Rig.png" width="520" alt="Gravattack in rest and posed views"></a>

[Gravattack model and rig](assets/aliens/gravattack/README.md) · [See the motion preview](assets/aliens/gravattack/Gravattack_Rig.gif).

### Clockwork

**Rigged in Blender.** His winding key turns independently, and both hands reach and guard with the armor attached.

<a href="assets/aliens/clockwork/Clockwork_Rig.png"><img src="assets/aliens/clockwork/Clockwork_Rig.png" width="520" alt="Clockwork at rest, reaching, guarding and in profile"></a>

[Source, export and verification](assets/aliens/clockwork/README.md) · [Motion preview](assets/aliens/clockwork/Clockwork_Rig.gif).

[**Echo Echo**](assets/aliens/echo-echo/README.md)

<a href="assets/aliens/echo-echo/README.md"><img src="assets/aliens/echo-echo/EchoEcho_Preview.png" width="220" alt="Echo Echo in his Alien Force suit"></a>

[**Lodestar**](assets/aliens/lodestar/README.md)

<a href="assets/aliens/lodestar/README.md"><img src="assets/aliens/lodestar/Lodestar_Preview.png" width="220" alt="Alien Force Lodestar with a floating metal head and gold pincers"></a>

### Ghostfreak

Ghostfreak’s 47-bone rig controls his cowl, fingers and ten tail segments.

<a href="assets/aliens/ghostfreak/Ghostfreak_Rig.png"><img src="assets/aliens/ghostfreak/Ghostfreak_Rig.png" width="680" alt="Ghostfreak's neutral and reaching poses with his curled tail and shroud outlines"></a>

[Blender source, skinned GLB and Studio handoff](assets/aliens/ghostfreak/README.md).

[Chromastone model and rig](assets/aliens/chromastone/README.md) · [See the reach and recoil from front and back](assets/aliens/chromastone/Chromastone_Rig.gif).

Before starting work, read the status and contributor instructions, fetch recent changes, and check open PRs for overlapping work. Record what changed, verification, blockers, and the next step in each PR; keep unfinished work in draft.
