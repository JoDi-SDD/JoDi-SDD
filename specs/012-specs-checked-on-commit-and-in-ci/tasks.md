# 012 · Tasks: Specs checked on commit and in CI

## Tasks

- [x] **T1** Add `jsdd validate --staged`: check the staged version of the specs in a commit → AC-6, AC-7
  - files: `bin/jsdd` (`spec_problems_in`, `spec_problems`, `cmd_validate`, `main`'s specs-folder check, `usage`), `tests/scenarios/20-commit-check.sh` (new), `docs/machine-output.md` (the option and its exit codes)
  - check: `bash tests/scenarios/run.sh 20 19`
  - Test first: the scenario's steps that call `jsdd validate --staged` directly: staged bad and disk fixed (exit 1), staged valid and disk bad (exit 0), no staged `spec.md` (no output, exit 0), only `plan.md` staged, a `depends_on` on a spec staged in the same commit and on one that is only on disk, `--json`, `--staged` with an ID (exit 2), outside a git repository (exit 2), and in a checkout with no `specs/` folder (no output, exit 0). No failure of its own exits 1. `spec_problems`' callers must not change: scenario 19 stays green.

- [x] **T2** Install the hook with `jsdd init --commit-check`: install, keep, update, refuse, and the dry run → AC-1, AC-2, AC-3, AC-4, AC-10
  - files: `bin/jsdd` (`cmd_init`, the hook's text, `usage`), `tests/scenarios/20-commit-check.sh`, `docs/machine-output.md` (the option)
  - check: `bash tests/scenarios/run.sh 20 01 12`
  - The preflight runs before anything is written (plan D5). The hook script's body can be the one line that runs the check; T3 completes it.

- [x] **T3** Make the hook stop a bad commit, stay quiet on a good one, and warn when `jsdd` cannot run → AC-5, AC-6, AC-7, AC-8, AC-9
  - files: `bin/jsdd` (the hook's text: finding `jsdd`, the three exit branches), `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20`
  - Test first: the steps that run `git commit` with the hook installed, `git commit -a` among them; a commit on a branch with no `specs/` folder; a clone's own hook holding the line init printed, with no `jsdd` on the `PATH` (AC-8); and the kit copy that is deleted after installing (AC-9). Raise the marker's number if T2's text shipped with another.

- [x] **T4** Have the init skill ask whether to install the commit check → AC-11
  - files: `skills/init/SKILL.md`, `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20 15`
  - The scenario step runs `.github/scripts/check-skills.sh skills/init`: the skill says "the commit check" and never "hook" (plan D11).

- [x] **T5** Write the CI example page → AC-12
  - files: `docs/checking-specs.md` (new), `README.md` (guides list), `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20 13`
  - The scenario step builds the core with `.github/scripts/bundle.sh`, as scenario 13 does, and runs its `bin/jsdd validate` on an invalid and then a fixed spec. Check `actions/checkout` and `gh release download` against their current documentation first (Article 6).

- [x] **T6** Describe the commit check in the workflow guide, and add the changelog entry → AC-13
  - files: `starters/specs/README.md`, `specs/README.md` (refreshed with `jsdd init`), `CHANGELOG.md` (Unreleased), `specs/constitution.md` (Project specifics: 20 scenarios), `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20 12`
  - No upgrade notice: the hook is opt-in.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | | |
| AC-2 | | |
| AC-3 | | |
| AC-4 | | |
| AC-5 | | |
| AC-6 | | |
| AC-7 | | |
| AC-8 | | |
| AC-9 | | |
| AC-10 | | |
| AC-11 | | |
| AC-12 | | |
| AC-13 | | |
