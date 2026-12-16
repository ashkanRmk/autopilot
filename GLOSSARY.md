# Engineering Autopilot

A collection of agent skills (slash commands and behaviors) loaded by coding agents: the upstream engineering skills, organized into buckets and consumed by per-repo configuration emitted by `/setup-matt-pocock-skills`, plus the `autopilot` skill that orchestrates them.

## Language

**Issue tracker**:
The tool that hosts a repo's issues: GitHub Issues, Linear, a local `.scratch/` markdown convention, or similar. Skills like `to-tickets`, `to-spec`, and `triage` read from and write to it.
_Avoid_: backlog manager, backlog backend, issue host

**Issue**:
A single tracked unit of work inside an **Issue tracker**: a bug, task, spec, or slice produced by `to-tickets`.
_Avoid_: ticket (use only when quoting external systems that call them tickets, or for a **Decision ticket**, see below)

**Decision ticket**:
A `wayfinder` unit: a child **Issue** of a `wayfinder:map` holding a *question* whose resolution is a decision, not a slice of a build to execute. The **decision** qualifier is what keeps it distinct from an implementation ticket; `wayfinder` introduces the term, then uses "ticket".

**Triage role**:
A canonical state-machine label applied to an **Issue** during triage (e.g. `needs-triage`, `ready-for-afk`). Each role maps to a real label string in the **Issue tracker** via `docs/agents/triage-labels.md`.

### Autopilot

**Run**:
One execution of `autopilot` for one request, from onboarding to delivery, with its own directory under `.scratch/` and one **Run state**.
_Avoid_: session, job, pipeline

**Run state**:
The `state.md` file of a **Run**: its phase, approval, tasks and verification evidence. What resume reads.

**Track**:
The route a **Run** takes through the lifecycle, chosen by risk and uncertainty: Quick, Bug, Feature or Complex.
_Avoid_: workflow, mode, lane

**Package**:
Everything a **Run** prepares for approval: the plan or spec, the tickets and the decision ledger. Frozen once approved.
_Avoid_: plan (that is one file in it), proposal

**Approval gate**:
The single point where the user approves one revision of the **Package**; nothing is implemented before it.

**Technical Decision Proxy**:
The role that answers grilling questions from evidence before they reach the user, and classes each answer. Never speaks as the user.
_Avoid_: answerer, oracle

**Answer class**:
How a **Technical Decision Proxy** answer was settled: evidence-based, established default, reversible assumption, or human decision required.

**Following** (a skill):
Reading a user-invoked skill's `SKILL.md` and carrying out its procedure, as `autopilot` does where invocation is impossible.
_Avoid_: invoking, calling (those mean the Skill tool)

## Relationships

- An **Issue tracker** holds many **Issues**
- An **Issue** carries one **Triage role** at a time
- A **Decision ticket** is an **Issue** (a child of a `wayfinder:map`)
- A **Run** follows one **Track** and has one **Run state**; its **Package** passes the **Approval gate** at most once per revision

## Flagged ambiguities

- "backlog" was previously used to mean both the *tool* hosting issues and the *body of work* inside it. Resolved: the tool is the **Issue tracker**; "backlog" is no longer used as a domain term.
- "backlog backend" / "backlog manager". Resolved: collapsed into **Issue tracker**.
