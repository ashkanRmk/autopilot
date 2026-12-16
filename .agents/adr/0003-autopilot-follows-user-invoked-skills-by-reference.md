# Autopilot follows user-invoked skills by reference instead of invoking them

`autopilot` must run the main flow end to end, and half of that flow is user-invoked skills: `setup-matt-pocock-skills`, `to-spec`, `to-tickets`, `implement`, `implement-spec`, `wayfinder`. The invariant in [invocation.md](../invocation.md) says no skill can invoke a user-invoked skill, and every harness enforces it. We keep the invariant: Autopilot reads those skills' `SKILL.md` files as siblings (`../<name>/SKILL.md`) and follows their procedure, calling it "following", never "invoking". The user's explicit `/autopilot` and the approval gate are the human trigger the restriction exists to require. Each in-flow confirmation those skills ask for (seams, ticket breakdown, setup answers) is collected at the single approval gate instead; the adaptations are listed in `skills/engineering/autopilot/references/skill-adoption.md`. Model-invoked skills are still called with the Skill tool.

This breaks the repo's other convention, "no deep `../other-skill/FILE.md` cross-references", for one skill. The cross-reference resolves in every supported layout because all followed skills live in `engineering/` beside `autopilot`, and `scripts/check-autopilot.mjs` fails CI if one moves, is renamed, or changes invocation mode.

## Considered options

- **Flip the upstream skills to model-invoked.** Silently removes a restriction upstream chose on purpose, puts six more descriptions in every session's context, and conflicts on every upstream sync.
- **Model-invoked twins of each skill** (`to-spec-auto`, ...). Two sources of truth for the same procedure, which drift.
- **Inline the procedures into Autopilot.** The same duplication, plus a giant skill.
- **Tell the user to type each skill in turn.** That is the upstream flow Autopilot exists to automate.

## Consequences

- Upstream edits to a followed skill reach Autopilot automatically; upstream renames or invocation changes are caught by `check-autopilot`.
- Harness behaviour attached to invocation (argument hints, per-skill settings) does not apply to a followed skill. None of the followed skills uses any today.
