# 012 · Plan: Specs checked on commit and in CI

## Approach

The check itself becomes one more way to call the rules spec 011 wrote: `jsdd validate --staged` runs `spec_problems` on the staged version of each `spec.md` the commit in progress adds or changes. `jsdd init --commit-check` writes a short `pre-commit` script into the clone's hooks folder that calls it; the script holds no rule. It carries a marker line, so the kit recognises its own file, updates it, and refuses to touch any other. A project with its own hook or a hook manager adds the one command by hand. For CI, a new page in `docs/` shows a GitHub Actions job and the plain steps: get the kit's core tarball, run `bin/jsdd validate`. The init skill asks, and the workflow guide describes all of it.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 (the agent can't tick its own boxes) | The hook and the CI job are machine checks that need no agent; they add a check, and pass no gate. |
| P2 (plain Markdown and one script) | The rule stays in `spec_problems` (DEC-23). The hook is POSIX `sh` that only calls `jsdd`; its text lives in `bin/jsdd`, so there is no new file in the kit and the core tarball's layout is unchanged. `--staged` uses bash 3.2, POSIX awk, and git. No new state in the project: the hook is a file in the clone's git folder. |
| P3 (the core never names a channel) | `bin/jsdd`, the init skill, and the workflow guide name git, which is no client or channel. GitHub Actions is named in `docs/checking-specs.md`, and once in the workflow guide (`starters/specs/README.md`), which says the example has "a GitHub Actions job" and links to that page; it is a CI system, not a client or a channel, so P3 holds (changed in A1). The init skill calls it "the commit check" and never uses the word "hook", which `.github/scripts/check-skills.sh` reads as a client's feature (D11); the scenario runs that script on `skills/init`. |
| P4 (the machine contract is stable) | Additive only: a new option `--staged` on `jsdd validate` (same `jsdd.validate/1` document, same exit codes: 0, 1 for an invalid spec, 2 for wrong usage), and a new option `--commit-check` on `jsdd init`. Both go in `docs/machine-output.md`. No tarball change. |
| Article 1 (happy path first) | One hook, for one git event, installed and nothing else: no removal option, no editing of others' hooks, no workflow file written by init (spec Scope). |
| Article 2 (tests prove ACs) | Every AC maps to a step of the new scenario `20-commit-check.sh`. |
| Article 3 (small increments) | Six tasks, each one commit, each leaving the suite green. |
| Article 5 (decisions are written down) | D1, D4, and D6 bind the later commit-message git hook (ROADMAP idea 10): DEC-24 in `docs/product/decisions.md`. |
| Article 6 (verify current docs) | The git behavior the design relies on was run on git 2.56.0 on 2026-12-20, not taken from memory: see Risks. The CI example uses `actions/checkout@v4`, the version the kit's own CI runs, and the `gh` command the hosted runners carry; T5 checks both against their current documentation before writing them. |
| Architecture checklist: rules live only in `bin/jsdd` | The hook, a project's own hook, and the CI job all call `jsdd validate`. |
| Architecture checklist: skill shape, gates | The init skill gains a question in its step 1, beside the docs-folder question. The init skill has no gates today (its questions set up a project; they move no spec), so no `GATES` row is added and scenario `05-modes` is untouched. |
| Architecture checklist: one scenario per workflow | New `tests/scenarios/20-commit-check.sh`. |

## Design

### `spec_problems` reads from a folder and an ID list (refactor)

Today `spec_problems [<ID>]` lists the files with `spec_mds`, collects the IDs that exist from the folders on disk, and runs its awk in `$ROOT`. Split it:

- `spec_problems_in <dir> <ids>`: the awk, unchanged, reading file names (`specs/NNN-slug/spec.md`) on stdin, opening them under `<dir>`, with `<ids>` as the IDs that exist. It still prints the file from the repository root, so every caller's output is the same.
- `spec_problems [<ID>]`: as today, `spec_mds "$1" | spec_problems_in "$ROOT" "<ids from the folders>"`. Its callers do not change.

The awk stays the one place that holds a rule.

### `jsdd validate --staged [--json]` (new option)

The commit check, as a command (R5). It needs a git repository; outside one, or with an ID as well, it prints the usage or the reason and exits 2.

Exit 1 means one thing only, "a spec in the commit is invalid", because the hook stops a commit on it (D4). So `main` lets `validate --staged` through its "no specs/ folder" check, which exits 1 for other commands: on a checkout with no `specs/` (a branch from before the kit, a pages branch) nothing staged matches, and the command is silent and exits 0. Every failure of its own (git, `mktemp`) is caught and exits 2, never 1, although the script runs under `set -e`.

1. **Which specs.** `git -c core.quotePath=false diff --cached --name-only --diff-filter=ACMR -- specs`, run in `$ROOT` (the setting keeps git from quoting a path with other than ASCII characters), kept to the lines that match `specs/NNN-<slug>/spec.md`. That is every `spec.md` the commit adds, changes, or renames to; a deleted one is not listed, and neither is a spec of which only `plan.md` or `tasks.md` changed. It works before the first commit too.
2. **None:** print nothing, exit 0 (R7). With `--json`, the document with `checked: 0`.
3. **Their staged version.** `git checkout-index --prefix="<tmp>/" --stdin` writes those files, as staged, under a temporary folder (`mktemp -d`, removed on exit by a trap). `spec_problems_in "<tmp>"` checks them there. The version on disk is never read (R5).
4. **The IDs that exist**, for `depends_on`: the spec folders in the index, `git ls-files -- 'specs/[0-9][0-9][0-9]-*/spec.md'`, so a dependency added in the same commit counts and one that exists only on disk does not (D2).
5. **Output.** As `jsdd validate`: one line per problem, `specs/011-x/spec.md: status 'banana' is not allowed (…)`, then `1 of 2 specs invalid`, exit 1 (R6); with none, `2 specs valid`, exit 0. `--json` prints `jsdd.validate/1` with the same fields. `cmd_validate` shares its printing between the two paths.

Whether ticketing is on (for `tickets` entries) is still read from `specs/jsdd.yml` on disk: see Risks.

### The hook script

Written by `jsdd init --commit-check` as `pre-commit` in the clone's hooks folder, mode 755. POSIX `sh`, so it runs on Linux, macOS, and Git for Windows:

```sh
#!/bin/sh
# jsdd commit check 1
# Installed by `jsdd init --commit-check`. Checks the frontmatter of the specs in a
# commit (`jsdd validate --staged`). To remove it, delete this file.
# Do not edit it: `jsdd init --commit-check` replaces it. Put your own lines in
# a hook of your own that also runs the command above.
jsdd=jsdd
command -v jsdd >/dev/null 2>&1 || jsdd='<the path of bin/jsdd that installed it>'
out=$("$jsdd" validate --staged 2>&1); rc=$?
case $rc in
  0) exit 0 ;;
  1) printf '%s\n' "$out" >&2
     echo "jsdd: commit stopped. Fix the frontmatter, stage it (git add), and commit again." >&2
     exit 1 ;;
  *) echo "jsdd: the specs in this commit were not checked (jsdd could not run: exit $rc)." >&2
     echo "jsdd: put jsdd on your PATH, or run 'jsdd init --commit-check' again from a session where it runs." >&2
     exit 0 ;;
esac
```

- **Marker.** The second line, `# jsdd commit check <n>`, is how the kit recognises its own file. The number rises when the script's text changes.
- **Finding `jsdd`.** The one on the `PATH` first, so a session's own kit is used; else the absolute path of the `bin/jsdd` that installed the hook (`$PLUGIN_DIR/bin/jsdd`, single-quoted, with any quote in it escaped). A terminal or an editor usually has no `jsdd` on its `PATH`, so the recorded path is what makes the hook work outside an agent.
- **Exit codes.** 0: quiet, also when specs were checked and passed. 1: the problems, a hint, and the commit stops (R6). Anything else, 127 for "not found" included: the warning, and the commit goes through (R8, D4).

### `jsdd init --commit-check` (new option)

`cmd_init` gains the option. Without it, nothing below runs, and no hook is added or changed (R2).

A preflight runs right after the options are parsed, before anything is written (beside the docs-folder and old-kit checks), and settles one action:

| State | Action | Output line |
| --- | --- | --- |
| Not a git repository (`GIT_COMMON` empty) | refuse | `not a git repository: a git hook needs one` |
| `core.hooksPath` is set (`git config core.hooksPath`) | refuse | names the setting and its value |
| `pre-commit` exists in the hooks folder without the marker line | refuse | names the file as not the kit's |
| No `pre-commit` there | install | `install  <path>` |
| The kit's hook, identical to what it would write now | keep | `keep     <path>` |
| The kit's hook, different (older text, or another recorded path) | update | `update   <path>` |

The hooks folder is `$GIT_COMMON/hooks` (the clone's own, shared by its worktrees), created when missing. Git's `pre-commit.sample` is not a hook and is ignored.

- **Refuse, without `--dry-run`:** the reason and "Nothing changed." on stderr, then the line to add to the existing hook or hook manager, with a note that it exits 1 when a spec in the commit is invalid. The line is the command with the path of the `bin/jsdd` that printed it, `'<path>/bin/jsdd' validate --staged`, since `jsdd` is usually not on the `PATH` where a git hook runs (D8); a second line says that `jsdd validate --staged` does where it is, which is the form to use in a file that is committed. Exit 1. Nothing was written, not even the starters (R4, D5).
- **Otherwise** init runs as today and prints a `Git hook:` section after `Settings:` with the action's line; `install` and `update` write the file (R1, R3).
- **`--dry-run`:** the same section with the line it would act on, `refuse` and its reason and command included, and nothing written; it exits 0, as a dry run reports and does not fail (R9, D7).

`usage` gains the option.

### The init skill

`skills/init/SKILL.md`, in words that pass `check-skills.sh` (D11):

- **Step 1.** The dry run it already starts with becomes `jsdd init --dry-run --commit-check`, so its output has the `Git hook:` section. A new bullet after the docs-folder question reads that section:
  - `install` or `update`: ask as a multiple-choice question whether to install the commit check, saying what it does (git checks the specs in each commit, in this clone only; each person installs their own), with no option recommended.
  - `keep`: it is installed and current; do not ask, and keep the option for step 2.
  - `refuse`: show the reason and the command to add, do not ask, and run step 2 without the option. That covers a project that is not a git repository, so the skill needs no test of its own for one.
- **Step 2.** Pass `--commit-check` to `jsdd init` (and to its second dry run) only on a yes, or on `keep` (R10).

### The CI example: `docs/checking-specs.md` (new page)

A short page, "Checking specs outside an agent", linked from the README's list of guides:

- **The commit check:** how to install it, and what it does, in a few lines, pointing to the workflow guide for the detail.
- **The plain steps**, for any CI system: download `jsdd-core-vX.Y.Z.tar.gz` from the kit's release, check its `sha256` digest, unpack it, and run `bin/jsdd validate` from the project's root. It needs bash and awk only; no jq, no agent, no plugin. It exits 1 and lists the problems when a spec is invalid.
- **A GitHub Actions job** doing those steps on `pull_request` and on pushes to the main branch: `actions/checkout@v4`, then `gh release download` of the pinned release's tarball (the first release that has `jsdd validate`, named in the page as the version to replace), the digest check, and `bin/jsdd validate`.
- **Why both:** the hook checks only the specs in a commit and can be skipped; the job checks every spec, for everyone.

### The workflow guide and the rest

- `starters/specs/README.md` (and this repository's `specs/README.md`, which `jsdd init` refreshes from it): a subsection "Checking specs outside an agent" after the frontmatter table (R12), saying how to install the hook, that each clone installs its own, that it checks only the specs a commit adds or changes and in their staged version, that a commit goes through with a warning when `jsdd` cannot be run, that deleting `.git/hooks/pre-commit` removes it, the command for an existing hook or hook manager, and a link to the CI example by its full URL, as the guide links the glossary. The Commands list gains `jsdd init --commit-check` and `jsdd validate --staged`.
- `docs/machine-output.md`: the two options, and the exit codes of `validate --staged`.
- `README.md`: the new page in its guides list. `CHANGELOG.md`: an Unreleased entry. No upgrade notice: the hook is opt-in, so nothing is asked of existing projects.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | `jsdd init --commit-check`: the `install` action and its output line; the hook script |
| R2 | `cmd_init` runs the preflight and the `Git hook:` section only with the option |
| R3 | The `keep` and `update` actions, told apart by comparing the file with what the kit would write |
| R4 | The preflight's three `refuse` states, before anything is written; the printed command; exit 1 |
| R5 | `jsdd validate --staged`: the staged list, `git checkout-index` into a temporary folder, `spec_problems_in` |
| R6 | `--staged` prints as `jsdd validate` and exits 1; the hook's branch for exit 1 |
| R7 | `--staged` with no staged `spec.md` prints nothing and exits 0; the hook's branch for exit 0 is quiet |
| R8 | The hook's fallback to the recorded path, and its branch for any other exit code |
| R9 | `--dry-run` prints the action's line and writes nothing |
| R10 | The init skill's question in step 1 and the option in step 2 |
| R11 | `docs/checking-specs.md`: the plain steps and the GitHub Actions job |
| R12 | The workflow guide's subsection "Checking specs outside an agent" |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | The hook is a short script that calls `jsdd validate --staged`; the check is a `jsdd` command (DEC-24) | The rules written in the hook script; a hook that calls `jsdd validate <ID>` per spec on the files on disk | One rule source (P2, DEC-23). A command is also what R4's "command to add" needs, and it reads the staged version, which a hook calling plain `validate` could not (R5). |
| D2 | The staged version is read with `git checkout-index --prefix` into a temporary folder, and the IDs that exist come from the index | `git show :path` per file into awk; reading the IDs from the folders on disk | One git call for any number of specs, and the awk keeps reading files, unchanged. IDs from the index keep the whole check "as committed": a dependency that is only on disk would not be in the commit. |
| D3 | The git event is `pre-commit` | `commit-msg`; `pre-push` | It runs before the message is asked for, and it is where a staged-content check belongs. `commit-msg` stays free for ROADMAP idea 10's message rule. `pre-push` would let the bad spec into local history. |
| D4 | The hook stops a commit only on exit 1 from the check; any other failure warns and lets it through (DEC-24) | Stop the commit on any non-zero exit | Exit 1 means "a spec is invalid" (P4). Anything else is the kit failing, not the spec, and the owner chose that a person without a working kit is never locked out (spec, Open questions). The CI job is the backstop. |
| D5 | A refused install stops the whole `jsdd init` before it writes anything, with exit 1 | Do the rest of init and skip the hook, exit 0 with a warning | R4 says "change nothing". A script that asked for the hook learns from the exit code that it did not get it. Running init again without the option does the rest. |
| D6 | The kit recognises its hook by a marker line, and treats `core.hooksPath` being set as hooks kept elsewhere (DEC-24) | Compare the whole file with known versions; install into the folder `core.hooksPath` names | A marker survives text changes between versions (R3's update). A folder set by `core.hooksPath` is usually committed and written by a hook manager, which the owner chose the kit never edits. |
| D7 | `--dry-run` reports a refusal and exits 0 | Exit 1 as the real run does | A dry run lists what would happen, as it does for every other section, and the init skill reads it to decide whether to offer the hook (R9, AC-10). |
| D8 | The hook records the absolute path of the `bin/jsdd` that installed it, and tries the `PATH` first | Only the `PATH`; only the recorded path | Outside an agent `jsdd` is usually not on the `PATH`, so the `PATH` alone would warn on nearly every commit. The `PATH` first means a session uses its own kit, and a recorded path that went stale after an upgrade only matters outside a session. |
| D9 | The CI example gets the kit from the core tarball of a pinned release | Install an agent client and the plugin in CI; clone the kit's repository | The tarball is the documented, pinned way to use the kit without a client (`docs/machine-output.md`), and `validate` needs only bash and awk. |
| D11 | The option is `--commit-check`, and the init skill says "the commit check" | `--git-hook`, with `check-skills.sh` taught that a git hook is no client's feature | `check-skills.sh` flags the word "hook" on any skill line without a neutral alternative, and CI's lint job would fail on the init skill. Naming the option for what it does needs no change to that check, and reads better in the skill's question. |
| D10 | `validate --staged` prints `N specs valid` on success, as `validate` does, and the hook hides it | `--staged` silent on success | A person running the command by hand gets an answer; the hook stays quiet because it prints the output only on exit 1. R7's silence is for a commit with no `spec.md`. |

## Test strategy

All in the new scenario `tests/scenarios/20-commit-check.sh`, in a throwaway repository, through real `git commit` calls where the AC names one.

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-1 | Step: `jsdd init --commit-check` in a clone with no hook writes `.git/hooks/pre-commit`, executable, with the marker, and prints `install`; a second run prints `keep` and the file is byte-identical. |
| AC-2 | Step: `jsdd init` without the option in a clone with no hook adds none; in a clone with the kit's hook altered, and in one with a foreign hook, it leaves the file byte-identical. |
| AC-3 | Step: a `pre-commit` with the marker line and other text is replaced, and init prints `update`. |
| AC-4 | Steps: a foreign `pre-commit`; `core.hooksPath` set; and a folder that is no git repository. In each, `jsdd init --commit-check` exits 1, names the reason, and (first two) prints `jsdd validate --staged`; the hook file and the starters are as before (no `specs/README.md` appears in a project not yet set up). |
| AC-5 | Step: with the hook installed, stage a `spec.md` with `status: banana` and run `git commit`: it fails, `git log` has no new commit, and the output has the file, `status 'banana'`, and the allowed statuses. |
| AC-6 | Steps: staged `banana`, fixed on disk only: `git commit` is stopped. Staged valid, `banana` on disk only: the commit is made. The same two through `jsdd validate --staged` alone, by exit code. Also `git commit -a` with a bad spec is stopped (git's temporary index). |
| AC-7 | Step: with an invalid spec already committed (made with `--no-verify`), a commit of a code file, and a commit that changes only another, valid spec, both succeed; the first prints nothing from the hook. And on a branch with no `specs/` folder, with the hook installed, a commit succeeds and prints nothing. |
| AC-8 | Step: a clone with its own `pre-commit` holding the exact line `jsdd init --commit-check` printed when it refused, committing with a `PATH` that has no `jsdd`: a staged `banana` stops the commit with the same problem line. |
| AC-9 | Step: install the hook from a copy of the kit, delete the copy, and commit a spec with a `PATH` that has no `jsdd`: the commit is made and the output has "were not checked" and "jsdd init --commit-check". |
| AC-10 | Step: `jsdd init --commit-check --dry-run` in a clone with no hook, with the kit's hook, and with a foreign hook prints `install`, `keep`, and `refuse`, exits 0, and no file under `.git/hooks` or the project changes. |
| AC-11 | Step: `skills/init/SKILL.md` step 1 asks about the commit check, and step 2 passes `--commit-check` only on a yes (grep on the skill text, as scenario 19 does for the plan and implement skills); and `.github/scripts/check-skills.sh skills/init`, run by the step, passes. |
| AC-12 | Steps: `docs/checking-specs.md` has a GitHub Actions job and the plain steps, both running `bin/jsdd validate`; and a copy of the core built by `.github/scripts/bundle.sh` (as scenario 13 does) runs `bin/jsdd validate` in a project with one invalid spec (exit 1, the problem listed) and again once it is fixed (exit 0). |
| AC-13 | Step: the workflow guide's subsection names `jsdd init --commit-check`, "each clone", the specs a commit adds or changes, the warning when `jsdd` cannot be run, `.git/hooks/pre-commit` as the file to delete, and the CI example's link; and `specs/README.md` equals `jsdd starter readme`. |

## Risks and unknowns

- **Git behavior the design relies on**, each run on git 2.56.0 (2026-12-20): `git diff --cached --name-only` lists staged files before the first commit; `git checkout-index --prefix --stdin` writes the staged version, not the one on disk; inside a `pre-commit` hook, `GIT_INDEX_FILE` points at git's temporary index for `git commit -a` and `git commit <paths>`, and both commands above follow it; `GIT_INDEX_FILE` can be relative (`.git/index`), so `--staged` runs its git commands from `$ROOT`. CI also runs the scenario on Linux and on Windows Git Bash, with their git versions.
- **Windows.** The hook is `sh` and git for Windows runs hooks through its own `sh`; the recorded path is a POSIX-style path from Git Bash. If the scenario's hook steps fail on Windows CI, the fix is in the recorded path's form, and goes in Deviations.
- **A stale recorded path.** After a kit upgrade the path of the `bin/jsdd` that installed the hook may be gone. Inside a session the `PATH` still finds `jsdd`; outside, the hook warns and says to run `jsdd init --commit-check` again. Nothing refreshes it automatically: BACKLOG.md "Next" if it proves a nuisance.
- **Ticketing is read from disk.** Whether `tickets` entries are checked depends on `specs/jsdd.yml` as it is on disk, not as staged. A commit that turns ticketing on and adds a malformed `tickets` entry at once is the only case that differs, and the CI job catches it.
- **A merge.** A commit that concludes a merge with conflicts runs `pre-commit` and checks every `spec.md` the merge brings in. A merge without conflicts does not run `pre-commit` at all. Both are as git has it; the CI job covers the second.
- **A hook manager installed later.** If a clone sets `core.hooksPath` after the kit's hook was installed, git stops running the kit's hook without a word. The workflow guide says to add the command to the manager; nothing detects it.
- **The GitHub Actions job is never run by a test.** The scenario runs the plain steps' `bin/jsdd validate` on a bundle built locally, and only greps the page for the job and for the download and digest steps. T5 runs the job's commands once by hand against the latest release, as far as that release allows, and notes it in Evidence.
- **An edited kit hook.** `update` rewrites any file that carries the marker, so lines a person added to it are lost. The hook's header and the workflow guide say not to edit it.
- **Speed.** The hook adds one `jsdd` start and three git calls to a commit that touches a spec, and one `jsdd` start and one git call to any other. T1 notes the time on Windows CI if it is over half a second.

## Deviations

- **T2:** init's section is headed `Commit check:`, not `Git hook:` as the Design has it. The init skill must name the section, and `check-skills.sh` flags the word "hook" on a skill line (D11).
- **T2:** `docs/machine-output.md` documents `validate --staged` (T1) but not `init --commit-check`: that page has no entry for `jsdd init` or its other options, so the option is in `usage`, the workflow guide, and `docs/checking-specs.md` instead.
- **T2:** the hook's full text was written in T2, not completed in T3; T3 added the steps that run `git commit` and needed no change to it, so the marker stays at 1.
- **T5:** the GitHub Actions job uses `actions/checkout@v7`, not `@v4`: v7.0.1 is the action's latest release (checked 2026-12-20, Article 6). `gh release download`'s `--repo`, `--pattern`, and `--output` were checked against gh 2.87.3.
- **A1/G4:** the temporary folder of `validate --staged` is not "removed on exit by a trap", as the Design has it: each path removes it explicitly. `bin/jsdd` keeps one exit trap, for claims, and the folder lives for a few tens of milliseconds; an interrupt in that window leaves a `jsdd.XXXXXX` folder in the temporary folder.
- **A1/G5:** the workflow guide names "a GitHub Actions job"; the plan's P3 row said GitHub Actions would be named only in `docs/checking-specs.md`. The guide keeps its wording, which tells a reader at once that a ready job exists, and the P3 row is corrected (chosen by the owner).
- **A1/G6:** the init skill passes `--commit-check` to its first dry run and to the real run, not "to its second dry run" as the Design has it: the later dry runs only check the docs folder and the old kit references.
- **T5:** the job's download and digest steps were not run by hand, as Risks said T5 would: no release has `jsdd validate` yet, and nothing was downloaded. What was checked: release v0.12.2 has the asset `jsdd-core-v0.12.2.tar.gz` with a `sha256` digest, the names the example relies on. The scenario runs the last step, `bin/jsdd validate`, on a core built locally.

## Amendments

### A1 · Verify round 1 (2026-12-20)

Source: verify-report.md round 1, approved by Jose Carpinteiro, 2026-12-20.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: a `pre-commit` that is a symlink, dangling or not, is a hook the kit did not write | T7 |
| G2 | Change the spec: AC-12 | spec.md AC-12 reworded by the specify step; BACKLOG.md "Next": run the CI example's whole job against the first release that has `jsdd validate`. T8 adds the assertions for the download and the digest check that AC-12 now names in each example |
| G3 | Change the spec: R10 and AC-11 | spec.md R10 and AC-11 reworded by the specify step; the skill's step 1 stays as built, and T8 tightens step 2's wording to `keep` and adds the assertions for the cases AC-11 now names |
| G4 | Record a Deviation | Deviations row A1/G4 |
| G5 | Record a Deviation, and correct the P3 row | Deviations row A1/G5; Constitution check P3 (changed in A1) |
| G6 | Record a Deviation | Deviations row A1/G6 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: `hook_plan` reads "a hook is there" as the file existing or being a symlink (`-e` or `-L`), and a symlink never counts as the kit's own, whatever it points at | Follow the symlink and read the marker from its target | The kit writes a regular file. A symlink was put there by a person or a hook manager, and writing through it would change a file outside the hooks folder, which DEC-24 rules out. |
| A1-2 | G2: option a, change the spec | (b) a scenario step running the page's digest and unpack lines on a local tarball | Chosen by the owner. No release has `jsdd validate`, so no test can run the download today. |
| A1-3 | G3: option a, change the spec; the skill keeps the option on `keep` | (b) the skill drops the option on `keep` | Chosen by the owner: init's report then shows the check is in place, and nothing is written. |
| A1-4 | G5: option b, record a Deviation and correct the P3 row | (a) reword the workflow guide | Chosen by the owner. |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2, DEC-24 | T7 keeps the kit from writing through, or over, a file it did not write. |
| P3 | Corrected in place: GitHub Actions is a CI system, named in the docs page and once in the workflow guide. No client or channel is named. |
| Article 2 | T7 and T8 add scenario steps; AC-12 now states what its step runs. |
| Article 4 | The spec was changed first (G2, G3), then this plan. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-4 | Scenario 20, new step, run only where `ln -s` makes a real link: a `pre-commit` that is a dangling symlink, and one that points at a copy of the kit's own hook: `jsdd init --commit-check` exits 1, names it as not the kit's hook, prints the line to add, and writes nothing (no `specs/`, the link and its target unchanged); the dry run reports `refuse`. |
| AC-11 | Scenario 20, the init skill step, extended: the skill's text says that on `keep` it does not ask and keeps the option, and that on `refuse` it shows the reason and the line, does not ask, and leaves the option out; and that step 2 passes the option on a yes or on `keep` only. |
| AC-12 | Scenario 20, the CI example step, extended: the plain steps and the job each download from the pinned release (`releases/download/$JSDD_VERSION`, `gh release download "$JSDD_VERSION"`) and check the digest (`sha256sum -c` in both). `bin/jsdd validate` from a core built locally, as before. |

#### Risks

- The whole CI job stays unrun until a release has `jsdd validate`: BACKLOG.md "Next".
- T7's step cannot run on Windows CI, where `ln -s` copies (`.github/scripts/smoke.sh` records it): the symlink case is proven on Linux and macOS only.
