# Phase 3: prepare the implementation package

Produce everything implementation needs in one pass, so the user approves one package instead of requesting a spec, then a plan, then tickets. Set the phase to `PREPARING`.

## The run directory

`.scratch/<slug>/`, where `<slug>` is a short kebab-case name for the request (append `-2`, `-3` on a collision). It is the local tracker's feature directory, so the upstream skills' own paths apply. It is the single source of truth for this run's requirements, decisions and status.

| File | Tracks | Holds |
| --- | --- | --- |
| `state.md` | all | Phase, approval, tasks, verification evidence ([recovery.md](recovery.md)) |
| `plan.md` | Quick, Bug | The whole package, in the plan template below |
| `spec.md` | Feature, Complex | Following `to-spec`: its template, then the Autopilot sections below |
| `issues/NN-<slug>.md` | Feature, Complex | Following `to-tickets`: one file per ticket, local template, plus `Owns:` and `Covers:` lines |
| `decisions.md` | Feature, Complex | The grilling ledger, and ADR candidates for Complex |

Write nothing else. A document without a reader in a later phase does not get written. Speculative decisions stay here; nothing becomes project knowledge before delivery.

Whether the run directory is committed follows the tracker: with a local-markdown tracker it is the tracker, so it is committed with the work; with a remote tracker it stays untracked and the delivery report says where it is.

## Plan template (Quick, Bug)

```markdown
# <title>

Track: <Quick | Bug>, because <reason>

## Problem
## Change
## Acceptance criteria
- AC-1: <observable behaviour>
## Test strategy
<seam, what it catches, what it misses>
## Diagnosis (Bug only)
Feedback loop: `<command>` (red before the fix, output in state.md)
Minimised repro: ...
Hypotheses, ranked: ... Confirmed: ...
Regression seam: <seam, or why none exists>
## Risks
## Verification commands
## Decisions
<ledger rows, grilling.md format>
```

## Spec and tickets (Feature, Complex)

Follow `to-spec` and `to-tickets` by reference, with their adaptations ([skill-adoption.md](skill-adoption.md)). After `to-spec`'s template sections, append:

```markdown
## Acceptance criteria
- AC-1: <observable behaviour, each traceable to user stories>
## Test seams
<each seam, what it catches, what it misses; these are the seams tdd will use>
## Integration strategy
<integration branch, merge order, shared contracts landed first>
## Risks and verification limits
## Verification commands
```

Each ticket file gets two lines under **Blocked by**:

```markdown
**Owns:** <modules or files this ticket expects to change>
**Covers:** AC-1, AC-3
```

- Shared contracts (a type, schema or API several tickets consume) are their own ticket, blocking the consumers.
- Two tickets that own the same file are never on the frontier together: add a blocking edge between them.
- Complex: draw the dependency graph in `spec.md` as a short Mermaid or text list, and list ADR candidates in `decisions.md`. They are written as ADRs only at delivery, if adopted.
- Characterization tests for untouched legacy behaviour come first, as their own ticket.

## Baseline verification

Find the commands in Phase 0's knowledge, the manifests and the CI config: build, unit and integration tests, lint, format check, type check, end-to-end. Then run them, in proportion:

- **Quick:** the tests nearest the change, and type check or lint when cheap.
- **Bug:** the feedback loop (already red) and the tests around the fix.
- **Feature, Complex:** the full test suite, type check, lint and build.

Record each command, its result and its duration under **Baseline** in `state.md`, including pre-existing failures and environment limits (a missing service, a missing secret). Leave unrelated failures unfixed: they are risks in the package. A pre-existing failure that would hide this change's own verification is a human decision. Run nothing that deploys, migrates a real database, reaches production, or destroys state.

## Digest

Run `bash <skill dir>/scripts/package-digest.sh .scratch/<slug>`. Record the revision number (1, then +1 per revision) and the digest in `state.md`. The digest covers the package files (`plan.md`, `spec.md`, `decisions.md`, `issues/`), so approval binds to exactly what the user read. Once approved, those files are frozen until delivery: execution notes, ticket status and decisions made during execution go in `state.md`.

## The approval summary

If a human decision is still open, present the open decisions instead (phase `WAITING_FOR_DECISIONS`). Otherwise set the phase to `WAITING_FOR_APPROVAL`, present this, and **end your turn**:

```markdown
## Ready for approval: <title> (revision N)

**Recommendation:** <approve | approve after changing X | do not proceed, because Y>
**Track:** <track>, because <reason>
**Onboarding changes:** <files written in Phase 0, or "none">
**Scope:** in: ... / out: ...
**Acceptance criteria:** AC-1 ..., AC-2 ...
**Your decisions:** <human answers, by question>
**Settled from evidence:** <one line each, with evidence>
**Defaults and assumptions to ratify:** <one line each; how to reverse>
**Architecture impact and affected modules:** ...
**Tasks:** <tickets with blocking edges; which run in parallel>
**Test strategy:** <seams>
**Baseline:** <commands and results; pre-existing failures>
**Risks and verification limits:** ...
**Execution plan:** branch `autopilot/<slug>`, <in place | separate worktree, because the tree has uncommitted changes>, <sequential | up to N parallel workers>, artifacts stay local <unless you authorise publishing to the tracker or a PR>
**Package:** <paths>

Reply **approve** to execute revision N, or tell me what to change.
```

## Revisions

A requested change means revising the package, bumping the revision, recomputing the digest and presenting the summary again. Approval binds to one revision and its digest: record both, the date, and the user's words in `state.md`. An approval of an earlier revision does not carry over.

## Done when

Every package file the track needs exists and agrees with the ledger, the baseline is recorded, the digest matches the files, and either the approval summary or the open decisions have been presented.
