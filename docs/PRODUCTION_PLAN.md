# XenoShift production plan

Adapted from the [original Alien City Game Production Plan, version 0.1](reference/Alien_City_Game_Production_Plan.pdf), dated 7 December 2026. The nine sections below follow the PDF's nine pages and preserve its design scope, requirements, proposals, and acceptance checks.

The source used the working label "Alien City" and left the final name open; this repository uses **XenoShift**. Its statements that GitHub setup was deferred are historical: this workspace is now connected to `iizaraki/XenoShift`. Other software and connection notes describe the source session, not a current installation audit. See [STATUS.md](STATUS.md) for live progress and [AGENTS.md](../AGENTS.md) for the working process.

This is a build plan, not a claim that the described features exist. Proposed economy, tools, repository structure, and milestones remain proposals until implemented or explicitly decided.

**Roster decision, 7 December 2026:** the initial planned roster now contains [20 Ben 10 aliens](ALIEN_ROSTER.md), with Heatblast, Four Arms, and XLR8 as the first three to build, in that order, and Alien X as a late-game unlock. The linked roster records power tiers, strengths, abilities, and proposed progression. This subsequent decision resolves the source brief's open first-alien choice; the original PDF is preserved unchanged.

## 1. Game blueprint

XenoShift is a third-person, cooperative city adventure inspired by Ben 10 transformations. Players unlock aliens, respond to crimes, fight enemy NPCs, and rescue civilians. The first playable release focuses on cooperative PvE. Boss encounters and PvP are planned for later.

### Confirmed direction

- **One city map:** buildings, skyscrapers, roads, zebra crossings, alleys, rooftops, and basic street details. Build in sections toward one large map.
- **Unlockable aliens:** each needs a model, rig, animations, abilities, visual effects, and sounds.
- Transformation cinematics cover becoming an alien and reverting to human form. The player spends the Omnitrix recharge in human form before choosing another available alien.
- **Crime response:** cooperation and useful contributions should matter alongside fighting.

### Proposed gameplay loop

Patrol → receive an alert → travel and transform → stop the crime / rescue civilians → earn rewards → unlock aliens.

Suggested progression is hero XP for rank, credits for unlocks, and optional alien mastery. These are proposals, not final economy decisions. Starter aliens should remain useful as the roster grows.

### First playable milestone

Prove the loop with one city block, Heatblast, one robbery, a transformation sequence, NPC combat, and a saved reward. Add Four Arms immediately afterward to test switching through human form, then XLR8 as the third alien for traversal and rescue gameplay. Build toward the 20-alien roster incrementally after the core loop is verified.

Preparing the original brief did not create a game, repository, installation, or connection. Subsequent setup progress is tracked separately in the status document.

## 2. Scripting systems

Use Luau for gameplay. Separate reusable systems from alien-specific settings so adding an alien is mostly content and configuration work.

| System | Required behavior |
| --- | --- |
| Player and camera | Third-person movement, camera collision, zoom limits, per-alien camera height and distance, aiming, interaction, and clean respawn. Keep the view outside the character during normal play. |
| Transformations | Owned-alien checks, human/alien states, switching cooldowns, safe model replacement, health percentage, ability replacement, cinematic timing, and rollback on failure. |
| Combat and abilities | Basic attacks, projectiles, cooldowns, hit detection, damage, knockback, stun, targeting, and enemy defeat. Prevent player attacks from damaging teammates in cooperative PvE. |
| Crime director | Valid locations, incident spawning, objective stages, challenge scaling, joins, completion, failure, abandonment, and cleanup. |
| NPC behavior | Criminal detection, navigation, attacks, fleeing, and recovery when stuck; civilian rescue states and movement to safety. |
| Progression and data | Credits, owned aliens, rank, settings, and optional mastery. Validate purchases, prevent repeated payouts, and handle save failures without silently overwriting data. |
| Presentation and UI | Watch selection, ability bar, health, mission alerts, objective markers, unlock screens, audio, animation timing, and effect cleanup. |

### Multiplayer responsibilities

The **server** validates actions and owns damage, unlocks, rewards, mission state, and transformation approval. The **client** reads controls, presents the camera and UI, and plays responsive audiovisual feedback. Validate client reward amounts and hit claims rather than trusting them.

### Blocking and movesets

A successful block stops all damage from a normal punch. A blockable ability deals 10% of its usual damage through guard. An unblockable move deals its usual damage through guard. For example, a punch, a blockable ability and an unblockable ability that each ordinarily deal 100 damage deal 0, 10 and 100 respectively against a successful block.

