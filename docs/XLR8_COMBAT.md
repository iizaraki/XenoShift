# XLR8 combat playtest

In XenoShift place **111745467845008**, open Team Create checkpoint **60** or later and press Play. Select XLR8, the third symbol on page one. Face Civic Exchange from spawn. The orange targets take normal hits. The blue target on the right holds guard. Each starts with 120 HP, returns to its mark nine seconds after the last damage, and respawns three seconds after defeat. The four targets exist only during Studio Play.

## Controls and first balance pass

| Input | Action | Result | Cooldown |
| --- | --- | --- | --- |
| 1 | Quick Step | Move 14 studs along the movement input or straight ahead from rest. No damage or meter gain. | 3 s |
| 2 | Passing Strike | Drive forward 24 studs and deal 18 to the first eligible target. | 4 s |
| 3 | Vortex Run | Circle a spot seven studs ahead, damaging targets within ten studs for 12 once and pulling them inward. | 8 s |
| 4 | Redline Rush | After the orange warning, rush 42 studs straight ahead for 32 per target. Bypasses guard. | 11 s |
| 5 | Skid Sweep | Hook 12 studs forward and return ten studs to the right. Deal 24 per target along the curve. Bypasses guard. | 13 s |
| R | Ultra Speed | Steer at 84 studs/s for five seconds with a blue wake. No contact damage. | 14 s from activation |
| Left click | Punch | Hit one target at the animation contact frame. The sequence deals 7, 8, 10 and 7. | Extra 0.38 s after the fourth |
| Hold Shift / F | Sprint / guard | Run at 36, sprint at 56 or guard at 10 studs/s. | Release to end |

Mobile uses the five numbered tiles and separate Sprint, Guard, Punch and Ultra Speed buttons. The practice targets never attack back. The blue dummy takes zero punch damage and 10% of ordinary ability damage, resists the pull and takes full damage from the last two moves. The Ultimate meter earns one percent per point of health actually removed. XLR8's Ultimate form and its separate moves are still pending.

## How to try it

1. Stand 12 studs behind the center target. Use 2 and check that only the first bar drops. Return to spawn and use 4 to hit both targets down the center lane.
2. From spawn, use 3 to pull the first target in. Check that the blue target stays put. Use 5 from its left side to curve through its guard.
3. At close range, click four times with a short pause between punches. Try holding F and pressing a move. Release F to attack again.
4. Use 1 sideways, then use R and steer. Try a wall with 4 and check that XLR8 stops and targets behind the wall keep their HP.

## Integration

[MoveCooldowns](../src/server/MoveCooldowns.server.luau) admits one slot and checks grounded movement before spending the cooldown. [XLR8Actions](../src/server/XLR8Actions.server.luau) supplies the same timestamps to animation and [server combat](../src/server/XLR8Combat.luau). [XLR8Paths](../src/shared/XLR8Paths.luau) contains the path curves, hit radii and guard calculation. The server temporarily takes ownership of the existing humanoid assembly, drives it with horizontal velocity and alignment constraints and checks the travel corridor and floor. After a cast, the original rotation policy and automatic ownership resume.

Tag the top-level NPC model `XenoEnemy` on the server. It must have a living Humanoid, a HumanoidRootPart and a queryable part. A friendly, invulnerable or shielded model, a ForceField or a player character is ineligible. Use boolean attributes `Friendly`, `Invulnerable`, `Shielded`, `Blocking`, `Boss` and `ControlImmune` as applicable. Bosses and control-resistant enemies receive one Stagger point per damaging vortex instead of displacement. No phase interruption is implemented. The practice targets are noncolliding. Encounter rigs should allow the drive-by to pass.

[Client effects](../src/client/XLR8Effects.client.luau) use trails, curved beams, hit sparks and floating damage numbers. The warnings use the same paths as the server. Reduced motion suppresses the ribbons and bursts while preserving warning paths and hit text. The MIT-licensed [emitter helper](../src/shared/VFXEmit.luau) comes from the installed roblox-vfx-animation skill. Effects use Roblox's built-in sparkle texture. No new uploads are required.

## Repeatable checks

- Run `luau tools/tests/XLR8Paths.test.luau` from the repo root. Build the [Rojo manifest](../tools/studio/transformations.project.json) for the runtime scripts.
- In a fresh solo Studio Play session, confirm XLR8 and leave the character still. Run [play-xlr8-combat.luau](../tools/studio/play-xlr8-combat.luau) on Server, then the same file on Client within 90 seconds. The temporary server helper resets only this tester to the test marks. Stop Play afterward.
- Follow up with two clients, a physical phone and encounter NPCs on moving terrain. Verify the lane warnings, motion under latency, target selection, guard and meter ownership.
