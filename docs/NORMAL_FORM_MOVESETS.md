# Normal-form movesets

**Combat design for playtesting.** Heatblast controls space, Four Arms moves heavy objects and enemies, and XLR8 can catch a getaway car before it clears the block. These three can play the same robbery and contribute in different ways. The roster below extends that idea to all 20 aliens, including future boss fights and PvP.

## Combat rules

- Read each kit left to right. The final two numbered moves bypass guard. Most aliens use slots 4–5 for these attacks, XLR8 uses 3–4 and Way Big uses 2–3. Each alien has a separate special. Way Big has no normal punch or guard.
- A successful guard stops all normal punch damage. It takes 10% of the usual damage from a standard ability and 100% from an unblockable. Guard also stops the push, pull, slow or hold from a standard attack. Mobility and utility moves with no hit deal no chip damage. Damaging specials and objects thrown by a special respect guard.
- Basic punches use three alien-specific animations, the alien’s own attack speed and a short recovery after punch four. Four Arms’ Four-Hit Rush uses an ability slot and cooldown. It does not reset punch recovery. The watch, alien cooldown and Ultimate meter keep their existing rules. [Production combat rules](PRODUCTION_PLAN.md#blocking-and-movesets) · [Transformation rules](PRODUCTION_PLAN.md#supported-transitions)
- Every unblockable has a visible windup and a way to evade it after the warning starts. A move can bypass ordinary guard while encounter shields, invulnerable phases, solid cover and movement boundaries still apply. The server resolves hits and each target's eligibility.
- S-tier Lodestar occupies slot 11. Alien X is the late-game unlock. [Project roster](ALIEN_ROSTER.md)

## Normal move cooldowns

Only one numbered move can run at a time. Once its action ends, another ready move can start while the first slot recharges. For example, after Fireball, Flame Burst can start at 0.4 seconds and Fireball is ready again at 3 seconds.

[XLR8’s four attacks](XLR8_COMBAT.md) last 2.88, 4.8, 3.2 and 3.6 seconds in slot order. Switching between normal and Ultimate preserves each slot’s remaining cooldown. Ultra Speed has its own 15-second active window followed by 25 seconds of recharge.

These are initial playtest values in seconds. [HudKits](../src/shared/HudKits.luau) lists each move’s cooldown and action time in slot order. Short attacks recover quickly, and area attacks and holds take longer. The special, punches, watch recharge and form availability have separate rules.

| Alien | 1 | 2 | 3 | 4 | 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Heatblast | 3 | 6 | 7 | 12 | 16 |
| Four Arms | 5 | 6 | 8 | 13 | 16 |
| XLR8 | 10 | 16 | 14 | 13 | — |
| Diamondhead | 4 | 5 | 7 | 12 | 16 |
| Cannonbolt | 5 | 5 | 7 | 12 | 15 |
| Rath | 3 | 5 | 6 | 12 | 14 |
| Humungousaur | 5 | 7 | 8 | 14 | 17 |
| Swampfire | 5 | 6 | 8 | 13 | 16 |
| Big Chill | 5 | 6 | 8 | 15 | 17 |
| Echo Echo | 3 | 5 | 7 | 12 | 15 |
| Lodestar | 4 | 4 | 9 | 12 | 15 |
| Ghostfreak | 10 | 7 | 4 | 13 | 15 |
| Jetray | 3 | 5 | 6 | 11 | 15 |
| Chromastone | 3 | 6 | 7 | 13 | 16 |
| Feedback | 3 | 5 | 7 | 13 | 16 |
| Gravattack | 7 | 6 | 9 | 15 | 17 |
| Clockwork | 6 | 5 | 10 | 16 | 18 |
| Way Big | 8 | 15 | 20 | — | — |
| Atomix | 4 | 7 | 8 | 15 | 18 |
| Alien X | 4 | 10 | 8 | 16 | 30 |

Cooldowns start when the server accepts the move. Celestial Verdict stays dark during the 1.6-second decision window and then serves the same 30-second cooldown for either outcome. The Studio preview reserves this time. The actual vote and attack resolution are pending. Switching away from a form and back in the same session preserves its deadlines.

## Weight and impact damage

Each alien has a gameplay weight expressed as a multiplier. These are starting values for playtests. Apply the attacking alien’s multiplier to the base damage of a body impact, then apply the move’s ordinary guard rule. Punches, body checks, rolls into an enemy and direct stomps qualify. Fire, beams, psychic attacks and emitted shockwaves use their listed damage. An impact can hit each target once per strike.

| Gameplay weight | Aliens |
| --- | --- |
| 0.75× | Echo Echo, Ghostfreak |
| 0.90× | XLR8, Big Chill, Jetray |
| 1.00× | Heatblast, Swampfire, Feedback, Alien X |
| 1.15× | Rath, Lodestar |
| 1.30× | Diamondhead, Chromastone, Clockwork, Atomix |
| 1.50× | Four Arms, Cannonbolt, Humungousaur |
| 1.75× | Gravattack |
| 2.00× | Way Big |

For a hard landing directly on a hostile target, start with 20 base damage at a downward speed of at least 35 studs/second. That gives Echo Echo 15 damage, Humungousaur 30 and Way Big 40 before guard. A successful guard takes 10% of an ordinary landing. If a move such as Drop Ball already scores the impact, resolve its own damage and guard rule once. Walking through someone, hovering, teleporting, or passing through a target while intangible deals zero contact damage. Apply the existing PvE/PvP target rules to every impact.

## Moves by alien

| Alien | Standard moves | Two unblockable attacks | Special ability |
| --- | --- | --- | --- |
| 1. Heatblast | **Fireball** single aimed shot<br>**Flame Burst** short cone that pushes enemies back<br>**Jet Dash** short directional burst | **Flame Pillar** a glowing circle erupts underfoot<br>**Firebreak** trace a burning line that flares after a beat | **Fire Surf** ride a slab of rock on a fire jet to cross streets or reach a rooftop. |
| 2. Four Arms | **Four-Hit Rush** alternating upper and lower fists<br>**Twin Uppercut** lift one nearby enemy<br>**Thunderclap** shove a crowd away from a civilian | **Seismic Slam** raised fists signal a ground wave to jump<br>**Grab and Toss** catch one enemy in reach and choose where it lands | **Heavy Lift** carry tagged heavy debris, set it down as cover, or throw it. The thrown hit is blockable. |
| 3. XLR8 | **Passing Strike** cut across a visible enemy’s position 11 times for up to 72 damage. Favor close targets directly ahead.<br>**Vortex Run** draw enemies inward over 12 widening laps | **Redline Rush** cross a straight lane 18 times in six three-leg combos, reversing after each crossing<br>**Skid Sweep** carve nine alternating hooks | **Ultra Speed** blast forward through electric rings, then steer at up to 224 studs/s. Use the burst to overtake a getaway car or flank an enemy. |
| 4. Diamondhead | **Shard Volley** fan of crystal shards<br>**Blade Sweep** wide crystal-arm slash<br>**Ricochet Shard** bank one shot off a crystal wall | **Fault Spire** a ground crack marks the rising spike<br>**Crystal Vise** two ridges close on a marked gap and strike anyone caught between them | **Crystal Architect** place a temporary wall for cover or a ramp for a rescue. His own walls give Ricochet Shard a bank shot. |
| 5. Cannonbolt | **Bank Shot** roll into a wall to rebound<br>**Shell Hop** bounce over low cover<br>**Brake Spin** stop rolling and shove nearby enemies | **Wrecking Run** wind up, then commit to a straight charge<br>**Drop Ball** slam into a marked landing circle | **Roll Up** hold a sustained armored roll, build speed downhill and spend it on a rebound. The shell reduces frontal impact damage. Rolling attacks curl him automatically. |
| 6. Rath | **Claw Rake** quick paired slashes<br>**Pounce** leap onto an enemy’s position<br>**Shoulder Check** drive one enemy sideways | **Grapple Slam** arms spread before a short grab<br>**Flying Elbow** leap high and land on a marked spot | **Let Me Tell Ya!** challenge one enemy and gain chase speed toward it. A tauntable NPC turns to Rath. A player keeps control. |
| 7. Humungousaur | **Tail Sweep** clear space behind and beside him<br>**Boulder Pitch** pull up a chunk of rubble and throw it<br>**Shoulder Drive** push a group along a short lane | **Fault Line** a foot stamp sends a visible crack forward<br>**Overhead Crush** both hands rise before a heavy close-range slam | **Growth Spurt** grow temporarily for longer reach and heavier lifts. His wider body takes more room to turn. |
| 8. Swampfire | **Flame Stream** steer a short cone of fire<br>**Vine Lash** pull an exposed enemy closer<br>**Seed Pods** plant pods that burst when ignited | **Root Snare** sprouting roots strike and briefly bind the marked target<br>**Bog Flare** release a visible methane cloud that ignites after a delay | **Replant** root in place to regenerate health. Moving or taking a direct hit interrupts the heal. |
| 9. Big Chill | **Frost Breath** sweep a slowing cone<br>**Icicle Fan** spread ice shards across a lane<br>**Cold Front** glide forward and leave a slowing trail | **Deep Freeze** frost gathers under a target, then deals one hit and briefly freezes it<br>**Icefall** overhead crystals cast shadows before they fall | **Phase Flight** glide through marked thin barriers and incoming attacks for a short window. Attacking ends the phase. |
| 10. Echo Echo | **Sonic Ping** aimed sound pulse<br>**Cone Shout** short knockback cone<br>**Returning Echo** bounce a pulse off a wall into a second lane | **Cross Chorus** send out twin sound fronts that meet on a marked line, even when fighting solo<br>**Resonance Mine** leave a standing sound wave that bursts on its final beat | **Split Chorus** create up to two echoes that repeat Sonic Ping from their own positions. Duplicate hits on one target share a damage cap. |
| 11. Lodestar | **Iron Disc** throw a carried metal disc<br>**Magnetic Recall** pull the disc back through a line of enemies<br>**Scrap Screen** suspend a metal plate to catch incoming projectiles | **Rail Shot** a bright aiming line precedes the launched disc<br>**Magnetic Clamp** two visible plates snap together around a target | **Magnetic Lift** suspend and reposition tagged metal, including a rescue beam or an NPC’s metal shield. The combat kit supplies its own discs and plates. |
| 12. Ghostfreak | **Fade** turn invisible until an attack starts<br>**Ghost Glide** slip through a marked barrier<br>**Spectral Swipe** sweep a short arc with his claws | **Haunting Grasp** visible spectral fingers close around one enemy for a crushing hit<br>**Phantom Rush** his full silhouette appears before a fixed-line lunge | **Possession** pilot one eligible NPC for one basic action or switch interaction. Against a boss or player, haunt the target to briefly reveal its silhouette to teammates. Breaking line of sight dispels the mark. |
| 13. Jetray | **Eye Bolts** paired aimed neuroshock shots<br>**Tail Bolt** fire a rear-facing neuroshock shot at a pursuer<br>**Banking Dive** arc down past a target and climb out | **Strafing Run** wing trails mark a straight attack lane<br>**Focused Neuroshock** eye and tail beams converge on a marked point | **Afterburner** enter sustained high-speed flight for chases and interceptions. Tight turns bleed speed. |
| 14. Chromastone | **Prism Bolt** quick energy shot<br>**Spectrum Fan** spread energy across a group<br>**Prism Dash** short burst of flight into a firing angle | **Refraction Cross** trace two crossing beam paths, then fire along both<br>**Spectrum Burst** his crystals light in sequence before a close pulse | **Prism Aegis** intercept eligible energy shots aimed through a frontal screen. Recast to convert stored energy into a blockable fan. |
| 15. Feedback | **Spark Shot** quick electric bolt<br>**Cable Lash** strike around a short arc<br>**Arc Relay** chain a spark between nearby enemies | **Plug In** his tendrils flash before a close drain against one target<br>**Return Surge** discharge a bright, narrow lane after a windup | **Catch and Return** catch one incoming energy projectile with a timed input. Store its charge for the next Return Surge. The move also works at base power when the catch misses. |
| 16. Gravattack | **Gravity Well** draw a small group toward one spot<br>**Repulse** push nearby enemies outward<br>**Orbiting Rubble** send a stone around himself to intercept a projectile | **Gravity Press** a marked field briefly pins and damages<br>**Slingshot** suspend one marked enemy, then fling it along a visible arc | **Gravity Shift** tilt local gravity inside a bounded field. Steer loose rubble and eligible enemies sideways to clear a rescue lane. |
| 17. Clockwork | **Time Ray** slow one target<br>**Pendulum Sweep** sweep a close arc<br>**Fast Forward** briefly accelerate his own movement | **Stasis Dial** a closing clock face strikes once and briefly holds enemies inside<br>**Afterstrike** a ticking afterimage strikes its marked spot on the final beat | **Time Anchor** mark safe ground and reactivate to return there if the path is still allowed. Only Clockwork’s position rewinds. Health, ability cooldowns and transformation timers keep their current values. |
| 18. Way Big | **Giant Sweep** clear a broad arc with one foot | **Quake Stomp** lift a foot, then send a ground ring outward<br>**Titan Toss** reach down with both hands. Throw an eligible giant NPC, or strike for stagger against a boss or smaller opponent. | **Cosmic Ray** cross his forearms and channel a long-range beam down a fixed outdoor lane. Guard reduces its damage. |
| 19. Atomix | **Atom Bolt** quick energy sphere<br>**Reactor Pulse** push enemies out of close range<br>**Jet Ascent** burst upward for a new firing angle | **Fusion Sphere** a slow, bright orb bursts at its marked destination<br>**Core Sweep** a charged beam sweeps one readable arc | **Reactor Overdrive** hold still to build charge, then spend it to widen the next Atom Bolt or Reactor Pulse. Both keep their usual guard behavior. |
| 20. Alien X | **Starbolt** precise ranged shot<br>**Pocket Stasis** a shrinking star ring briefly freezes ordinary NPCs and deals one blockable hit. Players keep movement.<br>**Celestial Lift** lift an eligible NPC or object. Against a player, lift loose debris as a blockable shot. | **Spatial Collapse** marked edges fold inward and deal one hit<br>**Celestial Verdict** mark an area for a heavy strike from a giant fist outlined in stars. Both voices must agree. | **Space Fold** hold R to extend range, aim with the camera and release to teleport instantly. Alien X arrives hovering. |

### Space Fold and permanent hover

Alien X always floats in normal and Ultimate form, including at rest, while moving, guarding, charging and recovering. His feet stay clear of the floor. Idle and travel share one fixed pose with arms down, legs close and toes angled down. Only the movement root translates and turns. Omit walking cycles, footsteps and idle bob. [Fixed hover setup](TRANSFORMATION_PRESENTATION.md#fixed-alien-x-hover). He can arrive at a clear point in midair and hold that altitude.

Hold the special input (R on keyboard) to preview a destination along the current camera aim. Release to teleport there instantly. A tap gives a short blink. Range grows every completed 0.25 seconds, up to 24 steps. At 6 seconds the teleport fires automatically. Releasing afterward cannot fire it again. Ultimate uses the same input, timing and targeting with faster range growth.

Proposed distance tuning starts both forms at 16 studs. Each of the first eight steps adds 4 studs in normal form, the next eight add 8 each, and the last eight add 12 each. Ultimate doubles each step to 8, 16 and 24 studs. The preview follows the camera as the player aims. Examples below assume open space.

| Hold time | Normal range | Ultimate range |
| --- | ---: | ---: |
| Tap | 16 studs | 16 studs |
| 0.25 s | 20 studs | 24 studs |
| 2 s | 48 studs | 80 studs |
| 4 s | 112 studs | 208 studs |
| 6 s | 208 studs | 400 studs |

Measure travel from Alien X. Stop the preview at the first obstruction with enough clearance for his full body. The server checks charge time, path, clearance and arena bounds again when the teleport fires. If the path becomes blocked, shorten it to the last valid point. If there is no safe destination, he stays in place. Space Fold uses its own cooldown and needs no vote.

### Celestial Verdict vote

Celestial Verdict is normal-form move 5. When the server accepts the attack, it locks the target area and rolls once for each voice. Bellicus and Serena each have an independent 50% chance to agree. Players see the target outline and hear both answers. Two yes votes call down the fist (25%). Any no vote dismisses the outline and deals zero damage (75%). Either outcome starts the same full move 5 cooldown when the vote resolves. An approved hit bypasses guard and respects boss phase shields. Repeated inputs during the vote or cooldown cannot start a second vote.

## Boss fights and future PvP

In the first cooperative release, player attacks only affect enemies. For a boss that resists throws, freezes or possession, keep its feet and phase script intact. A resisted damaging control move contributes to its stagger bar at most once per cast. Filling the bar interrupts only a boss action marked as vulnerable. Ghostfreak’s special uses its tracking effect against bosses.

In a future PvP arena, ordinary guard uses the same damage rules. Give players a brief shared immunity to repeated hard control after a grab, freeze or forced movement. This covers different attackers and clones. Limit forced movement to navigable ground inside the arena. Phase Flight, Ghost Glide, Time Anchor and Space Fold respect locked routes and objective boundaries. A defender must be able to see each warning at ordinary camera distance and act before the hit, including on mobile.

| Alien | Boss or team use | What the PvP opponent can do |
| --- | --- | --- |
| Heatblast | Cut off reinforcements with Firebreak while teammates focus on the boss. | Step across the burning line before it flares. Sidestep the pillar when its circle appears. |
| Four Arms | Carry fallen cover to the squad. Use Seismic Slam during the boss’s exposed stance. | Jump the wave or backstep when all four hands open for the grab. A missed grab leaves him in reach. |
| XLR8 | Use Ultra Speed to outrun a sweeping beam and reach the boss’s exposed flank before its armor closes. | Watch the blue trail and aim for the corner he is turning into. He can still take hits at full speed. |
| Diamondhead | Build a wall against aimed fire, then bank a shard around it into a weak point. | Change angle around the wall. Move through the open end of the vise while the ridges grow. |
| Cannonbolt | Line up Wrecking Run with an open armor seam for stagger. Rebound off arena walls to line up again. | Move across the charge. His wide turn gives a clean shot after a miss. |
| Rath | Pull escorts off a teammate, then pounce when the boss finishes a heavy swing. | Sidestep his open-arm grab and punish the landing. The challenge cannot turn your camera. |
| Humungousaur | Grow to reach a high weak point during its vulnerable phase. Tail Sweep keeps ground enemies off his back. | Cut inside his turning circle after Shoulder Drive. Roll clear when both fists go up. |
| Swampfire | Snare reinforcements near an ignitable pod. Heal during a gap between boss barrages. | Hit him directly to interrupt Replant. Leave the gas patch while it is still visible. |
| Big Chill | Phase through a sweeping hazard and flank its emitter. Deep Freeze builds stagger on an exposed boss. | Save a hit for when he becomes solid. Move when frost first gathers underfoot. |
| Echo Echo | Place echoes on separate flanks to tag multiple vents before they close. | Break sight with one echo using cover. Cross the chorus line before the sound fronts meet. |
| Lodestar | Lift a tagged metal shield to expose an armored foe. His own discs also work in bare arenas. | Track the disc on its return path. Step sideways from the rail line, or through the open end of the clamp. |
| Ghostfreak | Pilot an escort to open a shield relay. In a solo boss phase, mark the boss so allies can track it through smoke. | Break sight to clear the haunt mark. His silhouette reappears before either unblockable connects. |
| Jetray | Chase a flying boss and line up a shot on a wing vent when it opens. | Use overhead cover against the strafe. Cut across his turn while Afterburner is active. |
| Chromastone | Stand between a boss volley and a teammate using a revive, then release the stored energy. | Flank the frontal screen or use a physical hit. Its return fan can be guarded. |
| Feedback | Catch a marked energy round, then spend it on Return Surge when a weak point opens. | Bait the catch with a physical move or delay the energy shot. Sidestep the return lane. |
| Gravattack | Move escorts away from a medic and orbit rubble to intercept shots. Gravity Press builds stagger on a heavy boss. | Leave the marked field before it settles. Slingshot has a capped travel distance and a safe landing. |
| Clockwork | Anchor behind cover, draw a sweeping attack away from allies and rewind to the anchor. | Cover the visible anchor or leave the ticking dial. Damage dealt before his return sticks. |
| Way Big | Contest a giant enemy outdoors. Jumpable ground rings clear escorts while Cosmic Ray punishes a stationary weak point. | Leave the stomp ring or jump it. His forearm cross fixes the beam lane, giving time to step aside or guard. |
| Atomix | Charge during a quiet phase and widen a pulse to strip away clustered reinforcements. | Pressure the stationary charge or wait out the slow sphere behind cover. Step behind the sweeping beam. |
| Alien X | Aim Space Fold past a sweep to reach the boss’s exposed flank. Call for Verdict while the weak point is vulnerable. | Leave the marked area while the voices vote. A successful Verdict bypasses guard. Watch where Alien X reappears after Space Fold. |

## Reference choices

Move names, inputs, hit areas and encounter restrictions are XenoShift design decisions. The project roster supplies the classic-continuity strengths, starting order and specialist roles. Wikipedia’s transformation list cross-checks powers including Diamondhead’s crystal projectiles, Echo Echo’s duplication and sonic attacks, Humungousaur’s growth, and Lodestar’s magnetism. [GitHub roster](ALIEN_ROSTER.md) · [Wikipedia’s transformation list, in French](https://fr.wikipedia.org/wiki/Ben_Tennyson#Liste_des_Transformations)

Three episodes influenced specific mechanics. Cannonbolt gets an armor-opening charge from *The Big Tick*. Feedback stores an incoming attack for one deliberate return, drawing on *A New Dawn*. Clockwork’s personal rewind adapts the reversal in *And Then There Was Ben* to a move that can work in multiplayer. [Wikipedia’s original-series episode guide](https://en.wikipedia.org/wiki/List_of_Ben_10_%282005_TV_series%29_episodes) · [Wikipedia’s Omniverse episode guide](https://en.wikipedia.org/wiki/List_of_Ben_10:_Omniverse_episodes)

Alien X’s two-voice windup draws on Ben’s debate with Bellicus and Serena in *X = Ben + 2*. XenoShift turns that debate into two independent votes for an attack. The odds and cooldown are game design choices. [Wikipedia’s Alien Force episode guide](https://en.wikipedia.org/wiki/List_of_Ben_10:_Alien_Force_episodes)

## First playtest

1. Run the one-block robbery as Heatblast. Aim Fireball at one robber, interrupt a group with Flame Burst, and cut off a getaway route with Firebreak. Check that a civilian, teammate or mission trigger in the fire stays safe.
2. At a training dummy, use 100 test damage for a punch, Fireball and Flame Pillar. Expect 0, 10 and 100 damage against a successful guard. Walk out of the pillar’s warning circle and expect zero. Check the result on the server and both clients.
3. In an isolated boss test, try the pillar during a shield phase and an exposed phase. In an opt-in two-player test, verify that the second client can see the warning and dodge. Tune damage, windup, recovery, charge caps and cooldowns from those results before expanding to the other 19.
4. For Celestial Verdict, force each of the four vote pairs once. Expect one strike on yes/yes and zero on each other pair. Confirm the same full move 5 cooldown on all four, including a successful vote where the defender dodges. An approved hit deals full damage through guard. Repeated inputs during deliberation must yield only the original result.
5. Compare both Space Fold ranges at the times above, just below a step and on a blocked camera line. Check that aiming upward ends in a hover and releasing R after the automatic cast causes a single teleport. Verify that a Verdict veto leaves Space Fold available if its own cooldown is ready.
6. Drop Echo Echo, Humungousaur and Way Big onto the same hostile dummy at 35 studs/second. Compare the unguarded results with the weight examples. Check a standing overlap, an allied target and a teleport arrival for zero damage.
