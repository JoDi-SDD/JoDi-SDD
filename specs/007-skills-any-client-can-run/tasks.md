# 007 · Tasks: Skills any client can run

## Tasks

- [x] **T1** Write the core tarball's `SKILL.md` frontmatter with `argument-hint` under `metadata`, test first → AC-3
  - files: `tests/scenarios/13-core-bundle.sh`, `.github/scripts/skill-frontmatter.awk` (new), `.github/scripts/bundle.sh`
  - check: `bash tests/scenarios/run.sh 13`
  - Steps:
    - no tarball `SKILL.md` has a top-level `argument-hint`;
    - each one's `metadata.argument-hint` is the repository's hint, double-quoted;
    - every other line of each `SKILL.md`, and every other file, matches the ref;
    - the auto skill's already-quoted hint is kept as it is, not quoted twice;
    - two bundles of one commit are still byte-identical, also with `commit.gpgSign=true` in the test repository's config.

- [x] **T2** Add `jsdd starter <name>`, test first → AC-5
  - files: `tests/scenarios/13-core-bundle.sh`, `bin/jsdd` (`cmd_starter`, usage), `docs/machine-output.md` ("The core tarball")
  - check: `bash tests/scenarios/run.sh 13 12`
  - Steps: in the tarball copy, `jsdd starter constitution` prints `starters/specs/constitution.md`. In a project with `docs_dir: docs/product`, `jsdd starter requirements` has its paths pointed there. An unknown name exits 2 and lists the names.

- [x] **T3** Move the helper prompts into their owner skills, and add `sync-agents.sh` → AC-1, AC-2
  - files: `skills/{verify,auto,baseline,spike}/references/*.md` (new), `agents/*.md` (bodies only), `.github/scripts/sync-agents.sh` (new)
  - check: `bash .github/scripts/sync-agents.sh --check`
  - Each prompt is the agent's current body, reworded by the wording table in plan.md. `--check` exits 1, naming the agent, when a body differs from its prompt. Without it, the script rewrites the bodies.

- [x] **T4** Write `check-skills.sh` and scenario 15, which proves it fails on each kind of break → AC-1, AC-2, AC-5, AC-7
  - files: `.github/scripts/check-skills.sh` (new), `tests/scenarios/15-skills.sh` (new), `.github/workflows/ci.yml` (the Windows shard list, if it names scenarios)
  - check: `bash tests/scenarios/run.sh 15`
  - Scenario 15 works on a copy of `skills/` and `agents/`. Each step expects exit 1 and the file in the message, for: a `$ARGUMENTS`; an `AskUserQuestion`; a `WebFetch`; a `/jsdd:plan` with no "the plan skill" before it on the line; an unbackticked "the sdd-surveyor agent"; an agent launch with no `references/`; a `references/` file that is missing; an agent body that differs from its prompt; a tarball `SKILL.md` with a top-level `argument-hint` (`--tarball`). A clean fixture skill passes.
  - The checker is not run on the real `skills/` yet. T9 does that.

- [x] **T5** [P] Reword the specify, plan, and implement skills → AC-5
  - files: `skills/{specify,plan,implement}/SKILL.md`
  - check: `bash .github/scripts/check-skills.sh skills/specify skills/plan skills/implement`
  - Use `jsdd template plan` and `jsdd template tasks` in place of `${CLAUDE_PLUGIN_ROOT}/templates/`. Keep every step, gate, and question.

- [x] **T6** [P] Reword the verify, status, and baseline skills → AC-5
  - files: `skills/{verify,status,baseline}/SKILL.md`
  - check: `bash .github/scripts/check-skills.sh skills/verify skills/status skills/baseline`

- [x] **T7** [P] Reword the init, spike, and auto skills → AC-5
  - files: `skills/{init,spike,auto}/SKILL.md`
  - check: `bash .github/scripts/check-skills.sh skills/init skills/spike skills/auto`
  - init: `jsdd starter constitution` in place of the plugin path, and the install.sh migration as "Where the kit runs as a Claude Code plugin, …". auto: `jsdd template run-report`, and the Stop hook and `settings.local.json` as "where available" alternatives.

- [x] **T8** Check the skill descriptions after the rewording → AC-3, AC-5
  - files: `skills/*/SKILL.md` (frontmatter `description`)
  - check: `bash .github/scripts/check-skills.sh`
  - Each description stays under 1024 characters and names other skills by the DEC-19 phrasing. The whole repository passes the checker.

