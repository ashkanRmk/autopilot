# Phase 4: autonomous execution

Execute the approved package without further questions, except a material decision that the package did not foresee.

## Before the first change

1. Recompute the digest (`scripts/package-digest.sh .scratch/<slug>`). It must equal the approved digest. If it does not, the package changed after approval: present the summary again as a new revision.
2. Record in `state.md`: phase `EXECUTING`, the base commit sha, and the integration branch.
3. Create the integration branch `autopilot/<slug>` from the current `HEAD`. Whether the tree is "clean" is judged by the scan taken at the start of Phase 0: the user's own changes count, the files this run wrote do not.
   - **Clean tree:** `git switch -c autopilot/<slug>` in place, so ignored local files (dependencies, `.env`) stay available. The run's onboarding files come along uncommitted.
   - **Uncommitted changes:** a separate worktree for the integration branch, using the harness's worktree support or `git worktree add -b autopilot/<slug> <dir>` with `<dir>` outside the repository. Copy this run's onboarding files into it; once they are committed there, remove the originals from the user's tree (only files listed under Onboarding changes, never anything else). The run directory stays in the user's checkout, untracked, as the run's home for resume. Install dependencies in the worktree with the repo's own install command; copy no secrets. A test that needs untracked material it cannot reach there is a verification limit to report, not a test to skip silently.
4. Commit the onboarding changes first, on their own (`docs: onboard repository for the engineering skills`, in the repo's commit style), staging exactly the paths listed under Onboarding changes.

## Sequential path

Quick, Bug, and Feature with one ticket. Follow `implement` by reference:

- Call the Skill tool with "tdd" and build at the approved seams, one red-green slice at a time. Bug: call the Skill tool with "diagnosing-bugs" for its phases 5 and 6 (the regression test before the fix, then cleanup).
- Run the type check and single test files as you go, and the full relevant suite at the end.
- Commit in small steps on the integration branch, in the repository's commit-message style, staging explicit paths.

## Parallel path

Feature or Complex with two or more tickets. Follow `implement-spec` by reference. It is the scheduler; you run its loop and add these constraints:

- **Concurrency.** At most two implementers at once. Go higher only when the frontier's tickets own disjoint files and the harness runs subagents in the background.
- **Ownership.** Two frontier tickets that share an owned file run one after the other, even if the package missed the edge. Record the edge you added.
- **Contracts first.** A ticket that defines a shared type, schema or API lands before its consumers start.
- **One integrator.** One merge into the integration branch at a time. Dependants start only from a revision that contains their blockers.
- **Briefs are pointers.** Each implementer gets: its ticket path, the spec path, `decisions.md`, `docs/agents/project-context.md`, the integration branch, and the instruction to call the Skill tool with "tdd", commit, merge the integration tip into its branch, and report the commands it ran with the tail of their output.
- **Verify every report.** After each merge, run that ticket's tests on the integration branch yourself. Its report is a claim; your run is the evidence. Update the task table in `state.md`.
- **Runtime isolation.** Worktrees isolate files, not ports, databases, temp directories or containers. When tests use those, give each worker its own (port, database name, temp dir) through environment variables.
- **QA scenarios.** For Complex work and large features, one fresh subagent drafts acceptance scenarios from `spec.md` alone, in parallel with implementation, into `.scratch/<slug>/qa.md`. They run during final verification.
- Without background subagents or worktrees, run the same tickets sequentially, frontier order, and record the lost parallelism.

## Review

Set the phase to `REVIEWING`.

- **Quick:** one review pass of the diff against `plan.md` and the repo's standards. Record it as a self-review, not independent.
- **Everything else:** call the Skill tool with "code-review". Give it the base commit sha as the fixed point and the `spec.md` or `plan.md` path as the spec, so it has nothing to ask. Its two axes run in fresh subagents; where the harness has none, it runs them in turn and you disclose that the review was not independent.

Sort the findings. **Blocking**: a missed acceptance criterion, wrong behaviour, a failing check, a security issue. **Judgement calls**: smells and style. Fix every blocking finding; fix judgement calls when they are cheap and inside the approved scope; list the rest for the report.

## Repair

1. Hand the blocking findings to one fresh implementer (the parallel path) or fix them here (the sequential path).
2. Re-run the verification the findings touch.
3. Re-review only the affected diff, with the finding list as the brief. One broad re-review per run at most.

Two repair attempts per finding. If it still fails, escalate once: a fresh subagent calls the Skill tool with "diagnosing-bugs" on the failing check. If that does not resolve it, set the phase to `BLOCKED`, write the blocker report into `state.md` (what fails, the commands and output, what was tried, what would unblock it), keep the branch and worktrees, and go to delivery.

A test the approved package proves wrong is not quietly changed: change it only with the reason recorded in the `state.md` log, and if the change alters agreed behaviour, it is a human decision.

## Pause only for material decisions

Stop and ask only when execution surfaces a product, architecture, security, scope or irreversible decision the package does not cover. Everything else (naming inside the conventions, internal structure, test layout, fixing confirmed findings, local git operations, routine docs) you decide and record in the `state.md` log. The package files stay frozen. A material decision the user settles mid-run is applied as a new package revision, approved like the first.

## Done when

Every ticket is merged on the integration branch with its tests passing in your own run, review findings are resolved or listed, worktrees of merged tickets are removed (only when clean and merged), and the task table in `state.md` matches `git log`.
