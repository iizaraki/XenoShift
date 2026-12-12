# XLR8 combat playtest

Open XenoShift place **111745467845008**, Team Create checkpoint **62**. Press Play and select XLR8, the third symbol on page one. Face Civic Exchange from spawn. Press **3** to hit the two orange targets in the center lane. Wait until the rush ends, then press **G** or tap **Activate** when the lower meter is full.

## Controls

The four numbered slots share cooldowns with their Ultimate versions. Each clock starts when the server accepts a cast. One attack runs at a time. The damage columns show the total for a single unguarded target hit on every pass, before capping damage to remaining health.

| Key | Normal | Ultimate | Duration | Cooldown | Damage | Ultimate damage |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| 1 | Passing Strike | Arc Relay | 3.6 s | 10 s | 68 | 102 |
| 2 | Vortex Run | Ion Cyclone | 6 s | 16 s | 66 | 99 |
| 3 | Redline Rush | Thunder Run | 4 s | 14 s | 76 | 114 |
| 4 | Skid Sweep | Volt Break | 4.5 s | 13 s | 62 | 93 |

- **Passing Strike** favors a nearby visible enemy ahead within 28 studs, or 38 during Ultimate. The three passes deal 16, 20 and 32 damage, then leave XLR8 facing the mark from four studs away. The route can follow a sidestep of up to ten studs. If no target qualifies, XLR8 crosses a point 17 studs ahead. Only actual contacts deal damage.
- **Vortex Run** makes four laps around a point six studs ahead. The radius grows from six to 20 studs in clear space. The server checks for obstacles and shrinks the outer lap when necessary. Enemies inside the vortex take up to one hit per lap. Guard resists the pull.
- **Redline Rush** shows a lane warning for 0.65 seconds, crosses 54 studs, doubles back and surges forward again. It bypasses guard.
- **Skid Sweep** passes right, left and right around a tight loop and returns to the starting point. The amber path warns of each guard bypass.
- **Click** for a three-animation punch sequence with recovery after the fourth punch. Hold **F** to guard or **Shift** to sprint. Touch has separate Punch, Guard and Sprint buttons. Quick Step is archived and slot 5 is disabled for XLR8.

### Ultra Speed

Press **R** or tap **Ultra Speed** on the ground. The initial launch travels up to 33 studs in the facing direction, then steering returns. Run speed rises to 112 studs per second. The 15 seconds include the launch. The green strip drains while active, then a dark mask clears over the next 25 seconds. The next launch is available 40 seconds after the first. Other moves remain available after the 0.4-second launch.

### Ultimate

Each point of actual health removed adds 1% to the meter. Misses, overkill and blocked punches add nothing. The blue target guards and takes 10% damage from attacks 1–2 and full damage from 3–4. The four practice targets have 120 HP each. They reset nine seconds after taking damage or respawn three seconds after defeat. They do not fight back.

At full charge, press **G** or tap **Activate** after the current action. The meter counts down for 30 seconds. The mounted rig gains an electrical aura. Damage increases by 50%, attack radii grow by 1.5 studs, run and sprint speeds rise from 36 and 56 to 48 and 74, and Ultra Speed reaches 150 with a 44-stud launch. The watch keeps draining and the special stays on its existing cooldown. The server blocks further charge gain until Ultimate ends. Leaving XLR8 or dying clears the effect.

## Implementation

[MoveCooldowns](../src/server/MoveCooldowns.server.luau) admits a grounded move and records its deadline. [XLR8Actions](../src/server/XLR8Actions.server.luau) and [XLR8Motion](../src/client/XLR8Motion.client.luau) share a server timeline. [XLR8Combat](../src/server/XLR8Combat.luau) temporarily takes movement ownership. [XLR8Paths](../src/shared/XLR8Paths.luau) defines the routes for both the movement controller and warnings. A blocked path releases control after braking and retains the spent cooldown.

Tag the top-level NPC model `XenoEnemy` on the server. It must have a living Humanoid, a HumanoidRootPart and a queryable part. A friendly, invulnerable or shielded model, a ForceField or a player character is ineligible. Use boolean attributes `Friendly`, `Invulnerable`, `Shielded`, `Blocking`, `Boss` and `ControlImmune` as applicable. Bosses and control-resistant enemies receive one Stagger point per damaging vortex instead of displacement. No phase interruption is implemented. The practice targets are noncolliding. Encounter rigs should allow the drive-by to pass.

[Client effects](../src/client/XLR8Effects.client.luau) use expanding shock rings, electric arcs, wake trails, hit sparks and floating damage numbers. The warnings use the same paths as the server. Reduced motion suppresses the ribbons and bursts while preserving warning paths and hit text. The MIT-licensed [emitter helper](../src/shared/VFXEmit.luau) comes from the installed roblox-vfx-animation skill. Effects use Roblox's built-in sparkle texture. No new uploads are required.

## Repeatable checks

- Run `luau tools/tests/XLR8Paths.test.luau` from the repo root. Build the [Rojo manifest](../tools/studio/transformations.project.json) for the runtime scripts.
- In a fresh solo Studio Play session, confirm XLR8 and leave the character still. Run [play-xlr8-combat.luau](../tools/studio/play-xlr8-combat.luau) on Server, then the same file on Client within 90 seconds. The test takes about 70 seconds. The temporary helper resets the tester and practice targets between casts. Stop Play afterward.
- In a separate session, use [play-xlr8.luau](../tools/studio/play-xlr8.luau) on a clear, level platform to check the 16 active clips, recovery and field of view.
- Checkpoint 62 passed both solo scripts. The plaza orbit reached a 15.8-stud radius without hitting a lantern. A wall interrupted Passing Strike without damaging the enemy behind it. A five-stud sidestep still let the combo land. A resistant boss gained one stagger point. Simulated Galaxy A06 touch controls activated Ultimate and Ultra Speed. Death during a boosted attack cleared the drive, HUD and effects.
- MCP captured the HUD over a dark viewport. Verify the visual contrast of the rings and arcs in the city, then test motion and hits with two players and on a physical phone.
