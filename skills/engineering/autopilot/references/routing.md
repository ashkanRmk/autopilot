# Phase 1: understand the request and route it

Pick the **shortest reliable track**: the shortest flow that still covers every risk the request carries. The tracks restate the main flow in `ask-matt` (read it, `../ask-matt/SKILL.md`, if a route is unclear); Autopilot only decides which stretch of it a request needs.

## Signals

Restate the request in one paragraph, in the glossary's vocabulary, then judge it on:

- **Type**: change, bug, feature, migration, new project.
- **Scope**: how many modules and seams it crosses.
- **Risk**: data loss, security or privacy, money, public contracts and APIs, schema changes, irreversible operations.
- **Uncertainty**: how much is unknown about what to build, or how.
- **Architecture impact**: new modules, new dependencies, moved boundaries.
- **Repository maturity**: tests, CI and docs to lean on, from Phase 0.
- **Parallelism**: whether the work splits into tickets that can run at once.

## Tracks

| Track | Pick it when | Flow |
| --- | --- | --- |
| **Quick** | Small, clear, low risk, one seam. A bug whose cause is already obvious. | Focused exploration, `plan.md`, approval, implementation with `tdd` where a seam exists, tests, one review pass, delivery. |
| **Bug** | Broken, throwing, failing or slow behaviour whose cause is not yet known. | Call the Skill tool with "diagnosing-bugs": its phases 1 to 4 (feedback loop, reproduce and minimise, hypotheses, instrumentation) run before approval in a disposable location; `plan.md` carries the fix and regression seam; phases 5 and 6 run after approval. |
| **Feature** | New behaviour across one or a few modules, no new architecture. | Autonomous grilling, spec (following `to-spec`), tickets (following `to-tickets`), approval, `implement` for one ticket or `implement-spec` for several, `tdd`, `code-review`, integration, delivery. |
| **Complex** | Architecture changes, migrations, wide refactors, cross-context work, greenfield projects, large features, high uncertainty. | Feature's flow, plus `research` for external facts, `codebase-design` for module shape, `prototype` when behaviour must be seen to be decided, ADR candidates, an explicit dependency graph, QA scenarios, and parallel implementation. |

Activate a specialist skill inside a track only when its question is live: `research` when a fact lives outside the repo, `prototype` when a state model or UI cannot be settled on paper, `codebase-design` when a module's interface or seam is itself in question.

## Rules

- When two tracks fit, take the shorter. Never skip a step the request's risk needs to save tokens.
- A wide refactor (one mechanical change with a large blast radius) is Complex and follows `to-tickets`' expand-contract sequence.
- If, after Phase 2's bounded rounds, the destination still cannot be specified in one run, recommend wayfinding: follow `wayfinder`'s "Chart the map" mode on the local tracker as the package, and stop at the approval gate. Building waits until the map clears.
- **Re-route on evidence.** Upgrade the track whenever Phase 2 or the baseline shows more risk or uncertainty than assumed, and record why. Simplify before approval when the evidence shows less. After approval, a re-route that changes scope or architecture is a material decision: pause and ask.

Record the track and its reason in `state.md`.
