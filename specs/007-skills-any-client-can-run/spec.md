---
id: 007
title: "Skills any client can run"
type: feature
status: done
phase: 2
depends_on: []
refs: ["BACKLOG.md Next: Make skill text client-neutral (P3) (#53)", "FR-SKILL-01", "FR-SKILL-02", "FR-SKILL-03", "FR-SKILL-04", "BACKLOG.md ND-04"]
tickets: ["#51", "#52", "#53"]
tickets_read: "2026-12-03T16:22:00Z"
updated: 2026-12-03
---

# 007 · Skills any client can run

## Problem

The kit's skills are meant to be the same product in every channel (constitution P3), and the MCP channel serves `skills/` unchanged to any MCP client. Today the skill text still assumes Claude Code in three ways, so an agent in another client is sent to things it doesn't have:

- **Helper prompts live outside the skills** (#51). The skills launch four fresh-context helpers (reviewer, product, surveyor, spike researcher), but their prompts exist only as the plugin's agents. A client without plugin agents can't run the same helper from the same text.
- **The skills fail the Agent Skills format check** (#52). Their frontmatter carries a top-level field the format's validator rejects, so the MCP channel can't offer them as conformant skills.
- **The wording names one client's features** (#53). Skill text refers to argument substitution, the plugin's install folder, one client's question tool, plugin agents, hooks and session start, slash commands, and plugin settings. Naming `jsdd <command>`s is fine: every channel runs those.

The MCP server asked for all three, to land together in one kit release. This spec delivers them and the BACKLOG.md "Next" item for #53. No requirement rows describe the skills as a portable surface yet, so it adds a new group, FR-SKILL. It touches no rules in `bin/jsdd`.

## Scope

**In:**

- The prompt of every helper a skill launches, shipped under `skills/`, with the skill text pointing to it. The plugin's agents keep working as before, from the same text.
- Every skill in the core tarball conforming to the Agent Skills format, while the plugin, served from the repository, still shows argument hints.
- Skill text that names no client-specific feature without a neutral alternative, while the plugin's behavior stays the same.
- A check that keeps all three true for later changes to `skills/`.

**Out:**

- Client-neutral text in `templates/`, `starters/`, and `bin/jsdd` output (P3 covers them too). Not asked for by #53; goes to BACKLOG.md "Next" if a survey finds any.
- Any change to the MCP server itself, which picks this up with a pin bump in its own repository.

## User scenarios

### S1 · A skill runs in a client without plugin agents

An agent in an MCP client follows the verify skill and reaches the step that asks for a fresh-context review, so that the review is the same one the plugin runs.

1. The skill text names the reviewer helper and where its prompt is under `skills/`: here, in the verify skill's own folder, which owns that helper. A skill that launches a helper another skill owns names that skill.
2. The agent starts the helper the way its client allows, with that prompt.
3. The helper returns the same kind of report as the plugin's agent.

### S2 · A channel checks the skills before serving them

The MCP server's build validates every shipped skill against the Agent Skills format, so that it can serve them as conformant skills.

1. The validator passes on every skill in a kit release.
2. In Claude Code, typing a skill's command still shows its argument hint.

### S3 · A skill asks the person a question in another client

An agent in another client follows the specify skill and reaches a clarifying step, so that it asks in a way its client supports.

1. The skill says what to ask and that it is a multiple-choice question with a recommended answer, without naming a client's tool.
2. In Claude Code, the agent still asks with its multiple-choice question tool.

### S4 · A maintainer changes a skill later

A maintainer edits a skill and reintroduces a client-specific name, so that the slip is caught before it ships.

1. CI fails, naming the file, the line, and the name.

## Requirements

- **R1** (FR-SKILL-01) The kit shall ship the prompt of every fresh-context helper a skill launches inside `skills/`, and each step that launches a helper shall name the helper, point to that prompt, and say to run it in a fresh context where available, else to continue in this session (DEC-19).
- **R2** (FR-SKILL-01) The plugin's agents shall run from the same prompt text as the shipped prompts, so that the two can't drift apart.
- **R3** (FR-SKILL-02) In the core tarball a release ships, every skill's frontmatter shall conform to the Agent Skills format, with each argument hint kept under `metadata`.
- **R4** (FR-SKILL-02) While the plugin is installed, each skill that has an argument hint today shall still show it.
- **R5** (FR-SKILL-03) Skill text shall name no client-specific feature (argument substitution, a plugin install folder, a client's tool name, plugin agents, hooks or session start, slash commands, plugin settings) unless it also gives a neutral alternative. A skill names another skill neutrally first, with its command after, as "the plan skill (`/jsdd:plan`)" (DEC-19).
- **R6** (FR-SKILL-03) When a skill needs a kit template or starter, it shall get it through a `jsdd` command rather than a path inside the plugin.
- **R7** (FR-SKILL-03) In the plugin, each skill shall behave as before: the same steps, questions, helpers, and files written.
- **R8** (FR-SKILL-04) If a change to `skills/` breaks R1, R3, or R5, then CI shall fail and name the file and what broke.

## Acceptance criteria

- **AC-1** Given the skills in a release, when every helper a skill launches is listed, then each has its prompt under `skills/`, and each launching step names it, points to it, and gives the fresh-context fallback. (R1)
- **AC-2** Given the plugin's agents and the shipped prompts, when their prompt text is compared, then they match. (R2)
- **AC-3** Given the core tarball of the current commit, when the Agent Skills validator runs on each skill in it, then it passes, and each skill that has an argument hint carries the same hint under `metadata`. (R3)
- **AC-4** Given the plugin installed in Claude Code, when a person types a skill's command, then the argument hint it shows today still shows. (R4, recorded manual check)
- **AC-5** Given every `skills/` file, when they are searched for the client-specific names R5 lists, then each hit has a neutral alternative in the same sentence, every `/jsdd:<name>` follows "the <name> skill", and none names a plugin install folder. (R5, R6)
- **AC-6** Given a sample project in Claude Code, when specify, plan, and verify run on one spec, then they ask the same questions, launch the same helpers, and write the same files as with the previous release. (R7, recorded manual check)
- **AC-7** Given a skill edited to name a client's tool with no alternative, or to drop a helper prompt, or with a non-conforming frontmatter field, when CI runs, then it fails and names the file and what broke. (R8)

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SKILL-01 | adds | R1, R2 |
| FR-SKILL-02 | adds | R3, R4 |
| FR-SKILL-03 | adds | R5, R6, R7 |
| FR-SKILL-04 | adds | R8 |

## Open questions

- Q: One spec for #51, #52, and #53, or three? A: One spec, so one pull request closes all three in one release, as #53 asks. (user, 2026-12-03)
- Q: How should skill text name another skill? A: Neutral first, command after: "the plan skill (`/jsdd:plan`)". Recorded as DEC-19. (user, 2026-12-03)
- Q: Does this spec settle ND-04? A: Yes, with its suggested default: "in a fresh context where available, else continue in this session", naming no mechanism. Recorded as DEC-19. (user, 2026-12-03)
- Q: R3 and R4 conflict: Claude Code shows a hint only from a top-level `argument-hint` (code.claude.com/docs/en/skills, 2026-12-03), and the Agent Skills validator rejects that key (skills-ref `validator.py`, main, 2026-12-03). A: The core tarball's copy moves `argument-hint` under `metadata`; the plugin keeps it at top level. R3 and AC-3 reworded. (user, 2026-12-03)
- For the plan (facts, not product questions): which frontmatter keys the Agent Skills validator accepts and whether Claude Code reads an argument hint from a conforming place; whether Claude Code still passes a skill's arguments when the text has no `$ARGUMENTS`; and how the plugin's agents can load a prompt that lives under `skills/`.

## Changelog

- 2026-12-03 Created, drafted from #51, #52, and #53; paraphrase approved by the user.
- 2026-12-03 Clarified: one spec for the three issues, how skills name each other, and ND-04 settled as DEC-19 (R1, R5, AC-1, AC-5).
- 2026-12-03 Planning found R3 and R4 conflict; R3, AC-3, and Scope reworded to the core tarball (user).
- 2026-12-03 Approved (by JoDi27, by running /jsdd:plan).
- 2026-12-03 Plan review: S1 step 1 says where a helper's prompt is when another skill owns it (plan D1).
- 2026-12-03 Planned: plan.md and tasks.md (11 tasks), after a plan review (one blocking finding, settled by amending constitution P3).
- 2026-12-03 Implementing (plan approved by the user).
- 2026-12-03 Verification round 1 found gaps; fixes approved, see verify-report.md.
- 2026-12-03 Amendment A1 planned (T12–T14) after a plan review; implementing (approved by JoDi27: "Do A1 here").
- 2026-12-03 Verified (round 2: converged) and closed. Capability changes merged into docs/product/capabilities/skill.md.
