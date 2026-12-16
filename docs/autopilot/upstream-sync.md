# Upstream sync

This repository is a fork of [mattpocock/skills](https://github.com/mattpocock/skills) with its full history. Upstream improvements are taken in by merging, never automatically: users run the version they installed, and Autopilot never pulls upstream during a run.

## One-time setup

```bash
git remote add upstream https://github.com/mattpocock/skills.git
git config merge.ours.driver true   # lets .gitattributes keep our CHANGELOG.md on merges
```

`origin` stays this project's repository. The `upstream` remote is local to your clone; nothing about the GitHub repositories changes.

## Each sync

1. **Fetch and look.**
   ```bash
   git fetch upstream
   git log --oneline HEAD..upstream/main
   git diff HEAD...upstream/main --stat
   ```
2. **Branch and merge.** `git switch -c sync/upstream-<short-sha>` then `git merge upstream/main`. Merge rather than rebase, so history and attribution stay intact.
3. **Resolve conflicts** with the table below.
4. **Review what affects Autopilot.** Read the upstream diff of every skill Autopilot composes (the lists in `scripts/check-autopilot.mjs`). For each changed one, re-read the matching rows in `skills/engineering/autopilot/references/skill-adoption.md` and the phase reference that uses it. Watch for: a renamed or removed skill, an invocation-mode flip, a new interactive step that needs an adaptation, a changed artifact path (`.scratch/<feature>/spec.md`, `issues/NN-slug.md`), a changed template section Autopilot appends to.
5. **Validate.**
   ```bash
   npm ci
   npm run check-frontmatter
   npm run check-autopilot
   npm run check-plugin-version
   claude plugin validate . --strict
   ```
   Then run the scenarios in [validation.md](validation.md) that touch the changed skills.
6. **Release notes.** Add a changeset (`npx changeset`): "Sync upstream mattpocock/skills to `<sha>`", naming the upstream changes users will notice. Delete any upstream `.changeset/*.md` files the merge brought in (they describe upstream's own release). Merge the branch, then let the release workflow version it.

## Conflict policy

| Path | Resolution |
| --- | --- |
| Upstream skills (`skills/**` except `autopilot`), their `docs/` pages, `.out-of-scope/` | Take upstream |
| `skills/engineering/ask-matt/SKILL.md`, `skills/engineering/README.md` | Take upstream, then re-add the Autopilot entry |
| `.claude-plugin/plugin.json` | Take upstream's `skills` list, keep our name, version, author and URLs, keep `./skills/engineering/autopilot` first |
| `.claude-plugin/marketplace.json`, `package.json`, `.changeset/config.json` | Ours, plus any new upstream fields or dependency bumps |
| `CHANGELOG.md` | Ours (automatic with the merge driver above) |
| `README.md`, `CONTRIBUTING.md`, `SCOPE.md`, `GLOSSARY.md`, `AGENTS.md`, `.agents/install-block.md`, `.github/ISSUE_TEMPLATE/*` | Ours; port any upstream rule change that still applies (an `AGENTS.md` convention, a new promoted skill for the README list) |
| `.github/workflows/check.yml` | Upstream's, plus our `check-autopilot` step |

A new promoted upstream skill needs an entry in `plugin.json`, the README list and, if Autopilot should use it, `skill-adoption.md` or a phase reference. `check-autopilot` reports a missing manifest entry.

## Intentional divergences from upstream

Every file outside `skills/engineering/autopilot/`, `docs/autopilot/`, `docs/engineering/autopilot.md` and `scripts/check-autopilot.mjs` that differs from upstream, and why:

| Change | Why |
| --- | --- |
| New skill `skills/engineering/autopilot/` | The project's purpose |
| `ask-matt`: one Autopilot section | `AGENTS.md` requires the router to name every user-reachable skill |
| `skills/engineering/README.md`: one entry | Bucket README rule in `AGENTS.md` |
| `plugin.json`, `marketplace.json`, `package.json`: name `engineering-autopilot`, version 0.1.0, our author and URLs | Independent identity, installable from this repository |
| `README.md`, `CONTRIBUTING.md`, `SCOPE.md`, `GLOSSARY.md`, `AGENTS.md`, `.agents/install-block.md` | Independent identity; this repo's own domain and rules |
| `LICENSE`: a second copyright line | MIT requires keeping upstream's notice; ours is added beside it |
| `CHANGELOG.md`: our releases on top, upstream's history kept below | Separate release line; `.gitattributes` keeps it ours on merge |
| `.changeset/`: upstream's pending changesets removed, `config.json` repo changed | They describe upstream releases; changelog links point at this repo |
| `.github/ISSUE_TEMPLATE/*`: links point at this repo | Issues for this project land here |
| `.github/workflows/check.yml`: `check-autopilot` step | Validates composition on every push |
| `.agents/adr/0003-...` | Records the follow-by-reference mechanism |

No upstream skill's `SKILL.md` was changed except `ask-matt`'s routing map. The upstream `docs/` pages still link to aihero.dev, where upstream publishes them; they describe the upstream skills accurately.
