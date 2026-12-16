# Contributing

Engineering Autopilot is the `autopilot` orchestration skill on top of the upstream [mattpocock/skills](https://github.com/mattpocock/skills) collection. Read [`SCOPE.md`](./SCOPE.md) first: it says what belongs here and what belongs upstream.

## Where each request goes

| You have | Go to |
| --- | --- |
| A bug in `/autopilot` (it skipped the approval gate, picked the wrong track, lost a run on resume, ...) | [Bug issue](https://github.com/ashkanRmk/autopilot/issues/new?template=bug.yml) here |
| A change to how Autopilot orchestrates | [Idea issue](https://github.com/ashkanRmk/autopilot/issues/new?template=idea.yml) here |
| A bug in an upstream skill (`tdd`, `to-spec`, `code-review`, ...) that also happens without Autopilot | Upstream, at [mattpocock/skills](https://github.com/mattpocock/skills), following its own rules |
| An installation problem with the plugin or marketplace | A bug issue here |

## Issues

- **Repro first**: the request you gave `/autopilot`, the harness and model, what it did, what you expected. Paste the run's `state.md` when it matters.
- **One problem per issue**, short enough to fit on one screen.
- If an agent drafted it, cut it to the repro before posting.

## Pull requests

Welcome for the `autopilot` skill, its scripts and this project's docs. Changes to upstream skills belong upstream, so they stay easy to sync; see [docs/autopilot/upstream-sync.md](./docs/autopilot/upstream-sync.md).

Before opening one:

```bash
npm ci
npm run check-frontmatter
npm run check-autopilot
claude plugin validate . --strict   # if you touched .claude-plugin/
```

- Follow [`AGENTS.md`](./AGENTS.md): no em-dashes, skills written per the `writing-for-agents` skill, `SKILL.md` kept short with detail in `references/`.
- Add a changeset (`npx changeset`) describing the change for users.
- Say which scenarios from [docs/autopilot/validation.md](./docs/autopilot/validation.md) you ran, and on which harness.

## Releases

Versions follow semver, cut with changesets: merging to `main` opens a "chore: version skills" pull request, and merging that bumps `package.json`, syncs the version into `.claude-plugin/`, and updates `CHANGELOG.md`. Plugin users get the release when `plugin.json`'s version changes.
