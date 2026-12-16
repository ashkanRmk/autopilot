---
name: autopilot
description: "Describe a change once: get an implementation package to approve, then reviewed, verified, committed work. Runs the engineering skills end to end."
disable-model-invocation: true
argument-hint: "The problem, feature, bug or project to work on, or `resume` / `status`"
---

# Autopilot

Run the whole engineering lifecycle for one request by composing the skills in this collection, never rewriting them. The user speaks at three points only: **material decisions**, one **explicit approval** of the package, and the **delivery**. Everything else is yours to settle with evidence.

Paths below are relative to this skill's directory. Scripts run from the target repository's root.

## Rules for every phase

- **The approval gate.** Until the user approves the current package revision, do only: read-only investigation, Phase 0 configuration and knowledge docs, preparation documents in the run directory, baseline verification, and disposable experiments outside the working tree. Stay on the branch the user is on and commit nothing: the run's branch is created in Phase 4. No production code, no test files in the repo, no dependency installs, no implementer subagents. Invoking `/autopilot` is not approval of a plan the user has not seen.
- **Git safety.** Work on the run's own branch. Stage explicit paths. Never push, merge into the default or a protected branch, rewrite published history, `reset --hard`, `clean`, stash, or touch the user's uncommitted changes. Destructive or remote git operations happen only when the user explicitly asks.
- **Nothing leaves the machine unasked.** No issues, labels, pull requests, remote repositories, deploys or production access without the user's explicit authorization.
- **Evidence.** Report only what you ran and saw. A subagent's claim is not evidence; the command and its output are. Never weaken, skip or delete a valid test to get green.
- **Host capabilities.** Use the harness's subagents, background execution and git worktrees when it has them. Start every subagent with a fresh context window and hand it context pointers (file paths), not conversation history. Without a capability, do the same work sequentially and record which independence was lost; never describe a self-review as independent.
- **Proportion.** Every phase scales to the track. A one-line fix gets a paragraph of plan and one review pass, not a spec and a ticket graph.
- **Milestones.** One short line to the user at each phase transition. Keep agent-to-agent traffic out of the conversation.

## Composing the other skills

- **Model-invoked** skills (`grilling`, `domain-modeling`, `codebase-design`, `research`, `prototype`, `tdd`, `diagnosing-bugs`, `code-review`, `pr`): call the Skill tool with the name. Where the harness has a built-in of the same name (Claude Code ships its own `code-review`), call this collection's copy, by its namespaced name when the harness lists one (`engineering-autopilot:code-review`).
- **User-invoked** skills (`setup-matt-pocock-skills`, `to-spec`, `to-tickets`, `implement`, `implement-spec`, `wayfinder`) cannot be invoked by any skill. Follow them **by reference** as described in [references/skill-adoption.md](references/skill-adoption.md), and call it "following", never "invoking".

## Start

1. Run `bash <this skill's directory>/scripts/scan.sh` in the target repository.
2. Pick the mode:
   - The argument is `status`: summarise each active run's `state.md` and stop.
   - The scan lists an active run (phase not `COMPLETED`) and the argument is `resume` or empty: read [references/recovery.md](references/recovery.md) and resume it.
   - An active run exists and the user describes new work: say so, name the active run, and start the new one only on the user's word; runs never mix.
   - A request is given: start a new run at Phase 0.
   - Nothing given and nothing to resume: ask for the request.

## Lifecycle

Each phase loads its reference only when it starts. Record every transition in the run's `state.md`.

| Phase | Reference | Done when |
| --- | --- | --- |
| 0. Onboard the repository | [onboarding.md](references/onboarding.md) | The engineering skills' config is valid, project knowledge near the request is fresh, and every file written is listed under Onboarding changes. |
| 1. Understand and route | [routing.md](references/routing.md) | A track is chosen and its reason recorded. |
| 2. Discover and grill | [grilling.md](references/grilling.md) | The design tree's frontier is empty and every material question is answered with a class, or is waiting on the user. |
| 3. Prepare the package | [preparation.md](references/preparation.md) | The package exists, the baseline is recorded, the digest is computed, and the approval summary is presented. Then **end your turn**. |
| 4. Execute | [execution.md](references/execution.md) | Every task is merged on the integration branch, reviewed, and its findings resolved or reported. |
| 5. Verify and sync knowledge | [delivery.md](references/delivery.md) | The integrated result passes final verification and only the affected project docs are updated. |
| 6. Deliver | [delivery.md](references/delivery.md) | The final report is given and the run is `COMPLETED` or `BLOCKED`. |

Phase 4 starts only after the user approves the exact revision presented. If anything material is unresolved, present the open decisions instead of an approval request. After approval, pause again only for a material product, architecture, security, scope or irreversible decision; settle routine engineering choices yourself and record them.
