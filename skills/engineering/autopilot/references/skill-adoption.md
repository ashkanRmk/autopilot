# Following user-invoked skills by reference

The user-invoked skills carry `disable-model-invocation: true` (and `allow_implicit_invocation: false` for Codex). The Skill tool cannot reach them, from Autopilot or anything else, and Autopilot keeps that restriction exactly as it is.

At the step that needs one, read its `SKILL.md` and **follow** its procedure, with the adaptations below. This is **adoption**, not invocation: the harness has not loaded the skill, so nothing it does on invocation (argument hints, per-skill settings) applies. Write "following to-spec" in narration and in `state.md`, never "invoked to-spec".

The user authorises this once, by invoking `/autopilot` and later approving the package. The approval gate is where every confirmation these skills would have asked for mid-flow is gathered.

## Locating a skill

The skills ship together, as siblings of this one: `../<name>/SKILL.md` from this skill's directory resolves in the plugin layout and in flat installs (skills.sh, Gemini CLI). If it does not resolve, search the harness's skill directories for `<name>/SKILL.md`. Read the whole file, and any file it points at for the step you are on (setup's seed templates, for one).

A missing skill means an incomplete installation. Stop at the current phase and report which skill is missing and how to reinstall the collection. Never rebuild a procedure from memory.

## Adaptations

Each adaptation replaces an in-conversation confirmation with the approval gate, or keeps an external effect local. Every other line of the procedure stands.

| Skill | Phase | Adaptation |
| --- | --- | --- |
| `setup-matt-pocock-skills` | 0 | Explore exactly as written. Answer sections A to C from evidence and the defaults in [onboarding.md](onboarding.md) instead of asking. Show the result as Onboarding changes in the approval summary. Create no remote labels and wire no remotes. |
| `to-spec` | 3 | The seams go into the package instead of a mid-step check. Write the spec to `.scratch/<slug>/spec.md` (the local tracker's spec path). Publish to a remote tracker only after approval, and only when the user authorised publishing. |
| `to-tickets` | 3 | Step 4's quiz is the approval gate. Write one file per ticket under `.scratch/<slug>/issues/` with the local template, whatever tracker the repo uses; remote publishing follows the same rule as the spec. |
| `implement` | 4 | Commit to the run's integration branch, not the branch the user was on. The seams are the approved ones. |
| `implement-spec` | 4 | It stays the scheduler. Autopilot adds constraints only: concurrency cap, file ownership, verification of reports, repair bound ([execution.md](execution.md)). Its draft-PR steps run only when the user authorised a PR. |
| `wayfinder` | 1, 3 | Only its "Chart the map" mode, on the local tracker, and only when routing finds the effort cannot be specified in one run. Its HITL tickets stay HITL: the Technical Decision Proxy never resolves a grilling or prototype ticket. |
| `grill-with-docs` | 2 | Its whole body is "grilling + domain-modeling": call those two model-invoked skills directly. |
| `ask-matt` | 1 | Read it as the routing map behind the tracks; never present it to the user. |
| `retro` | 6 | Not run. Suggest `/retro` in the delivery report. |

## Model-invoked skills that ask the user

Some model-invoked skills ask the user as part of their discipline: `grilling` waits on each round, `tdd` confirms seams, `domain-modeling` challenges terms, `diagnosing-bugs` shows its hypotheses. Inside Autopilot those questions go to the Technical Decision Proxy first ([grilling.md](grilling.md)), and their confirmations ride on the approval gate. A question classed **Human decision required** still goes to the user.
