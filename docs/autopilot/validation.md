# Validation

What has been checked, how, and at what level. Three levels, never mixed:

- **Static**: checks over this repository's files, no agent involved.
- **Script**: the helper scripts run against disposable repositories.
- **Host**: real `/autopilot` runs in a real harness, on disposable repositories, inspected afterwards with git.

Run on 2026-12-16 with Claude Code (headless `claude -p --plugin-dir .`), Codex CLI for install only, Node 26, macOS. Fixtures are small Node repositories built for the purpose; none is a real-world codebase.

## Static

| Check | Result |
| --- | --- |
| `npm run check-frontmatter` | Pass: every `SKILL.md` parses |
| `npm run check-autopilot` | Pass: 9 called skills model-invoked, 7 followed skills user-invoked and siblings of `autopilot`, `plugin.json` ships exactly the 28 promoted skills, all relative links resolve, no em-dashes |
| `npm run check-plugin-version` | Pass: `package.json`, `plugin.json`, `marketplace.json` at 0.1.0 |
| `claude plugin validate . --strict` | Pass |
| `check-autopilot` against a copy with five simulated upstream breakages (a called skill renamed, one flipped to user-invoked, a followed skill flipped to model-invoked, a followed skill moved to another bucket, a dead link) | All five caught, 11 findings, exit 1 |

## Install and discovery

| Scenario | How | Result |
| --- | --- | --- |
| Claude Code install | `marketplace add <repo path>`, `plugin install engineering-autopilot@engineering-autopilot`, isolated `CLAUDE_CONFIG_DIR` | Installed; `plugin details` lists 28 skills including `autopilot`; the cache keeps `autopilot` beside its sibling skills, with `references/` and executable `scripts/` |
| Claude Code uninstall | `plugin uninstall`, `marketplace remove` | Clean; nothing left listed |
| Codex install and uninstall | Same, isolated `CODEX_HOME` | Installed `0.1.0`, `autopilot` in the cache; removed cleanly |
| Discovery in a session | `/engineering-autopilot:autopilot` in headless Claude Code with `--plugin-dir` | Skill loaded and ran (host runs below) |
| Claude Code install from GitHub | `claude plugin marketplace add ashkanRmk/autopilot`, `plugin install engineering-autopilot@engineering-autopilot`, isolated `CLAUDE_CONFIG_DIR`, at commit `1f5939b` | Marketplace added and plugin installed; `skills/engineering/autopilot/SKILL.md` present in the installed copy; uninstalled cleanly |
| Codex install from GitHub | | **Not run** |
| skills.sh, Gemini CLI, Copilot | | **Not run** |

## Scripts on disposable repositories

`scan.sh` against ten fixtures, `package-digest.sh` against synthetic run directories:

| Fixture | Expected signal | Result |
| --- | --- | --- |
| Empty greenfield repo (README only) | No config, no source, 1 file | Pass |
| Not a git repository | "not a git repository", still exits 0 | Pass |
| Legacy: no tests, `CONTEXT.md` glossary, `docs/decisions/` | Legacy glossary and decision dir found, 0 test files | Pass |
| Partially configured: block plus `issue-tracker.md`, no `domain.md` | Exactly the missing file reported missing | Pass |
| Onboarded, context stamped one commit back | Reported fresh (the context file's own commit is ignored) | Pass after a fix: it first reported the context file as stale evidence |
| Outdated: a source file changed after the stamp | That file listed as changed since the stamp | Pass |
| Monorepo, two packages with their own glossaries | Workspaces, three manifests, nested glossaries | Pass |
| Uncommitted changes | Modified and untracked paths listed | Pass |
| Interrupted run (`state.md` at `EXECUTING`) | Run and phase listed | Pass |
| Digest: edits to `state.md` and `qa.md` | Digest unchanged | Pass |
| Digest: a ticket edited, a ticket renamed | Digest changes each time | Pass |
| Digest: Quick run with no `issues/` | Digest printed | Pass after a fix: found by a host run, see below |

## Host runs

| Run | Scenario | Observed (from the transcript and git afterwards) |
| --- | --- | --- |
| 1, turn 1 | Existing repo, no skill config; "Add a --version flag" | Routed Quick. Onboarded: `AGENTS.md` (listed as a reversible assumption), `docs/agents/*`, `project-context.md` with evidence, `GLOSSARY.md` from `src/tally.js`. Grilling sequential and disclosed as not independent. Baseline `npm test` 1/1. Approval summary with five ratifiable assumptions, no human decisions. **No source file changed.** Found the digest bug and reported it instead of editing the skill. **Created the run branch before approval**: fixed afterwards, see below. |
| 1, turn 2 | Reply `approve` | Built test-first; self-review disclosed as such and fixed one finding (leaked temp dirs); mutated code to prove the new tests fail; AC table with evidence; `project-context.md` updated; four local commits (onboarding first). `npm test` re-run independently: 5/5. `main` unchanged, nothing pushed. |
| 2, turn 1 | Same repo shape **with uncommitted user changes**; a case-sensitivity bug | Reproduced the bug before proposing a fix; the display spelling surfaced as an assumption to ratify. Stayed on `main` (after the branch fix), committed nothing, planned a separate worktree. |
| 2, turn 2 | Reply `approve` | Worked in a worktree, then removed it. Caught and fixed a regression it introduced (non-string categories crashed) with a test. Onboarding files moved onto the branch. The user's modified file and untracked file are byte-identical afterwards. Five local commits; nothing pushed. Warned that the user's uncommitted edit will need re-applying on merge. |
| 3, turn 1 | A second request in the repo onboarded by run 1 | "Onboarding changes: none"; context judged fresh; no branch, no commits; only the new run directory written. Saw that the request depends on the unmerged run-1 branch and proposed stacking on it. 8 turns against 15 for the first run. |

Cost of the five turns, as reported by the harness: about $5.90 in total, 50 to 120 seconds each.

### Fixed because of these runs

- `package-digest.sh` exited 1 with no output when a run had no `issues/` directory (every Quick run). Fixed; the fixed script reproduces the digest the agent had computed by hand.
- The run branch was created during preparation. `SKILL.md` now says to stay on the user's branch and commit nothing before approval, and `execution.md` says clean-tree is judged by the Phase 0 scan, so the run's own onboarding files never trigger the worktree path. Run 2 confirmed the fix.
- `scan.sh` reported the project-context file as its own stale evidence.

## Not yet validated

Everything below is designed and documented, but no real run has exercised it. Treat it as unproven until one does:

- **Feature and Complex tracks**: spec and tickets following `to-spec` and `to-tickets`, the parallel path through `implement-spec`, worktree-per-ticket, the concurrency cap, file-ownership serialisation, QA scenarios.
- **Independent roles**: the proxy as a separate subagent, `code-review`'s parallel reviewers (both host runs were Quick, which uses the in-session forms by design).
- **Human decisions round** (`WAITING_FOR_DECISIONS`), a revision after requested changes, the repair bound and diagnostic escalation, a `BLOCKED` delivery.
- **Resume** of an interrupted run in a real host (the scan detects it; the reconciliation steps have not been run).
- **Greenfield, legacy, monorepo and legacy-doc** repositories in a real host (scan only).
- **Hosts other than Claude Code** for a full run; **sequential fallback** on a harness without subagents.

## Limits a prompt-based skill cannot remove

- The approval gate, git safety, repair bounds and honest reporting are instructions. The digest makes approval checkable, and `check-autopilot` keeps the composition valid, but only the host's permission system can stop a command. The branch-before-approval slip above is the kind of deviation that can happen.
- Behaviour varies by model. These runs used one model in one harness.
