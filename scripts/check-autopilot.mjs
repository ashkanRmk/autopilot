// Structural checks for Engineering Autopilot. Run after every upstream sync.
// Catches the breakages a prompt-only skill cannot see for itself:
//   - a skill Autopilot calls with the Skill tool is missing or became user-invoked;
//   - a skill Autopilot follows by reference is missing or became model-invoked;
//   - a relative link in the autopilot skill does not resolve;
//   - plugin.json does not ship exactly the promoted skills;
//   - a skill's Claude Code and Codex invocation settings disagree;
//   - an em-dash slipped into Autopilot's own files.
import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { parseDocument } from "yaml";

const root = fileURLToPath(new URL("..", import.meta.url));
const autopilot = join(root, "skills/engineering/autopilot");
const failures = [];
const fail = (msg) => failures.push(msg);

// Skills Autopilot reaches with the Skill tool: must exist and be model-invoked.
const CALLED = [
  "grilling", "domain-modeling", "codebase-design", "research",
  "prototype", "tdd", "diagnosing-bugs", "code-review", "pr",
];
// Skills Autopilot follows by reading their SKILL.md: must exist as siblings
// of autopilot (so ../<name>/SKILL.md resolves in flat installs) and stay user-invoked.
const FOLLOWED = [
  "setup-matt-pocock-skills", "to-spec", "to-tickets", "implement",
  "implement-spec", "wayfinder", "ask-matt",
];

function* skillDirs(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const path = join(dir, entry.name);
    if (existsSync(join(path, "SKILL.md"))) yield path;
    else yield* skillDirs(path);
  }
}

function frontmatter(skillDir) {
  const text = readFileSync(join(skillDir, "SKILL.md"), "utf8");
  const match = text.match(/^---\r?\n([\s\S]*?)\r?\n---/);
  return match ? parseDocument(match[1]).toJS() ?? {} : {};
}

const skills = new Map();
for (const dir of skillDirs(join(root, "skills"))) {
  const bucket = relative(join(root, "skills"), dir).split("/")[0];
  const fm = frontmatter(dir);
  const yamlPath = join(dir, "agents/openai.yaml");
  const policy = existsSync(yamlPath)
    ? parseDocument(readFileSync(yamlPath, "utf8")).toJS()?.policy
    : undefined;
  skills.set(fm.name, {
    dir, bucket,
    userInvoked: fm["disable-model-invocation"] === true,
    codexImplicit: policy?.allow_implicit_invocation,
  });
}

const promoted = (s) => s.bucket === "engineering" || s.bucket === "productivity";

for (const name of CALLED) {
  const s = skills.get(name);
  if (!s || !promoted(s)) fail(`autopilot calls "${name}" with the Skill tool, but no promoted skill has that name`);
  else if (s.userInvoked) fail(`autopilot calls "${name}" with the Skill tool, but it is user-invoked now; follow it by reference instead (references/skill-adoption.md)`);
}
for (const name of FOLLOWED) {
  const s = skills.get(name);
  if (!s) fail(`autopilot follows "${name}" by reference, but no skill has that name`);
  else {
    if (dirname(s.dir) !== dirname(autopilot)) fail(`autopilot reads ../${name}/SKILL.md, but "${name}" is not a sibling of autopilot (${relative(root, s.dir)})`);
    if (!s.userInvoked) fail(`"${name}" became model-invoked; autopilot can call it with the Skill tool now, so update references/skill-adoption.md`);
  }
}

for (const [name, s] of skills) {
  if (!promoted(s)) continue; // only shipped skills; in-progress ones may lack agents/openai.yaml
  if (s.userInvoked && s.codexImplicit !== false) fail(`${name}: disable-model-invocation is true but agents/openai.yaml lacks policy.allow_implicit_invocation: false`);
  if (!s.userInvoked && s.codexImplicit === false) fail(`${name}: agents/openai.yaml disables implicit invocation but SKILL.md is model-invoked`);
}

// plugin.json ships exactly the promoted set.
const plugin = JSON.parse(readFileSync(join(root, ".claude-plugin/plugin.json"), "utf8"));
const shipped = new Set(plugin.skills.map((p) => resolve(root, p)));
for (const [name, s] of skills) {
  if (promoted(s) && !shipped.has(s.dir)) fail(`plugin.json is missing promoted skill "${name}"`);
  if (!promoted(s) && shipped.has(s.dir)) fail(`plugin.json ships non-promoted skill "${name}"`);
}
for (const p of shipped) if (!existsSync(join(p, "SKILL.md"))) fail(`plugin.json lists ${relative(root, p)}, which has no SKILL.md`);

// Relative links inside the autopilot skill resolve.
function* files(dir) {
  if (!existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) yield* files(path);
    else yield path;
  }
}
for (const file of files(autopilot)) {
  if (!file.endsWith(".md")) continue;
  const text = readFileSync(file, "utf8");
  for (const [, target] of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (/^[a-z]+:/.test(target) || target.startsWith("#")) continue;
    const path = resolve(dirname(file), target.split("#")[0]);
    if (!existsSync(path)) fail(`${relative(root, file)}: link ${target} does not resolve`);
  }
}

// No em-dashes in Autopilot's own files (repo convention, see AGENTS.md).
const own = [
  ...files(autopilot),
  ...files(join(root, "docs/autopilot")),
  join(root, "docs/engineering/autopilot.md"),
  join(root, "README.md"),
].filter((f) => existsSync(f) && statSync(f).isFile());
for (const file of own) {
  if (readFileSync(file, "utf8").includes(String.fromCharCode(0x2014))) fail(`${relative(root, file)}: contains an em-dash`);
}

if (failures.length > 0) {
  console.error(failures.join("\n"));
  console.error(`\n${failures.length} autopilot check failure(s).`);
  process.exit(1);
}
console.log(`Autopilot checks pass: ${CALLED.length} called skills, ${FOLLOWED.length} followed skills, ${skills.size} skills scanned.`);
