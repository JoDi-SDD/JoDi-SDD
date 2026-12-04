# 007 · Plan: Skills any client can run

## Approach

There are three changes, and one checker keeps all of them true.

1. **Helper prompts.** Each fresh-context helper's prompt moves into the skill that owns it, as `skills/<owner>/references/<helper>.md`. The plugin's agent file keeps its frontmatter, and its body stays a byte-for-byte copy of that prompt. A sync script writes the copies, and the checker fails when a copy drifts.
2. **Frontmatter.** `skills/` keeps a top-level `argument-hint`, so the plugin, which is served from the repository, still shows hints. `bundle.sh` rewrites the core tarball's copy of each `SKILL.md` to carry the hint under `metadata`, so the skills a release ships to other channels pass the Agent Skills validator.
3. **Wording.** Every skill is reworded to client-neutral text, using one fixed phrasing per feature (the table in Design). The plugin's behavior stays the same. The one plugin path the skills still use, for a starter, is replaced by a new `jsdd starter <name>`.

The checker is `.github/scripts/check-skills.sh`. It enforces R1, R2, R5, and R6 on `skills/` and `agents/`, and the tarball's frontmatter keys. CI also runs the real validator on the tarball's skills.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | Every task has a command check except T9 (the CI run), T10 (docs), and T11 (plugin behavior), which are recorded manual checks. |
| P2 Plain Markdown and one script | No rule moves out of `bin/jsdd`. `jsdd starter` only prints files. The checker and the frontmatter rewrite are bash and POSIX awk in `.github/scripts/`, which is CI and release tooling and not part of the kit. The validator runs only in CI, with Python, and the kit never needs it. |
| P3 The core never names a channel | Amended 2026-12-03 (the person's call on the plan review): a client's feature may appear in core text only as the alternative to a neutral phrasing. This plan makes `skills/` comply with the amended article, and the checker keeps it so. |
| P4 The machine contract is stable | Additive only: a new `jsdd starter` command, and tarball `SKILL.md` files with one key moved under `metadata`. The tarball layout is unchanged. Both go in `docs/machine-output.md`. The kit takes a minor release because the skills' text changes for every channel. |
| Architecture checklist: `bin/jsdd` is bash 3.2 and POSIX awk | `cmd_starter` (T2) follows it, and scenario 13 runs under `/bin/bash` 3.2 on macOS in CI. |
| Architecture checklist: Skill shape | The rewording (T5–T7) keeps every step and every named gate the `GATES` table in `bin/jsdd` lists. Reviewers diff the gate names before and after. |
| Art. 2 Tests prove acceptance criteria | AC-1, AC-2, AC-3, AC-5, and AC-7 each have a scenario step or checker run. AC-4 and AC-6 are recorded manual checks (T11). |
| Art. 3 Small, traceable increments | 11 tasks, each half a day at most. The three rewording tasks run in parallel. |
| Art. 5 Decisions are written down | DEC-19 (ND-04 and skill names) was recorded at specify. The plan's own choices are below. None is cross-cutting beyond DEC-19. |
| Art. 6 Verify current docs | Checked 2026-12-03: Claude Code skills, sub-agents, and plugins reference (code.claude.com/docs/en/skills, /sub-agents, /plugins/components, /plugins/manifest-reference). Agent Skills specification (agentskills.io/specification). skills-ref 0.1.0 at `agentskills/agentskills` main (`validator.py`, `parser.py`, `pyproject.toml`: Python ≥ 3.11, strictyaml). |

## Design

### Helper prompts (R1, R2)

| Helper | Owner skill (holds the prompt) | Plugin agent (copy) | Launched by |
| --- | --- | --- | --- |
| reviewer | `skills/verify/references/sdd-reviewer.md` | `agents/sdd-reviewer.md` | plan, verify, auto, baseline |
| product | `skills/auto/references/sdd-product.md` | `agents/sdd-product.md` | specify, plan, verify, implement, baseline, auto |
| surveyor | `skills/baseline/references/sdd-surveyor.md` | `agents/sdd-surveyor.md` | init, baseline |
| spike researcher | `skills/spike/references/spike-researcher.md` | `agents/spike-researcher.md` | spike, plan, specify |

- Each prompt is the agent's current body, reworded to the same neutral rules as the skills. Agent bodies are channel files, but they must equal the prompt, so they become neutral too.
- `.github/scripts/sync-agents.sh` rewrites each agent's body from its prompt and leaves the frontmatter (name, description, model, color, tools) untouched. The checker compares them byte for byte.
- A skill that launches a helper names the owner skill and the file. For example: "the reviewer helper (prompt: `references/sdd-reviewer.md` in the verify skill; in Claude Code, the `sdd-reviewer` agent)". The owner skill writes it as `references/sdd-reviewer.md`, one level deep, as the Agent Skills spec recommends.

### Wording rules (R5, R6, R7)

One phrasing per client feature, so that the checker can enforce it:

| Today | Neutral text |
| --- | --- |
| `$ARGUMENTS` | "the input the skill was started with" (Claude Code appends it as `ARGUMENTS:` when the text has no placeholder: code.claude.com/docs/en/skills). `specs/$ARGUMENTS-*/` becomes `specs/<ID>-*/`. |
| `${CLAUDE_PLUGIN_ROOT}/templates/x.md` | `jsdd template x` |
| `${CLAUDE_PLUGIN_ROOT}/starters/…` | `jsdd starter <name>` (new) |
| "with AskUserQuestion" | "as a multiple-choice question (your client's question tool where it has one)" |
| "Launch the `x` agent" | "Start the <role> helper in a fresh context where available, else follow its prompt in this session (prompt: `references/x.md` in the <owner> skill; in Claude Code, the `x` agent)" (DEC-19) |
| `/jsdd:x` | Every `/jsdd:x` (also with arguments, possessive, or in a `description`) has "the x skill" earlier on the same line, for example "the specify skill (`/jsdd:specify <ID>`) step 4" or "the auto skill's (`/jsdd:auto`) Product decisions rule" (DEC-19) |
| Client tool names ("Use Bash only to read", the Read, Grep, Glob, WebSearch, and WebFetch tools) | Say what the tool does: "use the shell only to read", "search the web", "fetch a page" |
| The migration from the install.sh kit (init) | "Where the kit runs as a Claude Code plugin, …": the step exists only for that channel, so the whole step is conditional |
| hooks, the Stop hook, session start, `.claude/settings.local.json`, "the Read tool" | Say what happens, with the client feature as the "where available" alternative. For example: "keep going until the run ends (where your client has a stop hook, it sends you back)". |

The checker (`check-skills.sh [skill dir…]`) fails, naming the file and line, when a file under `skills/`:

- contains `$ARGUMENTS`, `${CLAUDE_`, `AskUserQuestion`, `WebSearch`, `WebFetch`, `Grep`, `Glob`, `Bash only`, or `<Name> tool` for a client tool;
- has a `/jsdd:<name>` with no "the <name> skill" earlier on the same line;
- names an agent (`sdd-reviewer`, `sdd-product`, `sdd-surveyor`, or `spike-researcher` followed by "agent", with or without backticks) on a line with no `references/`;
- names a hook, session start, `settings.local.json`, `Claude Code`, or the plugin on a line with no "where available", "where your client", "in Claude Code,", or "where the kit runs as" alternative.

It checks by line, and a skill's line is a whole paragraph, so "the same sentence" in AC-5 is checked as "the same paragraph". The reviewer at verify reads the hits for the sentence rule.

It also fails when a `references/` file named by a skill doesn't exist, when an agent body differs from its prompt, and when the frontmatter of a tarball `SKILL.md` given with `--tarball <dir>` has keys outside the six the validator allows. With no arguments, it checks all of `skills/` and `agents/`.

### Tarball frontmatter (R3, R4)

- `.github/scripts/skill-frontmatter.awk` turns a top-level `argument-hint: X` into `metadata:` plus an indented `argument-hint: "X"`. strictyaml rejects unquoted flow-style text like `[spec ID]`, so the value is always double-quoted. A value already in double quotes (the auto skill's) is kept as it is. Otherwise `\` and `"` are escaped. When the frontmatter already has a `metadata:` block, the hint is added to it, never as a second `metadata:` key. It changes nothing else.
- `bundle.sh` reads each `SKILL.md` from the ref (`git show <ref>:<path>`, never the working tree), and writes the rewritten blobs into a temporary index (`GIT_INDEX_FILE` from `git read-tree <ref>`, `git hash-object -w`, `git update-index --cacheinfo`). It then runs `git write-tree` and `git commit-tree --no-gpg-sign` with no parent, the ref's own subject as the message, and the ref's author and committer names, emails, and dates. It archives that commit. The commit ID the archive embeds is this synthetic commit's, not the release commit's, and `docs/machine-output.md` says so. The bytes stay a function of the ref alone, so two bundles of one commit still match (scenario 13), with no tar flags that differ between GNU and BSD.

### `jsdd starter <name>` (R6)

- It prints a starter from `starters/`, with its paths pointed at the project's docs folder, the same way `jsdd init` copies it.
- Names: `constitution`, `readme` (`specs/README.md`), `intent`, `requirements`, `decisions`, `backlog`, `plan`. An unknown name exits 2 and lists the known ones, like `jsdd template`.

### CI

- The `lint` job gains two steps. `check-skills.sh` runs on the repository. Then the job bundles the current commit, extracts it, and runs `skills-ref validate` on each skill, installed from `agentskills/agentskills` at commit `83021e2be457a9b6679148719c1f6074f0ad975e` (main on 2026-12-03, skills-ref 0.1.0) under Python 3.11 (`actions/setup-python@v7`, latest v7.1.0).
- The PyPI `skills-ref` package is not used: its owner is a third party, and its project links point elsewhere.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | Helper prompts under `skills/<owner>/references/`. Launch phrasing. Checker: references exist and agent launches name them (T3, T5–T7) |
| R2 | `sync-agents.sh` and the checker's byte-for-byte comparison (T3, T4) |
| R3 | `skill-frontmatter.awk` in `bundle.sh` (T1), and the validator in CI (T9) |
| R4 | `skills/` keeps top-level `argument-hint` (unchanged). Manual check T11 |
| R5 | Wording rules (T5–T8), enforced by the checker (T4, T9) |
| R6 | `jsdd starter` (T2). `jsdd template` in plan, verify, and auto (T5–T7). The checker bans `${CLAUDE_` |
| R7 | Neutral text keeps every step, question, helper, and file. The plugin still launches the same agents with the same prompt text. Manual check T11 |
| R8 | Checker and validator steps in the `lint` job (T9). Scenario 15 proves the checker fails on each kind of break (T4) |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | Each helper prompt lives once, in the skill that owns it, and other skills point to it by skill name | A copy in every skill that launches it (about 15 copies); a separate helper skill per prompt; a shared non-skill folder under `skills/` | One copy can't drift. A helper skill would show as a skill people or the model start, and hiding it needs a key the validator rejects. A non-skill folder may break clients that read every folder in `skills/` as a skill. The kit ships its skills as one set, so a pointer by skill name resolves. |
| D2 | Agent bodies are byte-for-byte copies written by `sync-agents.sh`, checked in CI | The agent body says "read `${CLAUDE_PLUGIN_ROOT}/skills/…` and follow it" (substitution confirmed in agent bodies) | A copy keeps the prompt in the agent's system prompt exactly as today (R7). A read-and-follow body changes how the prompt arrives and adds a tool call. |
| D3 | The tarball rewrite goes through `git commit-tree` with the ref's dates | Unpack, edit, and repack with tar flags; `git archive --mtime` (Git ≥ 2.42) | It keeps `git archive`'s reproducible bytes on every Git and OS that CI runs, with no GNU and BSD tar differences. |
| D4 | `jsdd starter <name>`, apart from `jsdd template` | Accept starter names in `jsdd template` | Templates and starters are different things (a spec part, or a project file). Separate names keep `template`'s list and exit-2 message unchanged (P4). |
| D5 | The validator from git at a pinned commit, only in CI | The PyPI `skills-ref`; a reimplementation of its checks in the checker | The PyPI package's owner can't be confirmed. The checker covers the one rule that bites (allowed keys) offline, and the real validator confirms it in CI. |

## Test strategy

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-1 | `check-skills.sh` on the repository: each agent launch names an existing `references/` file. Scenario 15: a skill that names a missing prompt fails (T3, T4, T8) |
| AC-2 | `check-skills.sh`: each agent body equals its prompt. Scenario 15: an edited agent body fails, naming the file (T3, T4) |
| AC-3 | Scenario 13: the tarball's `SKILL.md` has no top-level `argument-hint`, and its `metadata.argument-hint` equals the repository's hint. `check-skills.sh --tarball`. CI's `skills-ref validate` on each tarball skill (T1, T9) |
| AC-4 | Manual: in Claude Code with the plugin from this branch, typing `/jsdd:plan` and `/jsdd:specify` shows their hints (T11) |
| AC-5 | `check-skills.sh` on the repository passes, and scenario 15 shows that each banned form fails (T4, T8) |
| AC-6 | Manual: on the `sample-crm` fixture project in Claude Code, specify, plan, and verify one spec with the plugin from this branch. Compare the questions, the helpers launched, and the files written with v0.10.0 (T11) |
| AC-7 | Scenario 15: copies of the skills with a client tool name, a missing helper prompt, and a non-conforming tarball key each make `check-skills.sh` exit 1, naming the file. The CI wiring is checked by T9 (T4, T9) |

## Risks and unknowns

- **Reword misses.** A neutral phrasing could drop an instruction the plugin relied on, such as asking with real options. Mitigation: the reworded skills are reviewed diff by diff against the wording table, and T11 runs the flows.
- **Checker false positives.** "Hook" or "plugin" can appear in a legitimate neutral sentence, for example about the project's own code. The allow phrases cover the expected cases. A line that needs an exception is reworded rather than whitelisted.
- **strictyaml.** It may reject other frontmatter: a description with `: ` or quotes. The validator in CI catches it. The awk rewrite quotes only the hint.
- **The validator is labelled "for demonstration"**, and its rules can change. It is pinned by commit, and bumped on purpose.
- **Helper prompts across skills.** A client must be able to read a sibling skill's folder to find a helper's prompt (D1). The MCP server serves every skill of a release, so it can. A client that installs one skill alone can't.
- **Templates with a docs folder.** `jsdd template plan` and `jsdd template loop-report` point their one `docs/` reference at the project's docs folder, while the plugin path read the raw file. In a project with `docs_dir` set, `plan.md` and loop reports differ in that one path from v0.10.0. That is a fix, and AC-6 expects it.
- **Agent bodies become neutral text.** The plugin's agents lose any Claude Code-specific phrasing they had. AC-6 checks that their reports still have the same sections.

## Deviations

## Amendments

### A1 · Verify round 1 (2026-12-03)

Source: verify-report.md round 1, approved by JoDi27 on 2026-12-03.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: neutral helper names where a plugin agent's name is the actor, and a checker rule | T12 (rule), T13 (wording) |
| G2 | Fix the code: init's "agents you launch" | T13 |
| G3 | Fix the code, option (a): the checker requires the fresh-context fallback on each helper launch | T12 |
| G4 | Move to BACKLOG.md: narrow the Layout item, and fix the scenario count in the constitution | T14, under this spec rather than a `[meta]` commit, since the gap came from its verify |

Design changes (changed in A1), added to the checker rules in Design:

- A backticked helper name (`` `sdd-reviewer` ``, `` `sdd-product` ``, `` `sdd-surveyor` ``, `` `spike-researcher` ``) may appear only as part of "in Claude Code, the `x` agent" or "in Claude Code, one `x` agent". Each occurrence is checked on its own, so a line with one proper alternative and one backticked actor fails. Record strings such as `auto: product, sdd-product, …` don't backtick the name, so they are unaffected.
- A line that names `references/<helper>.md` must also say "fresh context", "the same way", or "as step": it either gives R1's fallback or points back to a launch that does. The rule works per line, so in a paragraph with two launches (`plan` line 22, `specify` line 21) the verify reviewer reads both.
- "agents you launch" or "agents you start" fails: the skills say "helpers" (G2).
- T12 adds the rules, and the repository fails the checker until T13 rewords the skills. Both are pushed together, so CI is never red on the branch.

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G3: option (a), fix the checker | (b) record a Deviation | Chosen by JoDi27. R8 names R1 in full |
| A1-2 | G1's rule matches backticked names only | Also match bare names like "ask sdd-product" | Bare names appear legitimately in `auto:` record strings. Backticks are how the skills name an agent, and bare "<name> agent" is already caught |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-5 | Scenario 15: a backticked helper as the actor fails, also on a line that has a proper alternative too; "agents you launch" fails; `check-skills.sh` on the repository passes after T13 |
| AC-7 | Scenario 15: a launch with `references/` and no fallback wording fails |
