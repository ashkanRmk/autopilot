# Phases 5 and 6: verify, sync knowledge, deliver

## Phase 5a: final verification

Set the phase to `VERIFYING`. Run, on the complete integration branch, every check the baseline ran, plus the QA scenarios if any. Compare with the baseline:

- A failure that was not in the baseline is this run's failure: back to repair ([execution.md](execution.md)), inside the same two-attempt bound.
- A failure that was in the baseline is reported, not fixed.

Fill the **Verification** table in `state.md`: each acceptance criterion against the test name or command that shows it, and the result you saw. A criterion with no evidence is reported as unverified, never as met.

## Phase 5b: knowledge sync

Update project knowledge from what was actually approved, built and verified. Check whether the change introduced or changed any of: domain terms, business rules, architectural decisions, module boundaries, important dependencies, public contracts, build or test commands, runtime requirements, conventions. Update only what it did:

- **Glossary.** Promote the proposed terms from `decisions.md` that the code now uses, in the format `domain-modeling` defines (call the Skill tool with "domain-modeling" if it is not loaded). Resolve flagged ambiguities the change settled.
- **ADRs.** Write one only for a decision the code adopted that meets all three of the ADR bar's tests (hard to reverse, surprising without context, a real trade-off), in the repo's ADR directory and format. Rejected alternatives go in its Considered Options. A decision that replaces an old ADR follows the format's "When a decision changes". Proposed or rejected candidates stay in `decisions.md`.
- **Project context.** Update the affected sections of `docs/agents/project-context.md` and move its `verified-at` sha to the commit that contains the change.
- **Verify the docs** against the integrated code: open the files you cite.

Commit the doc updates on the integration branch, separately from the code. Planning artifacts are never copied wholesale into permanent docs. Skills, global coding standards and anything outside this repository stay untouched; a lesson worth keeping goes in the report as a `/retro` suggestion.

## Phase 6: deliver

1. Resolve the tickets the way the tracker closes work (local tracker: each merged ticket's status line and acceptance boxes). Remove worktrees of merged tickets that are clean. Keep any worktree with unmerged or uncommitted work and list it.
2. Set the phase to `COMPLETED` (or leave `BLOCKED`), and update the log in `state.md`.
3. Give the report:

```markdown
## Delivered: <title>

**What was built:** <two or three sentences>
**Track:** <track>, because <reason>
**Acceptance criteria:**
| AC | Status | Evidence |
| --- | --- | --- |
**Decisions made:** <the important ones, with where they are recorded>
**Tests run:** <commands and real results; baseline failures named as such>
**Review:** <findings, how each was resolved, what is left; independent or self-review>
**Knowledge updates:** <glossary, ADRs, project context, files>
**Remaining risks and blockers:** ...
**Branch:** `autopilot/<slug>` from <base sha>, commits: <short sha and subject, each>
**Ready to merge:** <yes | no, because ...>. Nothing was pushed or merged into <default branch>.
**Next:** <e.g. review the branch, `/retro` on this session, ask me to open a PR>
```

Never report a test as passing that you did not run, or blocked work as done. When the user asks for a pull request, push and open it only then, and call the Skill tool with "pr" for its body.
