# Engineering Autopilot

[Get started with Engineering Autopilot ↗](https://ashkanrmk.github.io/autopilot/)

Describe the change once. Approve one implementation package. Get reviewed, verified commits on a local branch.

Engineering Autopilot is a collection of agent skills with one entry point, `/autopilot`. It runs the whole engineering lifecycle (onboarding, routing, grilling, specification, tickets, test-driven implementation, review, repair, knowledge upkeep) by composing [Matt Pocock's engineering skills](https://github.com/mattpocock/skills), which ship inside it unchanged.

> Engineering Autopilot is an independent project derived from [mattpocock/skills](https://github.com/mattpocock/skills) under its MIT license. It is not maintained, endorsed or affiliated with Matt Pocock.

## Why it exists

The upstream skills are small, composable and rigorous: grill the idea, write a spec, cut tracer-bullet tickets, build them red-green, review on two axes. They leave **you** as the orchestrator. You remember which skill comes next, answer every question in every grilling round (including the ones the code already answers), and drive each step by hand.

Autopilot keeps the methodology and automates the orchestration:

- **It answers what the repository can answer.** A Technical Decision Proxy settles technical questions from code, tests, docs and primary sources, with evidence. You get only the questions that change product behaviour, architecture, security, scope or cost.
- **It picks the shortest reliable path.** A one-line fix does not get a spec and a ticket graph; a migration does not get a one-paragraph plan.
- **It asks for one approval.** Every spec, ticket, decision, assumption, test seam and risk lands in one package. Nothing is implemented until you approve that exact revision.
- **It leaves the repo easier to work in.** Glossary terms, ADRs and a short project-context file are created and kept current, from verified changes only.

It adds no runtime, server, database or model routing. It is Markdown instructions plus two read-only shell helpers, and it uses whatever your agent harness already provides: subagents, background work, git worktrees.

## Install

Pick **one** route per agent. If you already have `mattpocock-skills` installed, uninstall it first, or you get every shared skill twice.

<details open>
<summary><strong>Claude Code</strong></summary>

```bash
claude plugin marketplace add ashkanRmk/autopilot
claude plugin install engineering-autopilot@engineering-autopilot
```

Update: `claude plugin marketplace update engineering-autopilot`, then `claude plugin update engineering-autopilot@engineering-autopilot`.
Uninstall: `claude plugin uninstall engineering-autopilot@engineering-autopilot`, then `claude plugin marketplace remove engineering-autopilot`.

</details>

<details>
<summary><strong>Codex</strong></summary>

```bash
codex plugin marketplace add ashkanRmk/autopilot
codex plugin add engineering-autopilot@engineering-autopilot
```

Update: `codex plugin marketplace upgrade engineering-autopilot`.
Uninstall: `codex plugin remove engineering-autopilot@engineering-autopilot`, then `codex plugin marketplace remove engineering-autopilot`.

</details>

<details>
<summary><strong>Other agents</strong> (skills.sh, manual updates, not yet tested by this project)</summary>

```bash
npx skills@latest add ashkanRmk/autopilot -a <agent>
```

Select every skill under `engineering/` and `productivity/`: `autopilot` reads its sibling skills and stops with a clear message if one is missing. Update with `npx skills@latest update`.

</details>

The plugin ships the `autopilot` skill and the 27 upstream engineering and productivity skills it composes, nothing from upstream's `misc/` or `in-progress/`. No per-repository setup: Autopilot onboards each repository on its first run.

## Quick start

In any repository, in your agent:

```text
/autopilot Users can export their invoices as CSV from the billing page. Same columns as the table, respects the current filters.
```

Autopilot scans the repo, configures it if needed, routes the request, investigates and grills, then stops with a package like this:

```text
Ready for approval: invoice CSV export (revision 1)
Recommendation: approve
Track: Feature, because it crosses the billing API and the billing page, no new architecture
Scope: in: CSV of the filtered invoice table / out: Excel, scheduled exports
Acceptance criteria: AC-1 ... AC-4
Settled from evidence: filters live in InvoiceQuery (src/billing/query.ts:12) ...
Assumptions to ratify: UTF-8 with BOM for Excel compatibility (reversible: one flag)
Tasks: 01 export endpoint, 02 page button (blocked by 01)
Baseline: npm test 214 passed; npm run typecheck clean
Execution plan: branch autopilot/invoice-csv-export, sequential, artifacts local
Package: .scratch/invoice-csv-export/

Reply approve to execute revision 1, or tell me what to change.
```

Reply `approve`. Autopilot implements test-first, reviews, repairs, verifies against the baseline, updates the glossary and project context, commits on `autopilot/invoice-csv-export`, and reports. It never pushes or merges for you.

Other forms: `/autopilot resume` continues an interrupted run; `/autopilot status` summarises active runs. With the Claude Code plugin you can also type `/engineering-autopilot:autopilot`.

## The lifecycle

```mermaid
flowchart TD
    A["/autopilot + request"] --> P0["0. Onboard repository<br/>scan, configure, project knowledge"]
    P0 --> P1["1. Route<br/>Quick, Bug, Feature or Complex"]
    P1 --> P2["2. Autonomous grilling<br/>Grill + Technical Decision Proxy"]
    P2 -->|material decisions| H["You decide<br/>one batched round"]
    H --> P2
    P2 --> P3["3. Prepare package<br/>plan or spec + tickets, baseline, digest"]
    P3 --> G{"Approval gate<br/>you approve revision N"}
    G -->|changes requested| P3
    G -->|approve| P4["4. Execute<br/>tdd, implement / implement-spec, worktrees"]
    P4 --> R["Review: code-review<br/>Repair: at most 2 attempts, then escalate"]
    R --> P5["5. Verify against baseline<br/>sync glossary, ADRs, project context"]
    P5 --> P6["6. Deliver<br/>report, local commits, branch ready"]
    R -.->|unresolvable| B["Blocked report<br/>branch and worktrees kept"]
```

Each phase loads only its own instructions, so a Quick run never reads the parallel-execution rules.

### Adaptive workflow selection

| Track | For | Path |
| --- | --- | --- |
| **Quick** | Small, clear, low-risk changes | Focused look, one-page plan, approval, test-first change, one review pass |
| **Bug** | Broken behaviour with an unknown cause | `diagnosing-bugs` builds a red feedback loop and ranks hypotheses in a disposable worktree before approval; the fix and regression test come after |
| **Feature** | New behaviour in one or a few modules | Grilling, spec, tracer-bullet tickets, approval, `tdd`, `code-review` |
| **Complex** | Architecture changes, migrations, greenfield, high uncertainty | Adds research, module design, prototypes when justified, a dependency graph, QA scenarios and parallel implementation |

The track can be upgraded when evidence shows more risk, and simplified before approval when it shows less.

### Autonomous grilling

Grilling still asks every question. What changes is who answers first. A fresh-context **Technical Decision Proxy** investigates each round and classes every answer:

| Class | Example | Who settles it |
| --- | --- | --- |
| Evidence-based | "Invoices are soft-deleted (`src/billing/repo.ts:88`)" | The proxy, citing the evidence |
| Established default | "Follow the existing `*.route.ts` handler pattern" | The proxy, citing the convention |
| Reversible assumption | "UTF-8 with BOM" | Proposed; you ratify it at approval |
| Human decision required | "Should exports include voided invoices?" | You, in one batched round with a recommendation |

The proxy never answers as you, never invents business rules, and treats conflicting sources as your decision. Rounds are bounded: one investigation round, one challenge round, three at most.

### The approval gate

Before approval Autopilot only reads, configures the repo's skill docs, writes preparation documents under `.scratch/<run>/`, runs baseline checks, and runs disposable experiments outside your working tree. The package is hashed; approval binds to that revision and digest, and execution re-checks it. Invoking `/autopilot` is not approval.

After approval it does not ask about routine choices. It pauses only for a material product, architecture, security, scope or irreversible decision the package did not cover.

### Onboarding and project knowledge

On its first run in a repository, Autopilot follows the upstream `setup-matt-pocock-skills` procedure without the questions: it infers the issue tracker (local Markdown when nothing reachable is configured), keeps existing config and user-written instructions, and repairs only what is missing. It writes:

| File | What |
| --- | --- |
| `AGENTS.md` or `CLAUDE.md` | One `## Agent skills` block (the existing file; `AGENTS.md` only when neither exists) |
| `docs/agents/issue-tracker.md`, `domain.md` | Upstream's per-repo skill config |
| `docs/agents/project-context.md` | Purpose, stack, architecture, commands, limitations; every claim cites a path; stamped with the commit it was verified at |
| `GLOSSARY.md` | Domain terms with evidence in the code, extended in place |

Later runs reuse this and refresh only the sections whose evidence changed since the stamped commit. Run artifacts live in `.scratch/<run>/`: the plan or spec, tickets, the decision ledger and a `state.md` used for resume.

### Parallel implementation

For a ticket graph, Autopilot follows upstream `implement-spec`: implementer subagents in their own git worktrees across the ready frontier, one integration branch, one merger at a time. It adds a default cap of two concurrent workers, serialises tickets that own the same files, lands shared contracts first, re-runs every ticket's tests itself instead of trusting reports, and isolates ports and test databases where tests need them. Without subagents or worktrees it runs the same graph sequentially.

## Examples

| Situation | You type | What Autopilot does |
| --- | --- | --- |
| Small change | `/autopilot Rename the "Save" button on the profile form to "Save changes"` | Quick: one-page plan, approval, test, change, self-review disclosed as such |
| Bug | `/autopilot Checkout totals are off by one cent for some EUR carts` | Bug: red feedback loop in a disposable worktree, ranked hypotheses, then the fix behind a regression test |
| Feature | `/autopilot Add CSV export to the invoices page` | Feature: grilling with the proxy, spec, tickets, `tdd`, `code-review` |
| Greenfield | `/autopilot A CLI that syncs Markdown notes to a static site` in an empty repo | Records your stated requirements, asks you to choose the stack (with a recommendation), scaffolds nothing until approval |
| Legacy code | `/autopilot Add VAT to the legacy invoice generator` | Records debt and missing tests as context, plans characterization tests first, preserves existing behaviour |
| Migration | `/autopilot Move session storage from Redis to Postgres` | Complex: research, ADR candidates, expand-contract tickets, parallel workers where the graph allows |
| Interrupted work | `/autopilot resume` | Reconciles `state.md` with git, treats interrupted workers as unfinished, re-runs merged tickets' tests, continues |

## Compatibility and limitations

| Capability | Used for | Without it |
| --- | --- | --- |
| Skill invocation (Skill tool) | Calling model-invoked skills such as `tdd`, `code-review` | Required |
| Subagents with fresh context | Independent proxy, reviewers, implementers | Same work in one session; Autopilot says independence was lost |
| Background subagents | Parallel implementers | Tickets run one after another |
| Git worktrees | Isolated implementers; working beside uncommitted changes | Sequential work on one branch |
| `bash`, `git` | The scan, package digest, all version control | Required |

Tested so far: plugin install and skill discovery on Claude Code and Codex from a local marketplace, the helper scripts on disposable repositories, and real Claude Code runs. [docs/autopilot/validation.md](docs/autopilot/validation.md) lists exactly what was run and what was not.

Known limitations:

- **The rules are instructions, not enforcement.** The approval gate, git safety and repair bounds are followed by the model; the host's permission system is the only hard control. Keep your harness's permission prompts on for anything you would not want run unattended.
- **User-invoked upstream skills are followed, not invoked.** Harnesses do not let one skill invoke a user-invoked skill, so Autopilot reads and follows `to-spec`, `to-tickets`, `implement`, `implement-spec`, `setup-matt-pocock-skills` and `wayfinder` by reference. See [ADR 0003](.agents/adr/0003-autopilot-follows-user-invoked-skills-by-reference.md).
- **Remote work is opt-in.** Specs and tickets stay local even when the repo uses GitHub or GitLab issues, until you authorise publishing.
- Worktrees do not copy ignored files (dependencies, `.env`); tests that need them run where they exist, or are reported as a verification limit.

## Included skills

Every upstream skill remains usable on its own, exactly as upstream documents it.

**User-invoked** (you type them)

- **[autopilot](./skills/engineering/autopilot/SKILL.md)**: Describe a change once, approve one package, get verified commits. Runs the skills below end to end.
- **[ask-matt](./skills/engineering/ask-matt/SKILL.md)**: Ask which skill or flow fits your situation.
- **[grill-with-docs](./skills/engineering/grill-with-docs/SKILL.md)**: Grilling session that also updates `GLOSSARY.md` and ADRs inline.
- **[triage](./skills/engineering/triage/SKILL.md)**: Move issues through a state machine of triage roles.
- **[improve-codebase-architecture](./skills/engineering/improve-codebase-architecture/SKILL.md)**: Find deepening opportunities and grill through the one you pick.
- **[setup-matt-pocock-skills](./skills/engineering/setup-matt-pocock-skills/SKILL.md)**: Configure a repo's issue tracker, triage labels and domain doc layout, interactively.
- **[to-spec](./skills/engineering/to-spec/SKILL.md)**: Turn the conversation into a spec on the issue tracker.
- **[to-tickets](./skills/engineering/to-tickets/SKILL.md)**: Break a plan or spec into tracer-bullet tickets with blocking edges.
- **[implement](./skills/engineering/implement/SKILL.md)**: Build a spec or ticket with `tdd`, then `code-review`.
- **[implement-spec](./skills/engineering/implement-spec/SKILL.md)**: Build a whole spec on one integration branch with parallel implementer subagents.
- **[wayfinder](./skills/engineering/wayfinder/SKILL.md)**: Chart and resolve a map of decision tickets for work too big for one session.
- **[retro](./skills/engineering/retro/SKILL.md)**: Suggest improvements to the agent's environment after a session.
- **[grill-me](./skills/productivity/grill-me/SKILL.md)**: A relentless interview to sharpen a plan, with no repo.
- **[handoff](./skills/productivity/handoff/SKILL.md)**: Compact the conversation into a handoff document.
- **[teach](./skills/productivity/teach/SKILL.md)**: Learn a concept over several sessions.
- **[to-questionnaire](./skills/productivity/to-questionnaire/SKILL.md)**: Turn a decision you can't answer into a questionnaire for someone who can.
- **[wait-what](./skills/productivity/wait-what/SKILL.md)**: Re-pitch a message that didn't land.

**Model-invoked** (the agent can reach for them)

- **[tdd](./skills/engineering/tdd/SKILL.md)**: Red-green-refactor, one vertical slice at a time.
- **[diagnosing-bugs](./skills/engineering/diagnosing-bugs/SKILL.md)**: Feedback loop, reproduce, hypothesise, instrument, fix, regression-test.
- **[code-review](./skills/engineering/code-review/SKILL.md)**: Standards and Spec review of a diff, in parallel subagents.
- **[domain-modeling](./skills/engineering/domain-modeling/SKILL.md)**: Sharpen the domain language; maintain `GLOSSARY.md` and ADRs.
- **[codebase-design](./skills/engineering/codebase-design/SKILL.md)**: Deep-module vocabulary: interfaces, seams, depth.
- **[research](./skills/engineering/research/SKILL.md)**: Primary-source research into a cited Markdown file.
- **[prototype](./skills/engineering/prototype/SKILL.md)**: Throwaway code that answers one design question.
- **[pr](./skills/engineering/pr/SKILL.md)**: The shape of a pull request body.
- **[wizard](./skills/engineering/wizard/SKILL.md)**: A bash wizard for steps only a human can do.
- **[grilling](./skills/productivity/grilling/SKILL.md)**: The interview primitive behind every grilling skill.
- **[writing-for-agents](./skills/productivity/writing-for-agents/SKILL.md)**: Writing skills and agent instruction files.

## Documentation

- [Architecture](docs/autopilot/architecture.md): how Autopilot composes the skills, its files, and its boundaries
- [Skill page](docs/engineering/autopilot.md): when to reach for `/autopilot` and common questions
- [Validation](docs/autopilot/validation.md): what was tested, how, and what was not
- [Upstream sync](docs/autopilot/upstream-sync.md): taking in upstream changes, and every intentional divergence
- [Contributing](CONTRIBUTING.md) and [scope](SCOPE.md)

## Attribution and license

The engineering methodology and 27 of the 28 shipped skills are the work of Matt Pocock and the contributors to [mattpocock/skills](https://github.com/mattpocock/skills), used under the MIT license; their copyright notice is kept in [LICENSE](LICENSE). The `pr` skill credits its own origin in [CREDITS.md](skills/engineering/pr/CREDITS.md). Engineering Autopilot adds the `autopilot` skill, its checks and these docs, under the same [MIT license](LICENSE).
