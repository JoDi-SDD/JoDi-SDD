# Skills any client can run (FR-SKILL)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-SKILL-01 · The prompt of every fresh-context helper a skill launches ships inside `skills/`, the skill points to it, and the plugin's agents run from the same text.

Last changed: 007 (2026-12-03)

- The kit shall ship the prompt of every fresh-context helper a skill launches inside `skills/`, and each step that launches a helper shall name the helper, point to that prompt, and say to run it in a fresh context where available, else to continue in this session (DEC-19).
- The plugin's agents shall run from the same prompt text as the shipped prompts, so that the two can't drift apart.

**Proven by:** AC-1: `bash .github/scripts/check-skills.sh` and `bash tests/scenarios/run.sh 15`; AC-2: `bash .github/scripts/sync-agents.sh --check` and `bash tests/scenarios/run.sh 15`

## FR-SKILL-02 · Every skill in the core tarball conforms to the Agent Skills format, with its argument hint under `metadata`, and the plugin still shows each skill's argument hint.

Last changed: 007 (2026-12-03)

- In the core tarball a release ships, every skill's frontmatter shall conform to the Agent Skills format, with each argument hint kept under `metadata`.
- While the plugin is installed, each skill that has an argument hint shall still show it.

**Proven by:** AC-3: `bash tests/scenarios/run.sh 13`, and the CI `lint` job's `skills-ref validate` on the tarball's skills; AC-4: manual check (JoDi27, 2026-12-03)

## FR-SKILL-03 · Skill text names no client-specific feature without a neutral alternative, and gets templates and starters through `jsdd`, while the plugin's behavior stays the same.

Last changed: 007 (2026-12-03)

- Skill text shall name no client-specific feature (argument substitution, a plugin install folder, a client's tool name, plugin agents, hooks or session start, slash commands, plugin settings) unless it also gives a neutral alternative. A skill names another skill neutrally first, with its command after, as "the plan skill (`/jsdd:plan`)" (DEC-19).
- When a skill needs a kit template or starter, it shall get it through a `jsdd` command (`jsdd template`, `jsdd starter`) rather than a path inside the plugin.
- In the plugin, each skill shall behave as before: the same steps, questions, helpers, and files written.

**Proven by:** AC-5: `bash .github/scripts/check-skills.sh` and `bash tests/scenarios/run.sh 15`; AC-6: manual check (JoDi27, 2026-12-03)

## FR-SKILL-04 · CI fails, naming the file, when a change to `skills/` breaks FR-SKILL-01 to 03.

Last changed: 007 (2026-12-03)

- If a change to `skills/` breaks FR-SKILL-01, the tarball frontmatter of FR-SKILL-02, or FR-SKILL-03, then CI shall fail and name the file and what broke.

**Proven by:** AC-7: `bash tests/scenarios/run.sh 15`, and CI run 47161402041 failing on a throwaway break, naming `skills/status/SKILL.md:13`

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 007 | FR-SKILL-01 | adds |
| 2026-12-03 | 007 | FR-SKILL-02 | adds |
| 2026-12-03 | 007 | FR-SKILL-03 | adds |
| 2026-12-03 | 007 | FR-SKILL-04 | adds |
