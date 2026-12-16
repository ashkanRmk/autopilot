# Scope

Engineering Autopilot is **one orchestration skill** over an unchanged copy of the upstream engineering skills. Its value is methodology and orchestration, not infrastructure.

## In scope

- How `/autopilot` onboards a repository, routes a request, grills, prepares the package, gates on approval, executes, reviews, repairs, verifies, keeps project knowledge current, and resumes.
- Its read-only helper scripts and the checks that keep its composition of upstream skills correct.
- Installation of the whole collection from this repository.
- Fixes for a real failure observed in a real run. A hypothetical improvement needs a session where its absence went wrong.

## Out of scope

- **Infrastructure**: a workflow engine or orchestration runtime, a backend service, a dashboard, a database or vector store, an MCP server, external services, anything paid.
- **Host concerns**: model or provider selection and routing, reasoning effort, accounts, quotas, authentication, permissions, a custom coding harness. These belong to the host.
- **New public skills.** Autopilot composes the existing ones. A behaviour that composes from them is an orchestration change, not a skill.
- **Changes to upstream skills.** They go to [mattpocock/skills](https://github.com/mattpocock/skills), so this fork stays easy to sync. The exceptions are the small compatibility edits listed in [docs/autopilot/upstream-sync.md](docs/autopilot/upstream-sync.md).
- **Removing the approval gate**, or making a run push, merge or publish without the user asking.

The records in [`.out-of-scope/`](./.out-of-scope/) are upstream's decisions about its own skills, kept for context; they apply to those skills here too.

## Unclear issues

An issue that can't be judged against this page gets one round of questions and the `needs-info` label. With no reply in 14 days, it is closed.
