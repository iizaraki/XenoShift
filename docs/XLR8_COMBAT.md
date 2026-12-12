# XLR8 combat playtest

Open XenoShift place **111745467845008**, Team Create checkpoint **67**. Press Play and select XLR8, the third symbol on page one. Face Civic Exchange from spawn. Try **3** down the center lane. If both orange targets take all 18 hits, that earns 180 of the 500 damage needed for Ultimate. Use **1**, **4** and **2** to finish charging, returning to the spawn mark to line up targets as needed. Press **G** or tap **Activate** when the lower meter is full and the current attack has ended.

[Watch Passing Strike and all four Ultimate attacks](../assets/aliens/xlr8/animations/XLR8_Ultimate_Studio.mp4). This silent Studio recording uses the practice targets. The test setup fills the meter and resets the marks between attacks. The preview cuts the idle wait before activation and preserves the action speeds.

## Controls

The four numbered slots share cooldowns with their Ultimate versions. Each clock starts when the server accepts a cast. One attack runs at a time. The damage columns show the total for a single unguarded target hit on every pass, before capping damage to remaining health.

| Key | Normal | Ultimate | Duration | Cooldown | Passes, normal / Ultimate | Damage, normal / Ultimate |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| 1 | Passing Strike | Arc Relay | 2.88 s | 10 s | 11 / 13 | 72 / 108 |
| 2 | Vortex Run | Ion Cyclone | 4.8 s | 16 s | 12 / 16 | 72 / 108 |
| 3 | Redline Rush | Thunder Run | 3.2 s | 14 s | 18 / 18 | 90 / 135 |
| 4 | Skid Sweep | Volt Break | 3.6 s | 13 s | 9 / 11 | 72 / 108 |

- **Passing Strike** favors a nearby visible enemy ahead within 28 studs, or 38 during Ultimate. XLR8 cuts across the target every 0.253 seconds in normal form and every 0.214 seconds in Ultimate. A heavier final hit leaves him facing the mark from four studs away. The route can follow a sidestep of up to ten studs. If no target qualifies, XLR8 crosses a point 17 studs ahead. Only actual contacts deal damage.
- **Vortex Run** makes 12 laps normally and 16 during Ultimate around a point six studs ahead. The radius grows from six to 20 studs in clear space. The server checks for obstacles and shrinks the outer lap when necessary. Enemies inside the vortex take up to one hit per lap. Guard resists the pull.
- **Redline Rush** shows an amber warning for 0.288 seconds, then covers the 54-stud lane 18 times in 2.784 seconds. Each three-leg combo starts where the last one finished. Six combos cover 972 studs and return XLR8 to his starting point. Both forms bypass guard.
- **Skid Sweep** carves nine alternating hooks in normal form or 11 in Ultimate. The amber warning stays visible across all the guard-bypassing passes.
- **Click** for a three-animation punch sequence with recovery after the fourth punch. Hold **F** to guard or **Shift** to sprint. Touch has separate Punch, Guard and Sprint buttons. Quick Step is archived and slot 5 is disabled for XLR8.

### Fourth punch

Land four punches with at most 1.3 seconds between swings. A miss, a guarded hit, raising your guard, using a move or changing forms breaks the streak. The fourth hit adds no extra damage. It pushes an eligible target back and gives it a half-second ragdoll. The fourth swing still has a recovery window even on a miss.

The server checks walls, slopes, edges, guard and immunity. Bosses and control-immune targets keep their position. The anchored Studio dummies slide two studs and tumble around their fixed landing point. Mobile NPCs receive up to 11 studs/s of horizontal impulse. Their enabled body motors temporarily yield to ball sockets while the root stays attached. Player targets remain excluded until PvP is enabled.

### Ultra Speed

The desktop special sits beside the watch, separate from the four numbered moves below. Press **R** or tap **Ultra Speed** on the ground. The initial launch travels up to 66 studs in the facing direction, then steering returns. Run speed rises to 224 studs per second. The 15 seconds include the launch. The green strip drains while active, then a dark mask clears over the next 25 seconds. The next launch is available 40 seconds after the first. Other moves remain available after the 0.4-second launch.

The camera stays locked at 12 studs. Actual movement widens the vertical field of view from 70° at rest to 98° at full speed and 106° during the Ultimate boost. Braking narrows the view. Reduced Motion keeps the camera at 70°. The steering controller checks ahead before a wall, using a longer braking distance at higher speeds.

