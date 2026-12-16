# The canonical install block

One install story, one wording. `README.md` says **this** and nothing else. Change it here first, then propagate.

## Routes

The plugin is installed from this repository's own marketplace, `.claude-plugin/marketplace.json` (name `engineering-autopilot`), which serves `.claude-plugin/plugin.json`. Plugin installs reinstall when `plugin.json`'s `version` changes; `npm run version` copies it from `package.json`.

| Agent | Route | Status |
| --- | --- | --- |
| Claude Code | `engineering-autopilot` marketplace from this repo | Install and skill discovery verified from a local marketplace (see `docs/autopilot/validation.md`) |
| Codex | `engineering-autopilot` marketplace from this repo | Install verified from a local marketplace |
| Everyone else | skills.sh | Not yet run by this project: say so |

The plugin and upstream's `mattpocock-skills` plugin share 27 skills. Always say: uninstall `mattpocock-skills` first, or pick one.

## Claude Code

<canonical-block name="claude-code">

```bash
claude plugin marketplace add ashkanRmk/autopilot
claude plugin install engineering-autopilot@engineering-autopilot
```

</canonical-block>

## Codex

<canonical-block name="codex">

```bash
codex plugin marketplace add ashkanRmk/autopilot
codex plugin add engineering-autopilot@engineering-autopilot
```

</canonical-block>

## Every other agent (skills.sh)

<canonical-block name="other-agents">

```bash
npx skills@latest add ashkanRmk/autopilot -a <agent>
```

Select every skill under `engineering/` and `productivity/`: `autopilot` reads its sibling skills.

</canonical-block>

Docs pages under `docs/` carry no install commands.
