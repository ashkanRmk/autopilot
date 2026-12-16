#!/usr/bin/env bash
# Read-only repository scan for Autopilot's Phase 0 and resume.
# Run from the target repository's root. Prints facts; decides nothing; writes nothing.
set -uo pipefail

section() { printf '\n== %s\n' "$1"; }
exists() { [ -e "$1" ] && printf '%s: yes\n' "$1" || printf '%s: no\n' "$1"; }

in_git=no
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then in_git=yes; fi

# Tracked files when in git (respects .gitignore); a bounded find otherwise.
list_files() {
  if [ "$in_git" = yes ]; then
    git ls-files --cached --others --exclude-standard 2>/dev/null
  else
    find . -type f -not -path './.git/*' -not -path '*/node_modules/*' 2>/dev/null | sed 's|^\./||' | head -5000
  fi
}
FILES="$(list_files)"

section "git"
if [ "$in_git" = yes ]; then
  echo "repository: $(git rev-parse --show-toplevel)"
  echo "branch: $(git branch --show-current 2>/dev/null || echo '(detached)')"
  head_sha="$(git rev-parse HEAD 2>/dev/null || echo '(no commits)')"
  echo "head: $head_sha"
  echo "commits: $(git rev-list --count HEAD 2>/dev/null || echo 0)"
  default_branch="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || true)"
  echo "remote default branch: ${default_branch:-unknown}"
  dirty="$(git status --porcelain 2>/dev/null)"
  if [ -n "$dirty" ]; then
    echo "uncommitted changes: $(printf '%s\n' "$dirty" | wc -l | tr -d ' ') path(s)"
    printf '%s\n' "$dirty" | head -20 | sed 's/^/  /'
  else
    echo "uncommitted changes: none"
  fi
  echo "worktrees:"
  git worktree list 2>/dev/null | sed 's/^/  /'
else
  echo "not a git repository"
fi

section "remotes"
if [ "$in_git" = yes ]; then git remote -v 2>/dev/null | awk '$3=="(fetch)"{print $1, $2}'; fi
command -v gh >/dev/null 2>&1 && echo "gh cli: installed" || echo "gh cli: not installed"
command -v glab >/dev/null 2>&1 && echo "glab cli: installed" || echo "glab cli: not installed"

section "agent instructions"
for f in CLAUDE.md AGENTS.md; do
  if [ -e "$f" ]; then
    blocks="$(grep -c '^## Agent skills' "$f" 2>/dev/null || true)"
    echo "$f: yes (## Agent skills blocks: ${blocks:-0}; lines: $(wc -l <"$f" | tr -d ' '))"
  else
    echo "$f: no"
  fi
done
nested="$(printf '%s\n' "$FILES" | grep -E '(^|/)(AGENTS|CLAUDE)\.md$' | grep '/' | head -20)"
[ -n "$nested" ] && { echo "nested instruction files:"; printf '%s\n' "$nested" | sed 's/^/  /'; }

section "engineering skills config"
for f in docs/agents/issue-tracker.md docs/agents/domain.md docs/agents/triage-labels.md docs/agents/project-context.md; do exists "$f"; done
[ -e docs/agents/issue-tracker.md ] && echo "issue tracker heading: $(head -1 docs/agents/issue-tracker.md)"

section "project context freshness"
if [ -e docs/agents/project-context.md ]; then
  verified="$(grep -oE 'autopilot: verified-at [0-9a-f]{7,40}' docs/agents/project-context.md | awk '{print $3}' | head -1)"
  if [ -z "$verified" ]; then
    echo "verified-at: missing"
  elif [ "$in_git" = yes ] && git cat-file -e "$verified^{commit}" 2>/dev/null; then
    echo "verified-at: $verified ($(git rev-list --count "$verified"..HEAD) commit(s) behind HEAD)"
    # The context file cannot contain its own commit, so its own change never counts as staleness.
    changed="$(git diff --name-only "$verified"..HEAD 2>/dev/null | grep -vx 'docs/agents/project-context.md')"
    if [ -n "$changed" ]; then
      echo "files changed since (compare with the paths the context cites):"
      printf '%s\n' "$changed" | head -40 | sed 's/^/  /'
    else
      echo "files changed since: none besides project-context.md (fresh)"
    fi
  else
    echo "verified-at: $verified (not in this history)"
  fi
