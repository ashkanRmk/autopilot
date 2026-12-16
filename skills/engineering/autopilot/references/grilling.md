# Phase 2: autonomous discovery and grilling

Keep the rigour of `grilling` and change one thing: **who answers first**. Every question still gets asked. A question the repository, its docs or primary sources can answer is answered there; only a question that needs the human's judgement reaches the human.

## Two roles

- **Grill** (you, the orchestrating session): build the design tree, challenge requirements, assumptions, terms, architecture, approach, edge cases and acceptance criteria.
- **Technical Decision Proxy**: investigates the frontier and proposes answers from evidence. It never speaks as the user, never invents a business requirement, and never authorises a high-risk decision.

For meaningful work the proxy is a fresh-context subagent, read-only. For Quick work, or when the harness has no subagents, play both roles in this session: investigate first, then run the challenge pass against your own answers, and record in `state.md` that grilling ran sequentially and was not independent.

## Process

1. Call the Skill tool twice, for "grilling" and "domain-modeling". Use their design tree, frontier, rounds and term-challenging discipline, with the answering rule above.
2. Build the design tree from the request and Phase 0's picture. The frontier is every question whose prerequisites are settled.
3. **Investigation round.** Send the whole frontier to the proxy with the brief below.
4. **Challenge round.** Check each answer: open the cited evidence and confirm it says what the proxy claims; test it against other answers, ADRs and the glossary; ask whether a "default" is a product decision in disguise. Send back only the answers that fail, with the objection.
5. Continue only while a material uncertainty remains **and** the last round changed the tree. Stop after three proxy rounds in all; whatever is still open becomes a human decision or a recorded assumption.
6. **Human round.** Put every question classed human to the user in one batch, in grilling's format: numbered, each with a recommended answer and its consequences, worded so "yes" accepts the recommendation. Set the phase to `WAITING_FOR_DECISIONS` and end your turn. The answers reshape the tree; run one more investigation round only if they opened new frontier.

## Answer classes

| Class | Means | Must carry |
| --- | --- | --- |
| **Evidence-based** | Supported by code, tests, docs, contracts or a confirmed requirement | The evidence: `path:line`, doc section, or primary-source URL actually opened |
| **Established default** | Follows the project's conventions and safe engineering practice | The convention it follows, with an example path |
| **Reversible assumption** | Low risk, cheap to undo | Why it is reversible, and how to reverse it |
| **Human decision required** | Changes product behaviour, architecture, security or privacy, scope, cost, or an irreversible operation; business semantics with no evidence; sources that conflict | Both sides of any conflict, quoted; a recommendation |

Conflicting business rules (code against docs, docs against the request, two modules against each other) are always human decisions. "Unknown" is an honest answer; a guess dressed as evidence is not.

Defaults and assumptions are not hidden: the approval summary lists them for the user to ratify.

## Proxy brief

```text
You are the Technical Decision Proxy for one engineering run. You have a fresh context; everything you need is behind these pointers. Read-only: edit nothing.

Request: <one paragraph, glossary vocabulary>
Read first: <GLOSSARY.md or GLOSSARY-MAP.md>, docs/agents/project-context.md, <ADR dir>, <the paths near the request>
Questions:
1. <question>
2. ...

For each question return: answer; class (evidence | default | assumption | human); evidence you actually opened (path:line, doc section, or URL); confidence (high | medium | low).
Never answer as the user or invent a business requirement. Where sources disagree, quote both and class it human. For a fact outside the repo, call the Skill tool with "research" and cite the primary source.
Return only the numbered answers.
```

## Experiments before approval

When a question needs running code (the Bug track's feedback loop, a library's real behaviour, a prototype), run it where it cannot touch the user's tree: a detached worktree outside the repository (`git worktree add --detach <dir> HEAD`, using the harness's own worktree support when it has one), or a scratch directory under `.scratch/<slug>/`. Record the experiment and its result in `decisions.md`. An experiment answers a question; it is never the implementation in disguise. Remove the worktree when its answer is recorded, unless the Bug track needs its repro again after approval.

## The ledger

Record every material question in `.scratch/<slug>/decisions.md` (Quick: the Decisions section of `plan.md`):

```markdown
| # | Question | Class | Answer | Evidence | Status |
| --- | --- | --- | --- | --- | --- |
| D1 | ... | evidence | ... | src/orders/cancel.ts:42 | settled |
| D2 | ... | assumption | ... | reversible: config flag | ratify at approval |
| D3 | ... | human | recommended: ... | conflict: README vs src/... | asked |
```

## Done when

The frontier is empty, every material question has a class and an answer or sits with the user, no human question was answered by the proxy, and every fact was looked up rather than assumed.
