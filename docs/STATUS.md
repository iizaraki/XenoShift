# XenoShift status

## Current milestone

Set up the shared repository workflow before starting gameplay implementation. The initial plan exists. Repository access from both Codex accounts and the cross-account handoff have yet to be verified.

The detailed [production plan](PRODUCTION_PLAN.md) is now recorded in the repository, with its [original version 0.1 PDF](reference/Alien_City_Game_Production_Plan.pdf) retained for reference. It covers the full gameplay and asset plan, proposed systems and tools, six build milestones, quality gates, and decisions still open. Its historical connection notes are distinguished from current setup status; implementation has not started.

### Setup progress — 2026-12-07

- Connected this workspace to `https://github.com/iizaraki/XenoShift` and verified read and push permissions for the current GitHub sign-in.
- Reviewed `main` at `028a552` (initial README commit). No open pull requests or issues existed before this setup change, and there were no existing repository instruction files to merge.
- Added the supplied `AGENTS.md` and this status document on `codex/xenoshift-workflow-setup`, preserving the README and the supplied workflow instructions.
- The setup handoff remains unfinished until the second Codex account verifies repository access. Keep the setup PR in draft while that check is pending; record routine verification results and next steps in its description.
- Next: from the other account, inspect this setup branch and draft PR read-only and confirm its next step. After setup is merged, complete the default-branch and test-PR handoff check below.

## Agreed game direction

- XenoShift is a third-person Roblox game about transforming into aliens and responding to city crimes. Players can respond solo or cooperate against NPCs. PvP is deferred.
- The long-term map is a single large city with buildings, skyscrapers, roads, zebra crossings, and mission locations. Start with one playable block.
- Aliens are unlockable and need distinct models, rigs, animations, abilities, VFX, and sounds.
- Transformations have cutscenes and support both human-to-alien and direct alien-to-alien switching. Return control to the third-person camera after the sequence.

## Next milestone after setup

Prototype third-person movement on one city block. Add one alien, one robbery, and a saved reward. Add a second alien to verify direct switching before expanding the map and roster.

## First handoff check

1. With one account, add or merge the shared workflow files and create a small draft PR with a test handoff.
2. From a new chat on the other account, open the same repository and ask for a read-only progress check. Confirm it can see the default branch status and identify the draft PR and its next step.
3. Close the test PR after verification. Use the same workflow for the first gameplay task.
