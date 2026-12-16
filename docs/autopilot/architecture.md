# Architecture

Engineering Autopilot is one orchestration skill on top of an unchanged collection of upstream skills. All of its behaviour is Markdown instructions read by the agent, plus two read-only shell helpers. There is no runtime of its own.

## Layers

| Layer | Where | Changes with |
| --- | --- | --- |
| Upstream skills | `skills/engineering/*`, `skills/productivity/*` except `autopilot` | Upstream syncs only |
| Orchestration | `skills/engineering/autopilot/` | This project |
| Compatibility | `ask-matt` routing entry, bucket README entry, plugin manifest, `scripts/check-autopilot.mjs` | This project, kept minimal |
| Project docs | `README.md`, `docs/autopilot/`, `docs/engineering/autopilot.md`, `CONTRIBUTING.md`, `SCOPE.md` | This project |

## The skill

```text
skills/engineering/autopilot/
  SKILL.md                    entry point: rules, modes, the phase table (always loaded on /autopilot)
  agents/openai.yaml          Codex metadata, implicit invocation off
  references/
    skill-adoption.md         how user-invoked skills are followed, and each adaptation
    onboarding.md             Phase 0: classify, configure, project knowledge
    routing.md                Phase 1: the four tracks
    grilling.md               Phase 2: Grill and Technical Decision Proxy, answer classes
    preparation.md            Phase 3: the package, baseline, digest, approval summary
    execution.md              Phase 4: branch, sequential and parallel paths, review, repair
    delivery.md               Phases 5 and 6: verification, knowledge sync, report
    recovery.md               state.md template, phases, resume
  scripts/
    scan.sh                   read-only repository scan (git, config, docs, manifests, CI, runs)
    package-digest.sh         sha256 over the package files, which approval binds to
```

`SKILL.md` is about 60 lines and holds what every phase needs. Each reference loads only when its phase starts (**progressive disclosure**), so a Quick run never reads the parallel-execution rules.

`autopilot` is **user-invoked** (`disable-model-invocation: true`): it runs only when a person types it, so it adds no description to every session's context, and the agent never starts a multi-phase run on its own.

## How it composes the upstream skills

| Phase | Called with the Skill tool (model-invoked) | Followed by reference (user-invoked) |
| --- | --- | --- |
| 0. Onboard | `domain-modeling` | `setup-matt-pocock-skills` |
| 1. Route | | `ask-matt` (as the map), `wayfinder` (chart mode, rare) |
| 2. Grill | `grilling`, `domain-modeling`, `research`, `prototype`, `codebase-design`, `diagnosing-bugs` (Bug track, phases 1 to 4) | |
| 3. Prepare | | `to-spec`, `to-tickets` |
| 4. Execute | `tdd`, `diagnosing-bugs` (phases 5 and 6), `code-review` | `implement`, `implement-spec` |
| 5 and 6. Deliver | `domain-modeling`, `pr` (only when asked for a PR) | `retro` is suggested, not run |

No skill can invoke a user-invoked skill, so Autopilot reads those `SKILL.md` files and follows them, with each mid-flow confirmation moved to the approval gate. [ADR 0003](../../.agents/adr/0003-autopilot-follows-user-invoked-skills-by-reference.md) records why, and `npm run check-autopilot` fails if a composed skill disappears, moves, or changes invocation mode.

The one scheduler for parallel work is upstream `implement-spec`. Autopilot only adds constraints to it: a concurrency cap of two, file ownership, contracts first, verified reports, a repair bound.

## Files Autopilot writes in a target repository

| Path | Lifetime | Purpose |
| --- | --- | --- |
| `AGENTS.md` or `CLAUDE.md` `## Agent skills` block | Permanent | Upstream setup's pointers, plus a `### Project context` pointer |
| `docs/agents/issue-tracker.md`, `domain.md`, `triage-labels.md` | Permanent | Upstream setup's per-repo config |
| `docs/agents/project-context.md` | Permanent | Engineering knowledge: stack, architecture, commands, limitations, each with evidence; a `verified-at` commit stamp drives incremental refresh |
| `GLOSSARY.md`, ADRs | Permanent | Domain knowledge in upstream `domain-modeling` format; only verified, adopted terms and decisions |
| `.scratch/<run>/plan.md` or `spec.md` + `issues/` | Per run | The package; frozen after approval |
| `.scratch/<run>/decisions.md` | Per run | The grilling ledger, with each answer's class and evidence |
| `.scratch/<run>/state.md` | Per run | Phase, approval (revision, digest, words), tasks, baseline, verification evidence, log |

Three kinds of knowledge stay apart: **domain** (glossary, ADRs), **engineering** (`project-context.md`), and **task** (`.scratch/<run>/`). Task knowledge reaches the permanent docs only through delivery's knowledge sync, after verification.

`.scratch/<run>/` is the upstream local tracker's feature directory, so the upstream skills' own paths (`spec.md`, `issues/NN-slug.md`) apply unchanged.

## State machine

```text
ONBOARDING -> PREPARING -> WAITING_FOR_DECISIONS <-> PREPARING -> WAITING_FOR_APPROVAL
WAITING_FOR_APPROVAL -> PREPARING (changes) | EXECUTING (approved revision)
EXECUTING -> REVIEWING -> VERIFYING -> COMPLETED
EXECUTING .. VERIFYING -> BLOCKED
```

On resume, git wins over `state.md`: branches, worktrees and commits are reconciled first, interrupted workers count as unfinished, and merged work is re-tested before anything new starts.

## Host capabilities and fallback

Autopilot names capabilities in plain terms (subagent, background, worktree, Skill tool) and uses whatever the harness provides. Without subagents, the proxy, reviewers and implementers run in the orchestrating session, and the run records which independence was lost. Without worktrees or background execution, ticket graphs run sequentially. It never invents an API the host lacks.

## What is enforced, and what is not

| Behaviour | Mechanism |
| --- | --- |
| Approval binds to the reviewed package | `package-digest.sh`, re-checked before execution and on resume |
| Composed skills exist with the expected invocation mode | `check-autopilot.mjs` in CI |
| No implementation before approval, no destructive or remote git, bounded repair, honest reporting | Instructions only. The host's permission system is the hard control. |

## Out of scope by design

A workflow engine, a server, a database or vector store, an MCP server, model or provider routing, quota or account handling, a custom harness, a dashboard. See [SCOPE.md](../../SCOPE.md).
