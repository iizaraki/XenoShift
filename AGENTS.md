# XenoShift

Read [project status](docs/STATUS.md) before working. This repository is the shared record for the Business and Personal Codex chats.

## Before changing anything

- Check the working tree and current branch. Fetch the remote and review recent changes on the default branch. Preserve existing local edits.
- Check open XenoShift pull requests and relevant issues when GitHub access is available. Read overlapping diffs or handoffs before taking on related work. If remote access fails, state which information you could not verify.
- Use a separate task branch and, if both sessions are active on the same machine, a separate worktree. Build on an existing task branch only when asked to continue that work.

## Hand off each substantive change

- Run the relevant checks. If Roblox Studio, an asset, or another dependency is unavailable, record what still needs to be tested.
- Write the handoff in the pull request description. Update it when the branch changes materially. Use the format below. Link the relevant issue or related pull request if one exists.
- When authorized and able to publish, push the task branch and use a draft pull request for unfinished work. Use the pull request for visibility before merge and the default branch for the accepted baseline. If work stays local, report that the other session cannot see it yet.
- Update `docs/STATUS.md` in the same change when a milestone, project decision, or the next shared priority changes. Use the PR description for routine progress so both sessions can work without constantly editing the same status file.
- For Studio or Blender work, give the source file or place checkpoint, any relevant asset IDs, and the steps to open or test it. A local Studio edit or an asset upload alone is not a GitHub handoff.

## Pull request handoff

**What changed:** What works now and where to find it.

**Verification:** Checks run and their results, plus checks still needed.

**Dependencies or blockers:** Open decisions, asset or place changes, and related work.

**Next step:** One concrete action for the next session. Include any dependency on this branch merging.