### Ultimate

XLR8 needs 500 points of actual health loss to fill the meter. At 300 damage the meter reads 60%. Other forms keep the previous 100-point threshold. Misses, overkill and blocked punches add nothing. The blue target guards and takes 10% damage from attacks 1–2 and full damage from 3–4. The four practice targets have 120 HP each. They reset nine seconds after taking damage or respawn three seconds after defeat. They do not fight back.

At full charge, press **G** or tap **Activate** after the current action. The meter counts down for 45 seconds. The mounted rig gains an electrical aura. Damage increases by 50%, attack radii grow by 1.5 studs, run and sprint speeds rise from 36 and 56 to 48 and 74, and Ultra Speed reaches 600 with a 176-stud launch. The watch keeps draining and the special stays on its existing cooldown. The server blocks further charge gain until Ultimate ends. Leaving XLR8 or dying clears the effect.

### Ultimate animation

[XLR8Motion](../src/client/XLR8Motion.client.luau) layers four sets of keys onto the packed poses. Arc Relay alternates a folded elbow with an upward claw sweep. Ion Cyclone banks inward and spreads the outside arm for balance. Thunder Run tucks the arms and drives both forward on the third crossing of each combo. Volt Break winds up across the chest, sweeps low and catches the turn with the trailing arm. The hips, legs and rollers keep their existing contact tracks.

## Implementation

[MoveCooldowns](../src/server/MoveCooldowns.server.luau) admits a grounded move and records its deadline. [XLR8Actions](../src/server/XLR8Actions.server.luau) and [XLR8Motion](../src/client/XLR8Motion.client.luau) share a server timeline. [XLR8Combat](../src/server/XLR8Combat.luau) temporarily takes movement ownership. [XLR8Paths](../src/shared/XLR8Paths.luau) defines the routes for both the movement controller and warnings. A blocked path releases control after braking and retains the spent cooldown.

Tag the top-level NPC model `XenoEnemy` on the server. It must have a living Humanoid, a HumanoidRootPart and a queryable part. A friendly, invulnerable or shielded model, a ForceField or a player character is ineligible. Use boolean attributes `Friendly`, `Invulnerable`, `Shielded`, `Blocking`, `Boss` and `ControlImmune` as applicable. Bosses and control-resistant enemies receive one Stagger point per damaging vortex instead of displacement. No phase interruption is implemented. The practice targets are noncolliding. Encounter rigs should allow the drive-by to pass.

[Client effects](../src/client/XLR8Effects.client.luau) use expanding shock rings, electric arcs, wake trails, hit sparks and floating damage numbers. The warnings use the same paths as the server. Reduced motion suppresses the ribbons and bursts while preserving warning paths and hit text. The MIT-licensed [emitter helper](../src/shared/VFXEmit.luau) comes from the installed roblox-vfx-animation skill. Effects use Roblox's built-in sparkle texture. No new uploads are required.

## Repeatable checks

- Run `luau tools/tests/XLR8Paths.test.luau` from the repo root. Build the [Rojo manifest](../tools/studio/transformations.project.json) for the runtime scripts.
- In a fresh solo Studio Play session, confirm XLR8 and leave the character still. Run [play-xlr8-combat.luau](../tools/studio/play-xlr8-combat.luau) on Server, then the same file on Client within 90 seconds. The test takes about 75 seconds. The temporary helper resets the tester and practice targets between casts. It samples the server position, counts crossings and laps and adds an empty platform for boost checks. Stop Play afterward.
- For the [finisher test](../tools/studio/play-xlr8-finisher.luau), select normal XLR8 in a fresh solo session and run the file on Server then Client. The test covers a missed third hit, a guarding target, recovery, motor restoration and rejection of a fifth input.
- In a separate session, use [play-xlr8.luau](../tools/studio/play-xlr8.luau) on a clear, level platform to check the 16 active clips, recovery and field of view.
- The server test measured 18 crossings and 18 hits on a center-lane target, 12 and 16 complete orbits, 11 and 13 targeted passes and nine and 11 sweeps. It rejected activation at 252 damage (50.4%), spent a full meter and verified expiry, recharge and effect cleanup.
- The Studio preview shows the attacks in the city. Test movement and hits with two players and on a physical phone next.
