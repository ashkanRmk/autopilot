# Phase 0: onboard the repository

Leave the repository configured for the engineering skills, and leave yourself a compact, evidence-based picture of it. Onboarding is **idempotent**: on an onboarded repo with fresh knowledge it writes nothing. Each run adds only what is missing or stale.

Create the run directory first (`.scratch/<slug>/`, slug rules in [preparation.md](preparation.md)) and start its `state.md` from the template in [recovery.md](recovery.md), phase `ONBOARDING`. Every file this phase writes or edits goes under its **Onboarding changes**.

## 1. Classify the repository

Read the scan output. A file's presence is a signal, not proof: open `docs/agents/issue-tracker.md` and check it names a tracker this repo can reach; open the glossary and check it is a glossary. Record every condition that applies:

| Condition | Signals | What changes |
| --- | --- | --- |
| Not a git repository | scan says so | `git init` (local, reversible). Record it. |
| Greenfield | No source beyond README, LICENSE and config | Section 5. |
| Existing | Source, manifests, tests | Sections 2 to 4, depth set by the request. |
| Legacy | Thin or no tests, failing baseline, no CI, docs that contradict the code, long-unchanged areas the request touches | Section 6 as well. |
| Partially configured | Some of: the `## Agent skills` block, `docs/agents/issue-tracker.md`, `docs/agents/domain.md` | Repair only the missing or invalid pieces. |
| Onboarded | All of the above, valid | Validate, then move on. |
| Outdated knowledge | `project-context.md` verified at a commit whose evidence paths changed since | Refresh only the affected sections (section 3). |
| Monorepo | Workspace config, several package manifests | Detect per package; one domain context unless section 4 finds real bounded contexts. |
| Several domain contexts | `GLOSSARY-MAP.md`, or distinct glossaries per area | Use the multi-context layout as it exists. |
| Legacy doc conventions | `CONTEXT.md` / `CONTEXT-MAP.md` as glossary, `docs/decisions/`, `docs/architecture/` | Read and extend them in place. Renames (setup's `git mv` offer) are listed as an assumption, never executed. |
| Uncommitted changes | Dirty files in the scan | Record them. Phase 4 keeps them untouched ([execution.md](execution.md)). |
| Interrupted run | An active run in the scan | [recovery.md](recovery.md). |

## 2. Configure the engineering skills

Follow `setup-matt-pocock-skills` by reference ([skill-adoption.md](skill-adoption.md)): explore as written, then answer its questions without the user.

- **A. Issue tracker.** A valid existing `docs/agents/issue-tracker.md` wins. Otherwise: a GitHub remote that `gh repo view` reaches means GitHub; a GitLab remote that `glab repo view` reaches means GitLab; anything else means local markdown. Recording a remote tracker writes one doc and nothing else: no issue, label or comment goes to the remote without the user's authorization, and the run's own artifacts stay local either way.
- **B. Triage labels.** Only when `triage` is installed. Keep the defaults and write `docs/agents/triage-labels.md`. Create no labels on the remote; say so in the approval summary.
- **C. Domain docs.** Single-context, unless section 4 finds several real bounded contexts; then multi-context, listed as a reversible assumption.
- **Instruction file.** Edit `CLAUDE.md` if it exists, else `AGENTS.md` if it exists. If neither exists, create `AGENTS.md` and list it as a reversible assumption (setup would have asked). Update an existing `## Agent skills` block in place, leave every other section as the user wrote it, and never create a second block.

Write from setup's seed templates. Then add one line under the block, once:

```markdown
### Project context

Stack, architecture, commands and known limitations. See `docs/agents/project-context.md`.
```

## 3. Engineering knowledge

`docs/agents/project-context.md` is the one engineering-knowledge file Autopilot owns. Reuse before writing: where the README, an architecture doc or an ADR already covers a topic, link it instead of restating it. Keep the file under about 80 lines.

```markdown
# Project context

<!-- autopilot: verified-at <full commit sha> <YYYY-MM-DD> -->

## Purpose
## Stack
## Architecture and module boundaries
## Persistence, integrations and communication
## Build, test and verification commands
## Conventions
## Known limitations
## Deeper docs
```

- Cite evidence for every claim: a path, a symbol, or a manifest key (`package.json` `scripts.test`). Mark anything inferred `(inferred)`. Drop a heading that has nothing true to say.
- Start high level (manifests, README, top-level layout, CI, one representative module and its tests), then deepen only around the request. Do not read every source file.
- On a large codebase, hand discovery to one fresh-context exploration subagent: give it the scan output and the request, and ask for findings with evidence paths, read-only.
- **Freshness.** The `verified-at` comment is the whole mechanism. On a later run, intersect `git diff --name-only <sha>..HEAD` with the paths the file cites, the manifests and the CI config, and re-verify only the sections whose evidence changed. Move the sha forward once they are verified. If the sha is no longer in history, re-verify the sections near the request.

## 4. Domain knowledge

Call the Skill tool with "domain-modeling" for the glossary format, the file layout and the ADR bar, then:

- Add only terms with evidence: named consistently in code, tests, API contracts or existing docs. Cover the terms the request touches and the core entities around them, not a catalogue.
- Write a term used with two meanings, or code that contradicts a doc, under a `## Flagged ambiguities` heading in the glossary, quoting both sides.
- Terms that arrive with the request stay in the run's `decisions.md` as proposed until delivery promotes the ones the code adopted ([delivery.md](delivery.md)).
- Extend an existing glossary in place, whatever it is called. Bounded contexts are real only when the code shows separate models with their own language (separate packages owning different meanings of one word); a monorepo alone is not one.

## 5. Greenfield

- Record what the user stated as confirmed requirements in `decisions.md`; everything else is an assumption.
- Stack, architecture style, persistence and hosting are **Human decision required** unless the request fixes them. Recommend, never pick silently.
- `project-context.md` carries the stated purpose and writes "Not decided yet" elsewhere until delivery fills it in.
- Scaffold nothing and install nothing before approval.

## 6. Legacy

- Under **Known limitations**, record what you find near the request: undocumented behaviour, debt, missing or unreliable tests, baseline failures, fragile integrations.
- Describe the architecture you observe. The architecture you would prefer belongs in the run's `decisions.md`, not in project knowledge.
- Debt is context, not scope. Plan characterization tests in Phase 3 where the change touches untested behaviour.

## Done when

- The tracker and domain docs exist and are valid, and the `## Agent skills` block appears exactly once.
- `project-context.md` exists and its sections near the request are verified at the current commit.
- The glossary holds the evidenced terms the request touches.
- Every file written or edited is listed under **Onboarding changes** in `state.md`.
