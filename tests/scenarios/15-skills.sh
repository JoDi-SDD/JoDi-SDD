#!/usr/bin/env bash
# Skills any client can run (spec 007): check-skills.sh passes a client-neutral
# skill and fails, naming the file, on each kind of break: a client-only name,
# a /jsdd: command with no neutral name, a helper agent with no prompt, a
# prompt that is missing, an agent body that drifted from its prompt, and
# tarball frontmatter the Agent Skills format rejects.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"

check="$KIT/.github/scripts/check-skills.sh"

# A kit with the real helper prompts and agents, and one demo skill.
k="$TMP/kit"
mkdir -p "$k/skills" "$k/agents"
for d in "$KIT"/skills/*/references; do
  mkdir -p "$k/skills/$(basename "$(dirname "$d")")" && cp -R "$d" "$k/skills/$(basename "$(dirname "$d")")/"
done
cp "$KIT"/agents/*.md "$k/agents/"
mkdir -p "$k/skills/demo"
cat >"$k/skills/demo/SKILL.md" <<'EOF'
---
name: demo
description: A demo skill. Use after the plan skill (/jsdd:plan).
argument-hint: <spec ID>
---

# Demo

Input: the input the skill was started with.

- Ask the user as a multiple-choice question (your client's question tool where it has one).
- Start the reviewer helper in a fresh context where available, else follow its prompt in this session (prompt: `references/sdd-reviewer.md` in the verify skill; in Claude Code, the `sdd-reviewer` agent).
- Keep going until the run ends (where your client has a stop hook, it sends you back).
- Then run the verify skill (`/jsdd:verify <ID>`), or the auto skill's (`/jsdd:auto`) loop.
EOF
cp "$k/skills/demo/SKILL.md" "$TMP/demo.md"

# breaks <expected text> <sed command>: the demo skill edited by the sed command
# fails the check, naming the file and the expected text. The skill is restored after.
breaks() {
  edit "$k/skills/demo/SKILL.md" "$2"
  out=$(bash "$check" --kit "$k" skills/demo 2>&1) && fail "check-skills passed with: $2"
  has "$out" "skills/demo/SKILL.md:" || fail "the message does not name the file: $out"
  has "$out" "$1" || fail "the message does not say '$1': $out"
  cp "$TMP/demo.md" "$k/skills/demo/SKILL.md"
}

step "a client-neutral skill passes"
out=$(bash "$check" --kit "$k" skills/demo 2>&1) || fail "check-skills failed on the demo skill: $out"

step "client-only names fail, naming the file and line"
breaks '$ARGUMENTS' 's/^Input: .*/Input: $ARGUMENTS/'
breaks 'AskUserQuestion' 's/as a multiple-choice question (.*)/with AskUserQuestion/'
breaks 'client tool name' 's/^# Demo/# Demo, with WebFetch/'
breaks 'client variable' 's|^# Demo|Read ${CLAUDE_PLUGIN_ROOT}/templates/plan.md|'
breaks 'no neutral alternative' 's/ (where your client has a stop hook, it sends you back)/ (the Stop hook sends you back)/'

step "a /jsdd: command needs its neutral name before it"
breaks '/jsdd:plan without "the plan skill"' 's/Use after the plan skill (\/jsdd:plan)/Use after \/jsdd:plan/'
breaks '/jsdd:verify without' 's/Then run the verify skill (`\/jsdd:verify <ID>`)/Then run `\/jsdd:verify <ID>`/'

step "a helper agent needs its prompt, and the prompt must exist"
breaks 'plugin agent named without its prompt' 's/^- Start the reviewer helper.*/- Launch the sdd-surveyor agent in area mode./'
breaks 'skills/verify/references/sdd-revewer.md does not exist' 's/references\/sdd-reviewer.md/references\/sdd-revewer.md/'

step "a helper's agent name is only the Claude Code alternative, and every launch gives the fallback"
breaks "agent's name as the actor" 's/^# Demo/# Demo: tell the `spike-researcher` to settle it./'
breaks "agent's name as the actor" 's/the `sdd-reviewer` agent)\./the `sdd-reviewer` agent). Then ask `sdd-product` which part comes first./'
breaks 'no fresh-context fallback' 's/ in a fresh context where available, else follow its prompt in this session//'
breaks 'helpers you start' 's/^# Demo/# Demo: give the folder to the agents you launch./'

step "an agent body that drifted from its prompt fails, naming the agent"
echo "An extra line." >>"$k/agents/sdd-product.md"
out=$(bash "$check" --kit "$k" skills/demo 2>&1) && fail "check-skills passed with an edited agent body"
has "$out" "agents/sdd-product.md" || fail "the message does not name the agent: $out"
cp "$KIT/agents/sdd-product.md" "$k/agents/"
rm "$k/skills/auto/references/sdd-product.md"
out=$(bash "$check" --kit "$k" skills/demo 2>&1) && fail "check-skills passed with a missing helper prompt"
has "$out" "skills/auto/references/sdd-product.md: missing" || fail "the message does not name the missing prompt: $out"
cp "$KIT/skills/auto/references/sdd-product.md" "$k/skills/auto/references/"

step "tarball frontmatter has only the keys the Agent Skills format allows"
mkdir -p "$TMP/tar/skills/demo"
awk -f "$KIT/.github/scripts/skill-frontmatter.awk" "$k/skills/demo/SKILL.md" >"$TMP/tar/skills/demo/SKILL.md"
out=$(bash "$check" --kit "$k" --tarball "$TMP/tar" skills/demo 2>&1) || fail "the rewritten frontmatter failed: $out"
cp "$k/skills/demo/SKILL.md" "$TMP/tar/skills/demo/SKILL.md"
out=$(bash "$check" --kit "$k" --tarball "$TMP/tar" skills/demo 2>&1) && fail "check-skills passed a top-level argument-hint in the tarball"
has "$out" "SKILL.md:4: frontmatter key argument-hint" || fail "the message does not name the key and line: $out"