else
  echo "no project-context.md"
fi

section "domain docs"
for f in GLOSSARY.md GLOSSARY-MAP.md CONTEXT.md CONTEXT-MAP.md; do exists "$f"; done
others="$(printf '%s\n' "$FILES" | grep -E '(^|/)(GLOSSARY|CONTEXT)(-MAP)?\.md$' | grep '/' | head -20)"
[ -n "$others" ] && { echo "nested glossaries:"; printf '%s\n' "$others" | sed 's/^/  /'; }
adr="$(printf '%s\n' "$FILES" | grep -E '(^|/)(adr|adrs|decisions)/[^/]+\.md$' | sed 's|/[^/]*$||' | sort | uniq -c | head -20)"
if [ -n "$adr" ]; then echo "decision record dirs (count path):"; printf '%s\n' "$adr" | sed 's/^ */  /'; else echo "decision record dirs: none"; fi
arch="$(printf '%s\n' "$FILES" | grep -iE '(^|/)(ARCHITECTURE\.md|docs/architecture/)' | head -10)"
[ -n "$arch" ] && { echo "architecture docs:"; printf '%s\n' "$arch" | sed 's/^/  /'; }

section "manifests"
printf '%s\n' "$FILES" | grep -E '(^|/)(package\.json|pnpm-workspace\.yaml|lerna\.json|nx\.json|turbo\.json|Cargo\.toml|go\.mod|go\.work|pyproject\.toml|setup\.py|requirements[^/]*\.txt|Pipfile|pom\.xml|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|[^/]+\.csproj|[^/]+\.sln|Directory\.Build\.props|Gemfile|composer\.json|mix\.exs|deno\.json|Makefile|justfile|Taskfile\.ya?ml|Dockerfile|docker-compose[^/]*\.ya?ml|compose\.ya?ml)$' \
  | grep -v node_modules | awk -F/ 'NF<=4' | head -40 | sed 's/^/  /'
if [ -e package.json ] && command -v node >/dev/null 2>&1; then
  node -e 'const p=require("./package.json");const s=p.scripts||{};console.log("package.json scripts: "+(Object.keys(s).join(", ")||"none"));if(p.workspaces)console.log("workspaces: "+JSON.stringify(p.workspaces.packages||p.workspaces));' 2>/dev/null
fi

section "ci"
printf '%s\n' "$FILES" | grep -E '^(\.github/workflows/[^/]+\.ya?ml|\.gitlab-ci\.yml|\.circleci/config\.yml|azure-pipelines\.yml|Jenkinsfile|\.buildkite/[^/]+|bitbucket-pipelines\.yml)$' | sed 's/^/  /'
printf '%s\n' "$FILES" | grep -qE '^(\.husky/|\.pre-commit-config\.yaml|lefthook\.ya?ml)' && echo "  pre-commit hooks: yes"

section "size and tests"
total="$(printf '%s\n' "$FILES" | grep -c . || true)"
tests="$(printf '%s\n' "$FILES" | grep -cE '(^|/)(tests?|__tests__|spec)/|[._-](test|spec)\.[a-z]+$|_test\.(go|py|rb|exs)$|Tests?\.(cs|java|kt)$' || true)"
echo "files: $total"
echo "test files: $tests"
echo "top-level entries:"
printf '%s\n' "$FILES" | awk -F/ '{print $1 (NF>1?"/":"")}' | sort | uniq -c | sort -rn | head -15 | sed 's/^ */  /'

section "autopilot runs"
found=no
for s in .scratch/*/state.md; do
  [ -e "$s" ] || continue
  found=yes
  phase="$(grep -m1 -E '^- \*\*Phase:\*\*' "$s" | sed -E 's/^- \*\*Phase:\*\* *//')"
  echo "$(dirname "$s"): ${phase:-unknown}"
done
[ "$found" = no ] && echo "none"
exit 0
