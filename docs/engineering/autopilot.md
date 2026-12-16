## What it does

`autopilot` runs the whole engineering lifecycle for one request: it onboards the repository, routes the request, grills it, prepares a spec or plan with tickets, and after your approval builds it test-first, reviews it, repairs what review finds, verifies it against a baseline, updates the project's glossary and context, and commits on a local branch.

It asks you for exactly one approval, of one complete package, and only the questions the repository cannot answer. A **Technical Decision Proxy** settles the rest from code, tests and docs, citing its evidence, and everything it assumed is listed for you to ratify at the **approval gate**. Nothing is implemented before that gate, and nothing is pushed after it.

## When to reach for it

You invoke this by typing `/autopilot` with a description of the work, and the agent won't reach for it on its own.

| Your situation | Reach for |
| --- | --- |
| You want the work done and would rather approve a package than drive each step | `/autopilot <request>` |
| A run was interrupted (closed session, crash, a blocker you have since cleared) | `/autopilot resume` |
| You want to steer every phase yourself, or only one phase | The individual skills: [grill-with-docs](https://aihero.dev/skills-grill-with-docs), [to-spec](https://aihero.dev/skills-to-spec), [to-tickets](https://aihero.dev/skills-to-tickets), [implement](https://aihero.dev/skills-implement) |
| The effort is too foggy to specify in one session | Autopilot recommends [wayfinder](https://aihero.dev/skills-wayfinder) and charts the map, then stops |

## Prerequisites

- **A git repository**, or an empty directory it may `git init`.
- **A [harness](https://www.aihero.dev/ai-coding-dictionary/harness) that runs skills and shell commands.** [Subagents](https://www.aihero.dev/ai-coding-dictionary/subagent) and git worktrees make the proxy and the review independent and the build parallel; without them the run is sequential and says what independence it lost.
- **The whole collection installed**, because Autopilot reads its sibling skills. The plugin install does this.

It writes into the repository: `docs/agents/` (skill config and `project-context.md`), a `## Agent skills` block in `AGENTS.md` or `CLAUDE.md`, `GLOSSARY.md` and ADRs, and one run directory per request under `.scratch/`.

## Tracks

Autopilot picks the **shortest reliable track** for the request:

- **Quick**: small, clear, low risk. A one-page plan and one review pass.
- **Bug**: a red feedback loop and ranked hypotheses before approval, the fix behind a regression test after.
- **Feature**: grilling, spec, tracer-bullet tickets, `tdd`, `code-review`.
- **Complex**: adds research, module design, prototypes, a dependency graph, QA scenarios and parallel implementation.

## Common questions

**Is invoking `/autopilot` the approval?**

No. The run stops after preparation and shows the package: scope, acceptance criteria, decisions, assumptions, tasks, test seams, baseline results and risks. Only a reply approving that revision starts implementation. Ask for changes and you get a new revision to approve.

**How is this different from running grill-with-docs, to-spec, to-tickets and implement myself?**

Those are the same steps, and Autopilot follows them. What changes is who orchestrates and who answers: you no longer remember the next step, and the questions the code answers never reach you. The cost is the same as with [implement-spec](https://aihero.dev/skills-implement-spec): you read the result at the end rather than each step as it happens.

**Does it push, open pull requests or file issues?**

Not unless you ask. Specs and tickets stay in `.scratch/` even when your tracker is GitHub, and the run ends on a local `autopilot/<run>` branch. Ask for a pull request at delivery and it opens one with a body shaped by [pr](https://aihero.dev/skills-pr).

**What does it do with my uncommitted changes?**

Nothing. It records them and, when your tree is dirty, builds on its own branch in a separate worktree so your files are never touched.

## It's working if

- You answer a handful of real decisions, not a long interview about things your code already shows.
- The approval summary lists the assumptions it made, each with how to undo it.
- No source file changes before you reply "approve".
- The delivery report shows a command and a result for every acceptance criterion, and names anything left unverified.
- The second run in the same repo skips onboarding and goes straight to your request.

## Where it fits

`autopilot` is the whole main chain in one command, run on your behalf:

```txt
setup-matt-pocock-skills → grill-with-docs → to-spec → to-tickets → implement / implement-spec → code-review
```

Its closest neighbours are [implement-spec](https://aihero.dev/skills-implement-spec), which it uses as the scheduler for parallel work, and [ask-matt](https://aihero.dev/skills-ask-matt), the router over the whole set when you want to pick the steps yourself. The design and its limits are in [the architecture doc](https://github.com/ashkanRmk/autopilot/blob/main/docs/autopilot/architecture.md).
