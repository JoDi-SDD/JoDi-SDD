# Backlog

Open questions and smaller follow-ups for after the current milestone. The milestone is in [PLAN.md](PLAN.md), longer-term ideas are in [ROADMAP.md](ROADMAP.md), and settled choices are in [decisions.md](docs/product/decisions.md). Finished items are removed: their specs and [CHANGELOG.md](CHANGELOG.md) record them.

## Open decisions

The plan of the light track will settle both (PLAN.md Phase 1). The options for each are in [decisions.md](docs/product/decisions.md#still-open).

- [ ] **ND-01 Name of the light-track spec type.** Suggested: `fix` only, adding `chore` if asked. The plan must also handle code that assumes today's types:
  - The type list in `cmd_new` and next's hints, `done Tn` needing tasks.md, and `done AC-n` working only on baselines (spec 001).
  - Runs: autopilot takes fix specs like features; autonomous only when the charter's `types` lists `fix` (the default stays `[feature]`). Today the charter rejects `fix`, autopilot's skip reason names a `/jsdd:fix` skill that does not exist, and `/jsdd:auto` sends a spec with no `plan.md` to `/jsdd:plan` (spec 003).
  - Fix specs commit as `[NNN] ...` in the one ID space, so the commit hook needs no change (spec 004).
- [ ] **ND-02 Review on a fix spec.** Suggested: checks plus the suite, with a reviewer when the diff touches a Must row. What the code does today:
  - Only `type = feature` needs a full-suite pass (`pr_ready`, `cmd_pr`, the run result). A fix spec needs one too: extend the rule in `run result`, `pr --ready`, and `would_park`'s `spec.approve` check to every type that changes code (spec 003).
  - `freeze --accept` reads Deviations only from plan.md (spec 001).

Settled: ND-03 (DEC-25), ND-04 (DEC-19), ND-05 (DEC-22).

## Next: after the milestone

### Improvements

- **Hand out `[P]` tasks at the same time.** When fresh contexts apply, the coordinator runs one helper at a time. Let it run a group of `[P]` tasks together. Left out of spec [013](specs/013-a-fresh-context-for-each-task/spec.md).
- **Reconsider the default of `implement.context`.** It is `session`, for autonomous runs too. Once real specs have used fresh contexts, decide whether `auto` should be the default, or suggested by the autonomous setup. Left out of spec [013](specs/013-a-fresh-context-for-each-task/spec.md).
- **Compare finished screens with their design in `/jsdd:verify`.** A task's check and the browser tests prove behavior, not that a screen looks like its design, so a wrong layout can pass verification. When a spec names designs for its screens (a board, a mockup, an image), have verify compare each finished screen and its states with them, record the evidence, and report differences as gaps. To decide: how a spec names its designs, what to do when the client cannot open them or take screenshots, and which differences count as a gap. Left out of spec [013](specs/013-a-fresh-context-for-each-task/spec.md).
- **`/jsdd:baseline` review happens only in chat.** Step 3 shows the candidate rows as a table in the conversation; write them into the draft spec (and the owner questions as `[NEEDS CLARIFICATION]` markers) first, and ask the owner to review the file. Found by spec 001.
- **Loop result counts by outcome.** `auto run --loop` reports `done` when its specs parked or ran out of budget. Keep exit 0, and add counts by outcome to the loop result. Found by spec 003.
- **A `jsdd` command for the commit-message rule,** if the MCP channel needs it: today the rule lives only in the plugin's hook (DEC-02). Found by spec 004.

### Bugs and small fixes

- **Progress should count only tasks.** `spec_facts` counts every checkbox in tasks.md, sub-bullets included, so the board can show `1/2 ready to verify` when all `**Tn**` tasks are ticked. Count only `**Tn**` (and `**AC-n**` in a baseline). Found by spec 001.
- **Report a frontmatter key written twice.** The first one wins, as `fm` reads it, so `status: draft` followed by `status: banana` is valid. Found by spec 011's verification (round 1, G4).
- **Report two spec folders with one number.** Nothing guards against `001-a` and `001-b`; `jsdd` then reads the first for one command and both for another (a claim on an invalid one reads the status of the first). Found by spec 011's verification (round 1, G4).
- **Consistent claim exit codes.** Another owner's claim exits 6, but a spec claim refused for others' task claims and a refused release exit 1. Use 6 for every "held by another". Found by spec 002.
- **`run end` in remote mode leaves `refs/sdd-claims/run-*`.** It removes only the cached run marker, never the ref on the claims remote, so other clones keep seeing the run. Delete the ref with a leased push, as release does. Found by spec 010 (verify round 1, G5); it predates the spec.
- **Queue resumes a spec-change spec under `hands-off`.** `auto queue` skips a draft spec with an approved verify report even when `spec.change` is auto, so no loop continues it. Take it when the report records `auto: spec.change`. Found by spec 003.
- **Commit check reads only the commit's own arguments.** `pre-commit-message.sh` looks for `-m` in every token and takes the first heredoc anywhere, so `python3 -m pytest && git commit -m "[003] T1 x"` is blocked; and `--no-edit` anywhere in the command skips the check. Scan only what follows the matched `commit`. Found by spec 004.
- **Guard MultiEdit and NotebookEdit.** `protect-run-files.sh` and `post-edit-status.sh` match only Edit and Write; add MultiEdit and NotebookEdit to the matchers. Bash writes stay covered by review. Found by spec 004.
- **Tickets list edge cases.** In a spec's `tickets`, a trailing YAML comment after the list (`tickets: ["#42", "#43"] # x`) drops `#43` with a confusing warning, and `#0` is accepted. Strip a trailing ` #…` after `]`, and require `#[1-9][0-9]*`. Found by spec 006 (verify round 1, G4).
- **JSON claims on jq's command line.** `status --json` and `claims --json` pass every claim to jq with `--argjson`. With a few hundred claims, that passes Windows' 32,767-character command-line limit. Pass them from a file (`--slurpfile`), as `json_wrap` does since spec 009. Found by spec 009 (verify round 1, G3).
- **`coverage --priority -` in JSON.** The text output filters NFR rows (priority `-`), but `coverage --json` compares the priority with null and lists none. Map `-` to null in `coverage_json`, or reject `-` in both outputs; `-` is not a documented value. Found by spec 009 (verify round 1, G4).
- **CONTRIBUTING.md "Layout" leaves out hooks.** Its `hooks/` row omits the `protect-run-files`, `pre-ask-park`, and `stop-autopilot` hooks. (The agents and helper prompts are listed since spec 007.)

### To decide: bug or intended

Behavior the specs found that may be fine as it is.

- **Check the form of `refs` entries.** `jsdd validate` checks that `refs` is a one-line list, not what its entries are, while FR-SPEC-28's row says "one-line lists of well-formed entries". Decide what a well-formed entry is (a requirement ID, an issue reference, a PLAN.md or BACKLOG.md item) and check it, or reword the row. Found by spec 011's verification (round 1, G4).
- **`claim` and `done` on a spec that is not planned or in-progress.** Neither refuses one today; only the skills' gates do. Decide whether they should. Found by spec 001, carried by ND-03, and left out of spec [013](specs/013-a-fresh-context-for-each-task/spec.md): no requirement of it needs this.
- **Lifecycle** (found by spec 001)
  - `done --manual` ticks a task with no check
  - A `depends_on` on a dropped spec waits forever
  - `[P]` anywhere in a title counts
  - "ready to verify" counts claim-done tasks and shows for an empty tasks.md
  - A ticked task whose claim is not done exits 0
- **Claims** (found by spec 002)
  - The Stop hook reports `JSDD_SESSION_ID`'s claims when that is set, not the hook input's session
  - `done` fails offline before ticking, and its recovery path is untested
  - Releasing a done claim before its tick is merged frees the task for worktrees without the tick
  - A spec only on another branch cannot be claimed here
  - Abandoned open claims never expire
- **Runs** (found by spec 003)
  - `auto dry-run` in autopilot prints an autonomous header and checks autonomous policies
  - A loop past midnight writes its result apart from its report
  - `run start` by ID does not check type, status, or `depends_on`
- **Hooks** (found by spec 004)
  - Commands like `env X=1 git commit` or `/usr/bin/git commit` are not checked, nor `-F <file>` or editor messages
  - `protect-run-files.sh` takes paths relative to `cwd`'s repository, not the file's
  - The missing-tools line says STATUS.md regeneration is off when only Python is missing
  - Notices are marked seen when printed
  - The board refresh matches nested spec folders, ignores `SDD_REQUIREMENTS`, and outside git runs in `$CLAUDE_PROJECT_DIR`

### Tests to add

Behavior that works today but that no scenario checks.

- **Run the CI example's whole job once.** `docs/checking-specs.md` has a GitHub Actions job and plain steps that download the core tarball of a pinned release, check its digest, and run `bin/jsdd validate`. Only the last step is tested, on a core built locally, because no release had `jsdd validate` when spec 012 closed. Releases since 0.13.0 have it: run the job against one, and fix the page if a step fails. Found by spec 012's verification (round 1, G2).
- **Lifecycle** (found by spec 001)
  - Unknown `new` type, unknown-status warning, `coverage --phase/--priority/--missing`, title escaping, `done` on a task with no check, `done AC-n` on a non-baseline, next's spike/baseline/open-questions hints, a title containing `check:`
  - A spike and the `draft` status from `new`
  - The board's Status column per status
  - Coverage, Next up, and claims in STATUS.md
  - Next's order and parked specs
  - The exact JSON schema names
  - `done` without the claim or on a ticked task
  - Coverage with several or dropped specs
  - `pr --ready` on a spec not done or parked
- **Claims** (found by spec 002)
  - The `JSDD_SESSION_ID` and `user@host` identities
  - Spec and task claims blocking each other
  - One session holding several task claims
  - Local refusal of another's release and `release --force`
  - The Stop hook's warning
  - The no-git `specs/.claims` path
  - Prune dropping an open claim on a done spec
  - Stale claims
  - Exit codes
  - The "already claimed by you" reply
  - `--mine` leaving out ID reservations
  - Offline release, done, new, and prune
  - The branch note in local mode and on explicit claims
  - Distinct owner prefixes so `done by` names the owner
- **Runs** (found by spec 003)
  - `run status` exit 5 and the budget-spent stop message
  - The `budget` and `noop` outcomes
  - `auto run` with no ID and with `--loop`
  - The doctor's config and test-command FIX
  - The `standard` preset
  - The cloud profile never widening `modes`
  - `auto queue` exit 3
  - `charter` exit 2
  - `SDD_PREVIEW_MODES`
  - `run start` exit 6 and branch recording
  - `run next` exit 3
  - The loop result file
  - `run end` writing a missing result
  - A second run-result entry
  - Config error line numbers
  - The exclude_groups name check
  - Scope keys outside `autonomous:`
  - Queue skips for blocked, autonomous type, and draft baseline
  - The unattended origin, gh, permissions, claude, jq, git identity, and remote-claims checks
  - The skill-only rules of `/jsdd:auto`
- **Hooks** (found by spec 004)
  - The claims section at session start
  - The missing-tools line
  - The notice header
  - The commit's `--no-edit`
  - Running without Python or jq
  - PLAN.md and spec.md edits
  - `--message`, `-am`, `--message=`
  - The blocked commit's stderr text
  - Exit 2 from the run hooks
  - Windows path handling outside Windows CI
  - Global options and separators in commit detection
  - Heredoc messages and `[meta]` acceptance
  - Malformed hook input
