# Selector transformations

[PR #39](https://github.com/iizaraki/XenoShift/pull/39) put the selector and move HUD on main. Studio checkpoint **49** in XenoShift place **111745467845008** contains that preview. The transformation scripts on this branch are pending Studio installation and verification. No new rig or audio uploads are required to test the silent reveal.

## Player controls

Open the watch and choose a symbol. **Select**, Enter or the center dial requests a server transformation. Highlighting a slot or closing the selector leaves the current form alone. The move row appears after the server assigns a form.

- Select the active form and press **Revert** to return to the original avatar.
- Choose another available form to switch through human form. The watch refills for a fraction of 90 seconds proportional to the charge used. The server checks the queued form again before revealing it. Choose that form again and press **Cancel** to clear the queue.
- A restricted choice, missing template, blocked space or active move leaves the current form in place. The watch shows a brief message. Move into an open area for large forms.
- All 20 normal forms are available for local Studio testing. Outside Studio, Heatblast is the provisional starter. For other forms, server progression must grant the boolean player attribute `UnlockedAlienN`, with N equal to the roster index. This branch does not award or persist unlocks.

## Install in the existing place

Keep the existing `StarterGui.CombatHUD`, imported meshes and city scripts. Use the service names below when updating the scripts through Studio MCP in Edit mode. Update existing instances in place and avoid duplicates. The [Rojo build manifest](../tools/studio/transformations.project.json) also builds a folder containing the same ten sources for inspection. It contains no city or imported meshes.

| Location | Instance class | Names |
| --- | --- | --- |
| ReplicatedStorage | ModuleScript | HudKits, SelectorController |
| ServerScriptService | ModuleScript | HudCharge, TransformationRules, RosterVisual, TransformationAudio |
| ServerScriptService | Script | MoveCooldowns, Transformations |
| StarterPlayer → StarterPlayerScripts | LocalScript | CombatHud, TransformationEffects |

Run [verify-transformations.luau](../tools/studio/verify-transformations.luau) in Edit mode. It checks the parked models without adding bodies to the city. Inspect each printed height against the [lineup](STUDIO_ROSTER_LINEUP.md). An ambiguous model needs its integer `RosterIndex` set. The visual normally infers its forward direction from paired bones. A template can specify `FacingYaw` in degrees for the original model’s facing direction if needed. Supply the owner’s numeric audio ID as a string on each template’s `RevealSoundId` attribute when available.

## How it works

[Transformations](../src/server/Transformations.server.luau) creates a single TransformInput event. The client sends only the requested name and the form it saw at confirmation. The server verifies the expected form, rate limit, availability, action window, living character and clearance. The server alone changes ActiveAlien, watch charge and the move kit. [MoveCooldowns](../src/server/MoveCooldowns.server.luau) rejects human and mismatched move requests.

[RosterVisual](../src/server/RosterVisual.luau) clones the parked rig and measures visible mesh bounds. It keeps the imported bones and motors, attaches each connected assembly to the player's movement root and hides the original appearance while retaining health and controls. Returning to human restores the saved properties. [TransformationEffects](../src/client/TransformationEffects.client.luau) adjusts local framing and shows nearby players a short green reveal. The hover forms have fixed visual clearance. Animations, flight, giant-scale movement collision, combat hitboxes and full cinematics remain separate work. The existing humanoid still provides movement and physical collision.

[TransformationRules](../src/server/TransformationRules.luau) holds provisional form durations, independent reuse times and hover offsets. Timers use server time and survive death within the session. Offline persistence and cross-server recovery are pending. Run `luau tools/tests/TransformationRules.test.luau` to verify the clock math.

## Studio acceptance

1. In Play, confirm Heatblast from the watch. Check the visible body, facing, textures, feet, movement, camera, health and the move row. Confirm the original appearance returns on Revert. Cancel a different selection and check nothing changes.
2. Try both pages and all 20 forms. Check XLR8 and Four Arms in motion, the Alien X hover and footsteps, Atomix’s six reactor tags, and Way Big’s headroom outdoors and under a roof. Verify no parked template moves.
3. With two clients, confirm both see the same transformation while only one camera reframes. Check that a stale confirmation cannot revert a newer form. Die mid-switch, respawn five times and check for orphaned bodies or duplicate handlers.
4. Verify proportional recharge, pending cancellation, automatic timeout and the owner-supplied reveal sound when available. Test touch in both landscape orientations. Record the new Team Create checkpoint before merging.