- [x] **T9** Run the checker and the Agent Skills validator in CI → AC-3, AC-7
  - files: `.github/workflows/ci.yml` (`lint` job), `.github/scripts/validate-skills.sh` (new: bundle, extract, `check-skills.sh --tarball`, `skills-ref validate` for each skill)
  - check: manual: the `lint` job on this branch's pull request runs both steps, and they pass. A throwaway commit that adds `AskUserQuestion` to a skill makes `lint` fail, naming the file. Revert that commit.
  - skills-ref is installed from `git+https://github.com/agentskills/agentskills.git@83021e2be457a9b6679148719c1f6074f0ad975e#subdirectory=skills-ref` under Python 3.11 with `actions/setup-python@v7`.
  - checked: Claude, from CI on PR #60: lint ran check-skills and skills-ref (9 'Valid skill') and passed at 706e21f (run 47160513567); throwaway commit 0a59b6b adding AskUserQuestion made lint fail naming skills/status/SKILL.md:13; reverted in 6651cb1 (2026-12-03)

- [x] **T10** Document skill text rules and the release notes → AC-5
  - files: `CONTRIBUTING.md` (writing skill text: the wording table, helper prompts, `sync-agents.sh`), `CHANGELOG.md` (Unreleased), `docs/machine-output.md` (tarball `SKILL.md` frontmatter)
  - check: manual: CONTRIBUTING's rules match plan.md's wording table, and the changelog says what changed for the plugin (nothing visible) and for other channels (skills, helper prompts, `jsdd starter`, frontmatter).
  - checked: JoDi27: CONTRIBUTING's Writing skill text section and the CHANGELOG entry reviewed, they match plan.md's wording table (2026-12-03)

- [x] **T11** Check the plugin still behaves as before → AC-4, AC-6
  - files: none (recorded in Evidence)
  - check: manual: load the plugin from this branch (`claude --plugin-dir .`) in the `sample-crm` fixture. `/jsdd:plan` and `/jsdd:specify` show their hints. Specify, plan, and verify one spec, and the questions, helpers launched (as the same agents), and files written match v0.10.0, apart from the docs-folder path in `plan.md` that plan.md's Risks expects.
  - checked: JoDi27: plugin from this branch (claude --plugin-dir .): /jsdd:plan and /jsdd:specify show their hints; specify, plan, and verify on one spec ask the same questions, start the same agents, and write the same files as v0.10.0 (2026-12-03)

### A1 · Follow-up from verify round 1

- [x] **T12** Add the checker rules for backticked helper names, the fresh-context fallback, and "agents you launch", test first → AC-5, AC-7 (A1/G1, A1/G2, A1/G3)
  - files: `tests/scenarios/15-skills.sh`, `.github/scripts/check-skills.sh`
  - check: `bash tests/scenarios/run.sh 15`
  - Steps: "tell the `spike-researcher` to settle" fails, naming the line; so does a backticked actor on a line that also has "in Claude Code, the `sdd-reviewer` agent"; a launch with `references/sdd-reviewer.md` and no fallback wording fails; "give the folder to the agents you launch" fails; the demo skill still passes.
  - The repository fails the checker after this task until T13: push T12 and T13 together.

- [x] **T13** Use neutral helper names in the skills, and fix init's "agents you launch" → AC-5 (A1/G1, A1/G2)
  - files: `skills/{auto,plan,specify,spike,init}/SKILL.md`
  - check: `bash .github/scripts/check-skills.sh`
  - Lines: auto 16 (also gets a pointer back to the launch that gives the fallback), 64 (the charter comment), 101, 121; plan 23; specify 22; spike 22; init 11. Recorded strings (`auto: …, sdd-product, …`) stay as they are.

- [x] **T14** Narrow the BACKLOG Layout item and fix the constitution's scenario count → (A1/G4)
  - files: `BACKLOG.md`, `specs/constitution.md`
  - check: `grep -q "15 scenarios" specs/constitution.md`

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `check-skills.sh` exits 0; scenario 15 (missing prompt fails); launches read by hand; round 2: a launch without the fallback fails (T12) |
| AC-2 | pass | `sync-agents.sh --check` exits 0; scenario 15 (drifted body fails) |
| AC-3 | pass | `run.sh 13` ok; CI lint runs 47160513567 and 47162826270: "Valid skill" for all 9 tarball skills |
| AC-4 | pass | manual: T11, JoDi27, 2026-12-03 |
| AC-5 | pass | `check-skills.sh` exits 0; scenario 15; round 2: backticked actors and "agents you launch" fail (T12), none left in the skills (T13) |
| AC-6 | pass | manual: T11, JoDi27; gate mentions identical before and after |
| AC-7 | pass | scenario 15; CI run 47161402041 failed on 0a59b6b naming `skills/status/SKILL.md:13` |
