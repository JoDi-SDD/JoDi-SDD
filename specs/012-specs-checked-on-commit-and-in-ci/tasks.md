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

### A1 · Follow-up from verify round 1

- [x] **T7** Refuse a `pre-commit` that is a symlink as a hook the kit did not write → AC-4 (A1/G1)
  - files: `bin/jsdd` (`hook_plan`), `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20`
  - Test first: a dangling symlink, and a symlink to a copy of the kit's own hook (today `keep` or `update`, which would write through the link); init exits 1 and writes nothing, the link and its target stay byte-identical, and the dry run reports `refuse`. The step runs only where `ln -s` makes a real link (`[ -L ]` holds after it): on Windows Git Bash it copies.

- [x] **T8** Make the init skill keep the option only on `keep`, and assert it and the CI example's pinned download → AC-11, AC-12 (A1/G3, A1/G2)
  - files: `skills/init/SKILL.md` (step 2), `tests/scenarios/20-commit-check.sh`
  - check: `bash tests/scenarios/run.sh 20 15`
  - Step 2 passes the option "if the user said yes, or the dry run said `keep`", not "or it is already installed", which would also pass it on `update` after a no (R10: installed and current). The scenario asserts that wording, the `keep` and `refuse` cases of step 1, and, for AC-12, that the plain steps and the job each download from the pinned release and check the digest.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 20` (ok), step "init --commit-check installs the hook, and keeps it on a second run" |
| AC-2 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "init without --commit-check installs no hook", and init without the option over the kit's altered hook and over a foreign hook (checksums equal) |
| AC-3 | pass | `bash tests/scenarios/run.sh 20` (ok), step "the kit's hook with other text is updated; init without the option leaves it alone" |
| AC-4 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "over a hook the kit did not write, init --commit-check changes nothing, exits 1, and prints the line to add", "with core.hooksPath set, or outside a git repository, it changes nothing and exits 1", and "a pre-commit that is a symbolic link is not the kit's hook, whatever it points at" (round 2; run on macOS, skipped where `ln -s` makes no link) |
| AC-5 | pass | `bash tests/scenarios/run.sh 20` (ok), step "with the hook, a commit that stages a bad spec is stopped, with the problem and what is allowed" (a real `git commit`) |
| AC-6 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "the hook checks what is being committed: a fix left unstaged does not pass, a mistake left unstaged does not block" (also `git commit -a`) and "it checks the staged version, not the one on disk" |
| AC-7 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "a commit with no spec.md goes through in silence while another spec is invalid, and so does one of a valid spec" and "on a branch with no specs/ folder, the hook lets a commit through in silence" |
| AC-8 | pass | `bash tests/scenarios/run.sh 20` (ok), step "the line init printed, in the clone's own hook, stops a bad commit with no jsdd on the PATH" |
| AC-9 | pass | `bash tests/scenarios/run.sh 20` (ok), step "when jsdd cannot be run, the commit goes through with a warning" |
| AC-10 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "the dry run says it would install the hook, and changes nothing", the dry run on the kit's hook (`keep`), and on a foreign hook (`refuse`, checksum equal, exit 0) |
| AC-11 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "the init skill asks whether to install the commit check, and passes the option only on a yes" and "the init skill keeps the option only while the check is installed and current, and each CI example pins its download and checks the digest" (round 2); both run `.github/scripts/check-skills.sh skills/init` |
| AC-12 | pass | `bash tests/scenarios/run.sh 20` (ok), steps "the docs carry a CI example: a GitHub Actions job, and the plain steps for any CI", the pinned download and the digest check asserted in each example (round 2), and "the plain steps' command, run from a copy of the kit's core, fails on an invalid spec and passes once it is fixed" |
| AC-13 | pass | `bash tests/scenarios/run.sh 20` (ok), step "the workflow guide describes the commit check, and points to the CI example" |
