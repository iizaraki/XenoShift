# XenoShift status

## Current milestone

Set up the shared repository workflow before starting gameplay implementation. The initial plan exists. Repository access from both Codex accounts and the cross-account handoff have yet to be verified.

The detailed [production plan](PRODUCTION_PLAN.md) is now recorded in the repository, with its [original version 0.1 PDF](reference/Alien_City_Game_Production_Plan.pdf) retained for reference. It covers the full gameplay and asset plan, proposed systems and tools, six build milestones, quality gates, and decisions still open. Its historical connection notes are distinguished from current setup status; implementation has not started.

### Setup progress — 2026-12-07

- Connected this workspace to `https://github.com/iizaraki/XenoShift` and verified read and push permissions for the current GitHub sign-in.
- Reviewed `main` at `028a552` (initial README commit). No open pull requests or issues existed before this setup change, and there were no existing repository instruction files to merge.
- Added the supplied `AGENTS.md` and this status document on `codex/xenoshift-workflow-setup`, preserving the README and the supplied workflow instructions.
- The user requested merging the documentation into `main` before the second-account check. That check remains unfinished and will be tracked in a separate draft handoff PR; it does not block this documentation merge.
- Next: from the other account, inspect the documentation on `main` and the draft handoff PR read-only, then complete the default-branch and test-PR check below.

## Agreed game direction

- XenoShift is a third-person Roblox game about transforming into aliens and responding to city crimes. Players can respond solo or cooperate against NPCs. PvP is deferred.
- The long-term map is a single large city with buildings, skyscrapers, roads, zebra crossings, and mission locations. Start with one playable block.
- Aliens are unlockable and need distinct models, rigs, animations, abilities, VFX, and sounds.
- Transformations have cutscenes and support both human-to-alien and direct alien-to-alien switching. Return control to the third-person camera after the sequence.

## Next milestone after setup

Prototype third-person movement on one city block with **Heatblast** as the first alien, one robbery, and a saved reward. Add **Four Arms** second to verify direct switching and **XLR8** third for traversal and rescue gameplay before expanding the map and roster.

### Alien roster decision - 2026-12-07

- The initial planned roster is **20 Ben 10 aliens**, documented with power tiers, strengths, and signature abilities in [ALIEN_ROSTER.md](ALIEN_ROSTER.md).
- Confirmed first-three build order: **Heatblast -> Four Arms -> XLR8**. **Alien X is a late-game unlock.** This settles the previous open question of which alien to build first.
- Added Upgrade, Ghostfreak, Rath, Echo Echo, Jetray, Chromastone, Gravattack, and Clockwork to the original 12-alien proposal to reach 20.
- Power tiers are XenoShift design rankings, not official canon rankings. Detailed kits, later build order, unlock costs, durations, cooldowns, and balance numbers remain proposals or open decisions.
- All twenty aliens are unimplemented. The second-account access check remains pending in [draft PR #2](https://github.com/iizaraki/XenoShift/pull/2); its older instruction to choose the first alien is superseded by this decision. After setup, begin the Heatblast movement and transformation prototype.

## First handoff check

1. With one account, add or merge the shared workflow files and create a small draft PR with a test handoff.
2. From a new chat on the other account, open the same repository and ask for a read-only progress check. Confirm it can see the default branch status and identify the draft PR and its next step.
3. Close the test PR after verification. Use the same workflow for the first gameplay task.
