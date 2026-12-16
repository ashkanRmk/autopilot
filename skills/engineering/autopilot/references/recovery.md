# Run state and recovery

One run, one `state.md`, in its run directory. It holds only what git and the package files cannot tell you. Git is the source of truth for code; `state.md` is the source of truth for phase, approval and evidence.

## Template

```markdown
# Autopilot run: <slug>

- **Run:** <slug>, started <YYYY-MM-DD>
- **Repository:** <absolute path>; remote <url or none>; base <branch> @ <sha>
- **Request:** <the user's request, one paragraph, their words>
- **Track:** <track>, because <reason>
- **Phase:** <ONBOARDING | PREPARING | WAITING_FOR_DECISIONS | WAITING_FOR_APPROVAL | EXECUTING | REVIEWING | VERIFYING | BLOCKED | COMPLETED>
- **Package:** revision <N>, digest <sha256>
- **Approved:** <revision N, digest, YYYY-MM-DD, "the user's words" | not yet>
- **Integration branch:** autopilot/<slug> <in place | worktree at <path>>
- **Capabilities:** subagents <yes/no>, background <yes/no>, worktrees <yes/no>
- **Independence lost:** <e.g. grilling sequential, review not independent | none>

## Onboarding changes

## Baseline

| Check | Command | Result |
| --- | --- | --- |

## Tasks

| Ticket | Status | Branch / worktree | Commits |
| --- | --- | --- | --- |

## Verification

| AC | Evidence | Result |
| --- | --- | --- |

## Review

## Blockers

## Log

- <YYYY-MM-DD> <phase transition or milestone>
```

Ticket statuses: `pending`, `running`, `merged`, `blocked`.

## Phases

```text
ONBOARDING -> PREPARING -> (WAITING_FOR_DECISIONS -> PREPARING)* -> WAITING_FOR_APPROVAL
WAITING_FOR_APPROVAL -> PREPARING (changes requested) | EXECUTING (approved)
EXECUTING -> REVIEWING -> VERIFYING -> COMPLETED
any phase from EXECUTING on -> BLOCKED
```

## Resume

1. **Pick the run.** The scan lists active runs. One: resume it. Several: list them (slug, phase, request line) and ask which. Never mix two runs' work.
2. **Reconcile with the repository.**
   - The integration branch and every worktree named in `state.md` exist (`git branch --list`, `git worktree list`).
   - Each `merged` ticket's commits are on the integration branch (`git log`).
   - A `running` ticket was interrupted: treat it as not done. Inspect its worktree. Committed work is kept, then verified like any report; uncommitted work is left in place and reported; the ticket restarts from the current integration branch.
   - Where `state.md` and git disagree, git wins: correct `state.md` and log the correction.
3. **Re-check what the phase relies on.**
   - `WAITING_FOR_APPROVAL`: recompute the digest. Unchanged: present the approval summary again. Changed: it is a new revision.
   - `EXECUTING`, `REVIEWING` or `VERIFYING`: recompute the digest. If it differs from the approved one, someone edited the frozen package: show what changed and ask whether to continue on the approved revision or approve a new one. Then re-run the tests of every merged ticket on the integration branch before starting new work.
   - `WAITING_FOR_DECISIONS`: present the open questions again.
   - `BLOCKED`: show the blocker report and ask how to proceed.
4. **Continue** at the phase's reference. Completed work is not redone.
