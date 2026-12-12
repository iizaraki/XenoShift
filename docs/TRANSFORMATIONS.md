# Selector transformations

[PR #39](https://github.com/iizaraki/XenoShift/pull/39) put the selector and move HUD on main. Studio checkpoint **49** in XenoShift place **111745467845008** contains that preview. Checkpoint **57** saves the installed transformation scripts without publishing the game. No new rig or audio uploads are required to test the built-in cue.

## Player controls

Open the watch and choose a symbol. **Select**, Enter or the center dial requests a server transformation. Highlighting a slot or closing the selector leaves the current form alone. The move row appears after the server assigns a form.

- Select the active form and press **Revert** to return to the original avatar.
- Choose another available form to switch through human form. The watch refills for a fraction of 90 seconds proportional to the charge used. The server checks the queued form again before revealing it. Choose that form again and press **Cancel** to clear the queue.
- A restricted choice, missing template, blocked space or active move leaves the current form in place. The watch shows a brief message. Move into an open area for large forms.
- Heatblast, Four Arms and XLR8 start unlocked. Slots 4–20 use provisional levels 8, 11, 14, 18, 22, 26, 30, 35, 40, 45, 50, 55, 60, 68, 75, 85, 100 in roster order. Set the server-owned player attribute `Level` to advance, or grant `UnlockedAlienN` for one slot. The selector and server use the same HudKits thresholds. The server checks every request. XP awards and saving levels remain open.
- To test the full roster in Studio, run `game.Players:GetPlayers()[1]:SetAttribute("Level", 100)` on the **Play server** before the client test. This lasts for the current Play session.

## Movement and reveal

Provisional normal speeds in studs per second come from [TransformationRules](../src/server/TransformationRules.luau). Ultimate Way Big uses 80. Reverting restores the original humanoid speed.

| Form | Speed | Form | Speed |
| --- | ---: | --- | ---: |
| Heatblast | 23 | Lodestar | 24 |
| Four Arms | 20 | Ghostfreak | 25 |
| XLR8 | 36 | Jetray | 32 |
| Diamondhead | 21 | Chromastone | 23 |
| Cannonbolt | 24 | Feedback | 26 |
| Rath | 28 | Gravattack | 19 |
| Humungousaur | 22 | Clockwork | 18 |
| Swampfire | 22 | Way Big | 60 |
| Big Chill | 26 | Atomix | 24 |
| Echo Echo | 23 | Alien X | 30 |

### XLR8 speed and Ultimate

| Form | Run | Sprint | Ultra Speed |
| --- | ---: | ---: | ---: |
| Normal | 36 | 56 | 224 |
| Ultimate | 48 | 74 | 600 |

Press **R** or tap **Ultra Speed** to launch forward. Steer during the 15-second boost. The 25-second recharge starts when the boost ends. Speeds above are in studs per second.

Deal 500 points of actual damage as XLR8 to fill the lower meter. After the current move ends, press **G** or tap **Activate**. For 45 seconds the mounted rig carries an electric aura and the four attacks become Arc Relay, Ion Cyclone, Thunder Run and Volt Break. Each adds its own joint motion over the [existing clips](../assets/aliens/xlr8/animations/README.md#playback). Slot cooldowns carry over. The watch keeps draining independently. See the [XLR8 combat playtest](XLR8_COMBAT.md) for the practice lane and timing checks.

### Reveal

A client-only anchored copy grows or shrinks around the feet while the server-controlled mount stays intact. The camera follows the visible size over 0.42 seconds for ordinary forms and 1.35 seconds for giants. Nearby players see the green pulse and server body swap. Reduced motion skips the local growth and light effects. A temporary built-in electronic ping plays unless the template provides a reveal sound ID.

## Camera and Play checks

The human camera locks at 12 studs. Each form locks at the larger of 12 studs and 1.6 times its height including hover clearance. The player can orbit. Walls can still push the camera closer temporarily. Speed changes the vertical field of view from 70° at rest to 86° at 72 studs per second. During Ultra Speed the lens opens further to 98° at 224 studs per second and 106° at 600 in Ultimate. XLR8 keeps the same 12-stud zoom lock throughout. The effect uses horizontal velocity, eases out when braking and respects reduced motion.

Way Big’s parked 70-stud template stays intact. The server scales a fresh clone to [300 studs](images/way-big-normal-in-play.jpg) and checks an open vertical lane and the upper body. With full charge, G or the mobile activation button scales him to 500 studs for the remaining watch time. A blocked upgrade preserves the original body and charge. This tests size only. New Ultimate attacks, giant collision and damage resolution remain open. The lower body can overlap scenery and distant blocks may still be streaming when the camera pulls back.

![500-stud Ultimate Way Big above the city](images/way-big-in-play.jpg)

For a Play-only test, select Way Big at Civic Commons, wait for the reveal, then run `game.Players:GetPlayers()[1]:SetAttribute("UltimateCharge", 1)` on the Play server. Press G in open space. Check 480 then 800 studs in the local zoom limits and verify charge is spent only on success. No test charge is granted in the saved place.

Run [play-transformations.luau](../tools/studio/play-transformations.luau) on the Play client at a clear spawn with a full watch and test level 100. It confirms the 20 choices through the HUD event, checks the connected assemblies, hidden avatar and fixed zoom, then reverts. In the first Play session Heatblast and Four Arms passed watch clicks, Way Big timed out after 45 seconds and the original avatar and 12-stud camera returned. The original place also logged an asset type mismatch for 203785492.

## Install in the existing place

Keep the existing `StarterGui.CombatHUD`, imported meshes and city scripts. Use the service names below when updating the scripts through Studio MCP in Edit mode. Update existing instances in place and avoid duplicates. The [Rojo build manifest](../tools/studio/transformations.project.json) also builds a folder containing the same nineteen sources for inspection. It contains no city or imported meshes.

| Location | Instance class | Names |
| --- | --- | --- |
| ReplicatedStorage | ModuleScript | HudKits, SelectorController, XLR8Clips, XLR8Paths, VFXEmit |
| ServerScriptService | ModuleScript | HudCharge, TransformationRules, RosterVisual, TransformationAudio, XLR8Combat |
| ServerScriptService | Script | MoveCooldowns, Transformations, XLR8Actions, XLR8Practice |
| StarterPlayer → StarterPlayerScripts | LocalScript | CombatHud, TransformationEffects, XLR8Motion, XLR8Input, XLR8Effects |

Run [verify-transformations.luau](../tools/studio/verify-transformations.luau) in Edit mode. It checks the parked models without adding bodies to the city. Inspect each printed height against the [lineup](STUDIO_ROSTER_LINEUP.md). An ambiguous model needs its integer `RosterIndex` set. The visual normally infers its forward direction from paired bones. A template can specify `FacingYaw` in degrees for the original model’s facing direction if needed. Supply the owner’s numeric audio ID as a string on each template’s `RevealSoundId` attribute when available.

## How it works

[Transformations](../src/server/Transformations.server.luau) creates a single TransformInput event. The client sends only the requested name and the form it saw at confirmation. The server verifies the expected form, rate limit, availability, action window, living character and clearance. The server alone changes ActiveAlien, watch charge and the move kit. [MoveCooldowns](../src/server/MoveCooldowns.server.luau) rejects human and mismatched move requests.

[RosterVisual](../src/server/RosterVisual.luau) clones the parked rig and measures visible mesh bounds. It keeps the imported bones and motors, attaches each connected assembly to the player's movement root and hides the original appearance while retaining health and controls. Returning to human restores the saved properties. [TransformationEffects](../src/client/TransformationEffects.client.luau) adjusts local framing and shows nearby players a short green reveal. The hover forms have fixed visual clearance. Animation for forms beyond XLR8, flight, giant-scale movement collision, combat for the other forms and full cinematics remain separate work. The existing humanoid still provides movement and physical collision.

[TransformationRules](../src/server/TransformationRules.luau) holds provisional form durations, independent reuse times and hover offsets. Timers use server time and survive death within the session. Offline persistence and cross-server recovery are pending. Run `luau tools/tests/TransformationRules.test.luau` to verify the clock math.

## Studio acceptance

1. In Play, confirm Heatblast from the watch. Check the visible body, facing, textures, feet, movement, camera, health and the move row. Confirm the original appearance returns on Revert. Cancel a different selection and check nothing changes.
2. Try both pages and all 20 forms. Check XLR8 and Four Arms in motion, the Alien X hover and footsteps, Atomix’s six reactor tags, and Way Big’s headroom outdoors and under a roof. Verify no parked template moves.
3. With two clients, confirm both see the same transformation while only one camera reframes. Check that a stale confirmation cannot revert a newer form. Die mid-switch, respawn five times and check for orphaned bodies or duplicate handlers.
4. Verify proportional recharge, pending cancellation, automatic timeout and the owner-supplied reveal sound when available. Test touch in both landscape orientations. Record the new Team Create checkpoint before merging.