A standard alien has five base moves and a separate special ability. [XLR8](XLR8_COMBAT.md) has four base moves. Way Big has three, with no normal punches or guard. The last two numbered moves in each kit bypass guard. Ultimate form has four stronger moves, two of them unblockable, and boosts the special ability.

The Ultimate meter fills as enemies lose health. XLR8 needs 300 HP of actual damage for a 45-second Ultimate. The threshold for the other forms stays at 100 HP. XLR8’s Ultra Speed reaches 224 studs/s normally and 600 studs/s in Ultimate. Both versions run for 15 seconds before a 25-second recharge.

Normal punches are separate from those moves. Each alien that can punch has three punch animations, an alien-specific attack speed and a short recovery after four punches. Most aliens guard with both hands in front and have their own guard animation.

The [normal-form moveset table](NORMAL_FORM_MOVESETS.md) records every kit, its impact weight and counterplay for boss fights and future PvP.

### Per-alien configuration

Use a consistent record for model references, animation IDs, movement settings, [impact weight](NORMAL_FORM_MOVESETS.md#weight-and-impact-damage), camera offset, health rules, abilities, cooldowns, effect references, sounds, and unlock requirements. Keep abilities reusable where possible.

## 3. Transformations and camera

The cinematic must preserve movement, combat, and other players' views. At reveal, play the incoming species’ owner-supplied cue once at the transforming character. Use the green watch flash and readable third-person silhouette in the supplied GALVAN footage as art direction. [Presentation and Studio integration](TRANSFORMATION_PRESENTATION.md).

| Step | Required behavior |
| --- | --- |
| 1. Select | Open the watch UI and choose an owned alien. Reject unavailable choices and repeated requests during a switch. |
| 2. Validate | Check cooldown, current state, and space for the target body. Preload assets and prepare a safe fallback. |
| 3. Stage | Temporarily restrict relevant controls. Save camera state and frame the character without placing the camera through a wall. |
| 4. Transform | Play activation, energy buildup, and a flash or silhouette transition. The server changes the form; all players see world effects. |
| 5. Reveal | Play the target alien's reveal pose, sound, and effects. Apply movement, animation, ability, and camera configuration. |
| 6. Return | Restore third-person camera and controls, then clean up temporary effects. Handle death, respawn, and cancellation at every stage. |

### Supported transitions

- **Human to alien:** watch activation, energy buildup, model change, and alien reveal.
- **Early switch.** The player reverts to their human avatar. The previous alien’s individual cooldown starts immediately and scales with the fraction of its active time used. At 50% charge remaining, it takes half its normal cooldown. The Omnitrix recharge in human form equals the full watch recharge duration multiplied by the fraction of charge used. For example, using 25% of a form with a 90-second full watch recharge gives a 22.5-second wait. While it recharges, every alien is unavailable. Once it is ready, the next eligible alien selected starts at 100% Omnitrix charge and receives its full per-alien time limit. The previous alien also needs its individual cooldown to expire.
- **Full timeout.** Each alien has an active time limit. At expiry, the player returns to human form for the full Omnitrix recharge. The previous alien also has its normal individual cooldown.
- **Timing proposals for playtests.** Try a 10-minute active window for a longer-lasting alien and under one minute for Way Big. A full watch recharge of one to two minutes was proposed. The exact values and whether to randomize the watch duration within that range remain open.
- **Offline cooldowns.** Time spent offline counts toward the Omnitrix recharge and each alien’s individual cooldown. The server saves a separate expiry time for each active timer. When the player rejoins any server, only the remaining time applies. An alien is available once both its own cooldown and the watch recharge have expired, provided it is otherwise eligible.
- **Alien to human:** a short reverse transition restores the player's appearance and normal movement.

### Recommended cinematic rules

Use a longer first-unlock reveal and a short repeat sequence during missions. Make the full cinematic optional after first viewing. Only the transforming player receives the cinematic camera; the server and other players continue playing.

Preserve health percentage when switching. Define brief transition protection and a shared cooldown so switching cannot provide constant invulnerability. Fit the camera to large and small aliens and restore the correct view even after failure.

**Acceptance check:** two players can transform simultaneously; both see the correct forms and effects; each camera returns to its own character; switching preserves health percentage. For a playtest with a 90-second full watch recharge, leave Heatblast after using 50% of his charge. Verify the player becomes human, Heatblast starts half his individual cooldown, and Four Arms becomes selectable after 45 seconds if he is otherwise eligible. Select that alien and verify it starts at 100% Omnitrix charge with its full time limit.

**Rejoin playtest.** Leave with 30 seconds left on the watch and 90 seconds left on Heatblast. Rejoin another server 45 seconds later. The watch should be ready, Four Arms should be selectable if otherwise eligible, and Heatblast should have 45 seconds left. Repeat from the same starting state with 90 seconds offline and verify Heatblast is ready on return.

## 4. Alien art and animation

### Visual direction

Use a **slightly realistic** style across the city, characters, effects and HUD. Keep familiar silhouettes easy to recognize at gameplay distance. Ground the city with believable proportions, material changes and light that responds to the time of day.

Use square move cards and alien buttons with small corner radii. Arrange the buttons around the circular watch dial. Keep meter ends nearly square. Use graphite panels, a shallow bevel, a satin metal edge and a recessed glass display. Keep Bangers for prominent labels and numbers.

Use one control palette across all 20 forms. Keep the watch charge, move lights, guard-bypass marks, selection feedback and mobile activation accents green. Maintain the same white lettering, dark keys and green hover and press feedback across forms. **Only the ultimate meter, its tip lighting and its edge glow use the active alien’s color.** Give both meters a single 1 px border at design size. Avoid heavy comic outlines, halftone dots, bright chrome and constant flashing.

Show a brief light sweep on a confirmed hit and a restrained pulse when full. Keep the watch meter free of text and timers. At full charge show **Press G to activate** on PC and a separate **Activate** button on mobile. Check legibility in sunlight and at night on PC and both landscape phone orientations.

### Gameplay assets

Each alien needs a complete, tested gameplay package.

### Modeling and rigging

Use the series design for an Ultimate form where one exists. When the series has no Ultimate design for an alien, create a visibly enhanced XenoShift version. Changes to the silhouette or rig belong in Blender. Auras, trails and other gameplay effects belong in Studio. Way Big stands 300 studs tall normally and 500 studs tall in Ultimate. Both forms use the existing rig.

Prepare front/side reference drawings, a clear silhouette, finished mesh, UV layout, textures/materials, and a rig with clean skin weights. Include named effect attachments, a root, and suitable collision/hitbox shapes. Reuse a common rig where practical; unusual bodies may need custom rigs and dedicated animations.

| Animation set | Clips to prepare |
| --- | --- |
| Movement | All grounded aliens run when moving. Skip walk cycles. Use a separate sprint where needed, plus idle, jump, fall, landing and turning. Hover and flight forms retain their glide, including Alien X’s fixed pose. |
| Combat | Three basic punch variants for aliens that punch, an alien-specific guard for forms that block, ability windup/action/recovery, hit reaction, stun and defeat. |
| Transformation | Human watch activation, alien switching pose, target reveal, and return to human. |
| Mission interaction | Rescue, carrying, lifting, or interaction when required by the alien's gameplay. |
| Special movement | Flight, hover, boost, or speed start/stop only for aliens that use them. |

### VFX and sound

Prepare transformation glow/particles, attack trails, projectiles, impacts, ability charge cues, movement effects, and enemy attack warnings. Match these with transformation, ability, impact, movement, and UI sounds. Give each alien recognizable colors and shapes.

Build gameplay effects in Roblox with appropriate particles, trails, beams, meshes, lights, and scripts. Blender-rendered effects do not automatically become interactive Roblox effects. Use animation timing markers to align strikes, sounds, and bursts.

### Asset handoff and readiness

Keep editable Blender files, exported meshes/rigs, textures, animation sources, thumbnails, and an asset record. Record creator/source, allowed use, Roblox asset IDs, owner/group, version, and intended rig.

**Definition of ready:** imported into Studio; correctly scaled; animations tested; feet and joints behave properly; attacks align; camera framing works; effects remain readable with multiple players.

## 5. City, crimes, and interface

Start with a finished district that supports missions and alien movement, then grow toward the larger city.

### Environment production

Use about 100 studs as the typical building height. Normal and Ultimate Way Big stand about three and five times that height. Compare rooflines and street sightlines against the [normal-form Studio lineup](STUDIO_ROSTER_LINEUP.md).

Create a modular kit of roads, intersections, zebra crossings, pavements, building shells, roof pieces, alley details, streetlights, signs, benches, and bins. Add headquarters/spawn, mission storefronts, rescue points, and navigable NPC routes; add a bank interior later. Most buildings can remain exterior-only.

Include lighting, ambient audio, collision checks, boundaries, fall recovery, and visibility across streets. Test doorways and alleys with the largest initial alien. Add distance-based detail and streaming as needed after measuring performance.

| Crime / order | Content and logic |
| --- | --- |
| Store robbery - first | Small shop, criminals, stolen-object prop, objective marker, combat/rescue completion, shared reward, and reset. |
| Civilian rescue - next | Trapped civilian, debris or rooftop location, rescue interaction, safe destination, and credit for helping. |
| Car chase - later | Getaway vehicle, road routes, driving AI, pursuit indicators, stopping rules, escape/failure conditions, and stuck recovery. |
| Bank robbery - later | Interior, enemy groups, hostages, multiple objective stages, escape prevention, and contribution tracking. |

### UI and player guidance

The third-person HUD needs health, abilities and cooldowns, watch/alien selection, crime alerts, distance markers, objectives, credits, and reward results. Show the remaining Omnitrix charge and the separate Ultimate meter so players can read their transformation time and Ultimate progress independently. Include locked-alien previews, requirements, settings, and a short first-play tutorial.

Explain unavailable actions: alien locked, cooldown active, blocked space, or mission unavailable. Keep important information readable on small screens and provide suitable buttons and bindings for the chosen input devices.

### Cooperation

Let players join nearby incidents naturally. Count rescues, objective work, and combat toward rewards rather than only the final hit. Basic incidents should be solo-friendly; scale larger ones to participants. Cap active incidents and remove abandoned NPCs and props.

## 6. Software and Codex connections

The source plan proposes the following toolset. An installed app, an exposed Codex tool, and a tested live connection are different states. Historical observations below are preserved from the PDF and have not been re-audited for this documentation import, except for GitHub access.

| Tool / priority | Planned use | Source observation / current distinction |
| --- | --- | --- |
| Roblox Studio - essential | Build map/UI, script gameplay, import assets, playtest, publish; built-in animation tools suffice initially. [1, 2] | Studio tools were exposed in the source chat; a live Studio session was not tested for the brief. |
| Blender - core art tool | Alien meshes, rigs, UVs, props, animation sources, and compatible exports to Studio. [1, 3] | No Blender tool was exposed in the source chat and its directory search found no matching plugin. Plan file exports and Blender Python scripts in an installed setup. This does not establish current availability. |
| Git and GitHub - repository workflow | Version scripts/docs, track tasks and releases, and use LFS selectively for large binaries. [5] | Deferred in the PDF; now connected with read/push access verified for the current sign-in. |
| Rojo - recommended for code | Map local source files to Roblox objects and sync code into Studio. [4] | Codex edits local files; Rojo carries mapped changes into Studio. Define synced-folder ownership. No project configuration has been added yet. |
| Figma and Framewisp | Watch selector, HUD, unlock screens, icons and layouts. | [Selector file and Studio handoff](OMNITRIX_UI.md). Keep controls separately editable. |
| VS Code - optional editor | Edit the same source files; add Luau language support and formatting as needed. [4] | A separate editor connection is unnecessary for file-based collaboration. |
| Krita and Audacity - optional asset tools | Textures/icons and sound trimming/editing, respectively. [6, 7] | Use exported images/audio in the pipeline; direct app control is not needed for the proposed workflow. |

The plan starts with Studio, Blender, and a local project folder, then adds Git/GitHub and Rojo for repository work, and Figma when UI work begins. Extra animation plugins and paid art tools are not required for the first prototype. Its connection observations were dated 7 December 2026, not an installation audit; more integrations may exist in the [plugin directory](https://chatgpt.com/plugins).

## 7. Repository maintenance

### Proposed layout

These are planned locations, not directories or build tooling already implemented.

| Path | Purpose |
| --- | --- |
| `src/client/` | Third-person camera, controls, watch UI, local effects, and cinematics. |
| `src/server/` | Transformation approval, crimes, NPCs, combat validation, rewards, and saving. |
| `src/shared/` | Alien definitions, ability settings, common types, and shared utilities. |
| `assets/` | Editable art sources and selected exports; use LFS for appropriate large binaries. |
| `studio/` | Saved place/model checkpoints and separately preserved Studio-authored content. |
| `docs/` | Game design, asset register, setup instructions, decisions, and playtest notes. |
| `tests/` | Meaningful reward-rule, transformation-state, and other critical logic checks. |
| README and project configuration | Dependency installation, sync, opening the place, checks, and repeatable playtesting. |

### Maintenance and source ownership

Use focused branches and readable commits. Keep a task backlog, update setup instructions when dependencies change, describe changes and checks, record known issues, and tag useful milestones. Once gameplay exists, keep `main` playable. Add automated formatting and suitable code checks when the project structure exists. Follow the handoff requirements in [AGENTS.md](../AGENTS.md).

Repository files should be the source of truth for Rojo-managed scripts. Studio-authored map/art content needs deliberate saved checkpoints or exports: a Studio edit is not automatically saved into Git. Rojo has live-sync limits for some content and properties. [4]

Keep an asset register linking editable sources to published Roblox IDs. GitHub stores source and history; asset upload and publishing the playable experience remain separate Roblox steps. Avoid conflicting edits to the same binary art file and use LFS selectively. [5]

The PDF's setup checklist was to verify account access, choose a repository name and visibility, then establish the project and first commit. The repository is active. Gameplay integration and a reproducible Studio setup remain pending. See [STATUS.md](STATUS.md).

## 8. Build order and quality gates

Complete a playable loop before expanding the roster or filling the entire city. These are milestones, not time estimates.

| Milestone | Deliverable | Ready when |
| --- | --- | --- |
| 1. Foundation | Third-person movement, simple blockout, source structure, and placeholder character. | Camera works near walls and the playtest is repeatable from documented setup. |
| 2. One alien | Heatblast: finished rig, core movement/attacks, human transformation, camera configuration, basic effects. | Transformation returns control reliably and all peers see the correct form. |
| 3. One crime | Robbery, enemy AI, clear objective, shared reward, and persistence. | One or several players can complete it; rewards occur once and survive rejoining. |
| 4. Switching through human form | Four Arms as the second alien, early reversion, watch recharge, per-alien cooldown, and unlock path. | Health percentage is preserved; invalid space and interruptions are handled. |
| 5. Small alpha | XLR8 as the third alien, rescue incident, stronger UI/audio/VFX, and finished district. | Core loops feel varied and intended devices handle a busy incident. |
| 6. City expansion | More districts, bank robbery, vehicle pursuits, and additional aliens. | New content reuses proven systems and passes the same checks. |

### Required playtests

- Two or more clients, simultaneous transformations, and death during cutscenes.
- Late joins, disconnections, blocked alien spawns, and stuck enemies.
- Duplicate requests, save failures, and repeated mission completion.
- Controls and UI on every supported device.
- Busy scenes measured before final NPC, effect, and map-detail budgets are set.

### Decisions before full production

- Tune the documented starter kits in Studio, beginning with Heatblast’s guard interactions in the one-block robbery.
- Minimum device specifications and server size. PC and landscape mobile are the initial UI targets.
- Per-alien time limits and full cooldowns, the full Omnitrix recharge duration, and transition protection.
- Exact unlock economy and which crimes can be completed solo.

These decisions substantially affect art and scripting effort. After the shared repository setup is verified, build the movement plus transformation prototype with Heatblast. Keep the larger city and remaining roster in the backlog until that feels good to play; Alien X remains a late-game unlock.

## 9. Source workflow references

The following URLs were embedded in the PDF and are retained for traceability. The source describes them as official references checked when preparing version 0.1; this import did not revalidate their current contents. Game mechanics, layout, and milestones are project proposals.

1. [Roblox: Importer](https://create.roblox.com/docs/studio/importer) - asset handoff including mesh, rigging, and animation data; [Work with third-party software](https://create.roblox.com/docs/art/overview-dcc) - external art tools, formats, and Blender-to-Studio workflow.
2. [Roblox: Animation Editor](https://create.roblox.com/docs/animation/editor) - authoring and previewing rig animations.
3. [Blender: Animation & Rigging](https://www.blender.org/features/animation/) - animation and rigging capabilities.
4. [Rojo: Introduction](https://rojo.space/docs/v7/) - file-based development, editors, and version control; [Sync Details](https://rojo.space/docs/v7/sync-details/) - mappings and live-sync limitations.
5. [GitHub: Git Large File Storage](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage) - large-file references and repository storage.
6. [Krita](https://krita.org/en/) - painting and illustration for source artwork, textures, and icons.
7. [Audacity](https://www.audacityteam.org/) - audio editing and import/export.

The source's integration evidence was limited to tools exposed in its chat and a Blender plugin-directory search. Its lack of a Blender result did not prove that no integration existed elsewhere. GitHub was explicitly deferred during that source session; current repository progress supersedes that historical note.
