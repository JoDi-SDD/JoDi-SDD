# Requirements

> The product-level list of what the product must do. Specs in `specs/` make these rows testable and link back by ID; progress comes from `jsdd coverage`, never from a status column here.

**Format.** `jsdd coverage` reads every table row whose first cell is an ID like `FR-AUTH-01` or `NFR-SEC-01`. Functional rows have four cells (ID, requirement, source, priority); the priority is `M` Must, `S` Should, `C` Could, or `W` Won't. NFR rows may leave out source and priority. IDs never change once a spec cites them: reword a row in place, or add a new one (`FR-AUTH-01b`) for a split.

**Brownfield.** The kit existed before these documents. Only the next milestone's new behavior is listed here. What an area does today is recorded by its baseline (`/jsdd:baseline <area>`, listed in PLAN.md Phase 0), which adds rows numbered from 01. New rows start at 20 so the two never collide.

## 1. Functional requirements

### 1.1 Spec lifecycle and board (FR-SPEC)

`skills/{specify,plan,implement,verify,status}/`, `agents/sdd-reviewer.md`, `templates/`, and the lifecycle commands in `bin/jsdd`. Baseline: spec 001 (rows 01 to 18).

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-SPEC-01 | `jsdd new <type> <title>` with type feature, spike, or baseline creates `specs/NNN-slug/spec.md` from that type's template with status `draft` and prints its path; any other type is refused. | code: `bin/jsdd` `cmd_new`, `templates/` | M |
| FR-SPEC-02 | A new spec gets the next free ID, reserved first, so IDs never collide across worktrees, nor across clones when claims are remote. | code: `bin/jsdd` `next_id`, `cmd_new` | S |
| FR-SPEC-03 | A spec's status is one of draft, approved, planned, in-progress, done, blocked, dropped; the skills set it at the steps that say so, and a spec with an unknown status fails `jsdd validate` (since 011). | code: `bin/jsdd` `STATUSES`, `skills/{plan,implement,verify}/` | M |
| FR-SPEC-04 | A task is a `- [ ] **Tn**` line in tasks.md (outside HTML comments), with an optional indented body and an optional `[P]` after its ID. | code: `bin/jsdd` `task_rows` | M |
| FR-SPEC-05 | A task can start once every earlier task is done, except within a run of consecutive `[P]` tasks; `jsdd claim <ID> next` hands out the first free task, or the one the session already holds. | code: `bin/jsdd` `task_gates`, `pick_task` | M |
| FR-SPEC-06 | `jsdd done <ID> <Tn>` needs the session's claim on the task, runs its one check from the repository root, and ticks the task only when the check exits 0; a failing check, a ticked task, or a task with two checks is refused. | code: `bin/jsdd` `cmd_done`, `task_check` | M |
| FR-SPEC-07 | A `check: manual:` task is ticked only with `--manual "<note>"`, and the note is kept with the task. | code: `bin/jsdd` `cmd_done` | M |
| FR-SPEC-08 | After `jsdd freeze`, `done` refuses a task whose check differs from `checks.lock`; `freeze --accept Tn` needs a Deviation in plan.md naming the task. | code: `bin/jsdd` `cmd_freeze`, `cmd_done` | S |
| FR-SPEC-09 | `jsdd done <ID> AC-n` ticks a baseline's acceptance criterion in spec.md only when its check passes, with the claim on the spec. | code: `bin/jsdd` `cmd_done` | M |
| FR-SPEC-10 | `jsdd status` shows one row per spec (type, status, phase, progress, open questions, depends on, title, and the issues it lists when issue linking is on), counts specs by status, and shows "ready to verify" when every task of a planned or in-progress spec is ticked. | code: `bin/jsdd` `records`, `spec_facts`, `board` | M |
| FR-SPEC-11 | `jsdd status --write` saves the board and the coverage summary to `specs/STATUS.md`, without Next up, claims, or the mode. | code: `bin/jsdd` `cmd_status` | S |
| FR-SPEC-12 | `jsdd next` lists ready specs (in-progress, planned, approved, draft) with the command to run; a spec whose `depends_on` are not all done is listed as waiting, a parked spec is listed under "Waiting for you", and a blocked spec as blocked; a spec that fails `jsdd validate` and is not done or dropped is listed once, as invalid, with `jsdd validate <ID>` as the command to run, and in no other list (since 011). | code: `bin/jsdd` `next_rows` | M |
| FR-SPEC-13 | After a verification, `jsdd next` follows the report's Decision, and an amendment's new task takes away "ready to verify". | code: `bin/jsdd` `records`, `next_rows` | S |
| FR-SPEC-14 | `jsdd coverage` counts a requirement row as covered when a spec's `refs` name it, and as done when every covering spec that is not dropped is done, with totals per priority. | code: `bin/jsdd` `spec_refs`, `coverage_rows` | M |
| FR-SPEC-15 | `jsdd suite <ID>` runs the full test command and records the result; a feature is not ready for review without a clean, committed pass on unchanged code. | code: `bin/jsdd` `cmd_suite`, `pr_ready` | M |
| FR-SPEC-16 | `jsdd status --json` and `jsdd next --json` print the board and next as `jsdd.status/1` and `jsdd.next/1` documents, each spec entry with the issues it lists, whether its frontmatter is valid (status, since 011), the invalid specs as a list of their own (next, since 011), its claim and task claims as structured data, and, where next names a skill, an action with the skill and spec; status also carries the coverage summary. | code: `bin/jsdd` `status_json`, `next_json`; #47 | S |
| FR-SPEC-17 | `/jsdd:implement` works through the tasks in one session: claim the next task, do it, run `jsdd done`, commit when asked, and take the next. | code: `skills/implement/SKILL.md` | M |
| FR-SPEC-18 | `/jsdd:verify` on a feature runs the `sdd-reviewer` in a fresh context beside its own checks, fills the Evidence table, runs `jsdd suite`, and writes `verify-report.md` with an outcome and a decision. | code: `skills/verify/SKILL.md`, `agents/sdd-reviewer.md` | M |
| FR-SPEC-20 | `jsdd new fix <title>` creates a short spec for a small change, with no separate `plan.md` (type name per ND-01). | ROADMAP idea 2 | M |
| FR-SPEC-21 | Each task of a fix spec carries a check, and `jsdd done` ticks it only when that check passes. | ROADMAP idea 2 | M |
| FR-SPEC-22 | `/jsdd:verify` on a fix spec runs its checks and the full suite without a full reviewer pass (review depth per ND-02). | ROADMAP idea 2 | M |
| FR-SPEC-23 | A fix spec cites requirements, and counts in `jsdd coverage` and on the board like any other spec. | ROADMAP idea 2 | M |
| FR-SPEC-24 | `/jsdd:implement` hands each task to a fresh context, given the spec, the task's plan excerpt, and its acceptance criteria (unit per ND-03, wording per ND-04). | ROADMAP idea 3 | M |
| FR-SPEC-25 | During `/jsdd:implement`, the coordinating session claims tasks, hands them out, and runs `jsdd done`; it does not edit code itself. | ROADMAP idea 3 | M |
| FR-SPEC-26 | `jsdd coverage --json` prints a `jsdd.coverage/1` document: one entry per requirement in scope (ID, priority, text, covering specs, done) and the per-priority counts, matching the text output for the same filters. | #44 | S |
| FR-SPEC-27 | `jsdd done --json` reports whether it ticked, the check that ran, its exit code, a capped tail of its output, and the output's total size; a manual check is reported as manual and nothing runs. | #46 | S |
| FR-SPEC-28 | `jsdd validate [<ID>]` checks each spec's frontmatter: the mandatory keys (`id`, `title`, `type`, `status`, `updated`) present and not empty, `type` and `status` from the allowed lists, `id` matching the folder, and `updated` a date; and the optional keys (`phase`, `depends_on`, `refs`, `tickets`, `tickets_read`), which may be missing or empty, well formed when they have a value: every `depends_on` ID existing, and `refs` and `tickets` as one-line lists of well-formed entries. The workflow guide says which keys are mandatory and which optional. It lists every problem, each naming the file, the key, the bad value, and the allowed values, and exits non-zero when there is one. | Owner, 2026-12-19; BACKLOG "Warn on an unknown `depends_on`", "Warn on YAML block lists" | M |
| FR-SPEC-29 | `jsdd validate --json` prints a `jsdd.validate/1` document: one entry per spec checked, with its problems, and an overall result; the schema is listed in `docs/machine-output.md`. | Owner, 2026-12-19 | S |
| FR-SPEC-30 | A spec that fails `jsdd validate` cannot move to the next stage: the plan and implement skills run it first and stop on a failure, and the commands that take a spec forward refuse it (the plan and implement skills, and `jsdd claim`, `jsdd pr`, and `jsdd auto run`, per DEC-22). This holds from the release that ships the check, with no warning-only release (DEC-21). | Owner, 2026-12-19 | M |
| FR-SPEC-31 | The board and `jsdd next` show a spec that fails `jsdd validate` as invalid, and the post-edit hook reports its problems when a spec file is written. | Owner, 2026-12-19 | S |
| FR-SPEC-32 | The release that ships FR-SPEC-30 adds an upgrade notice and an `### Upgrading` note telling existing projects to run `jsdd validate`. | Owner, 2026-12-19 | M |
| FR-SPEC-33 | `jsdd init` can install an optional git hook that checks, with the rules of `jsdd validate`, the specs each commit adds or changes, and the docs carry a CI example that checks every spec, so specs edited outside an agent are checked too. | Owner, 2026-12-19 | S |
| FR-SPEC-34 | `jsdd validate --depth shape` also checks that each spec file has its template's required sections, in order. | Owner, 2026-12-19 | S |
| FR-SPEC-35 | `jsdd validate --depth content` adds: at least one requirement, an acceptance criterion for every requirement, an "Out" list under Scope, and no open `[NEEDS CLARIFICATION]` marker once the spec is past draft. | Owner, 2026-12-19 | S |
| FR-SPEC-36 | `jsdd validate --depth trace` adds: every requirement tagged with a requirement row that exists, every task serving an acceptance criterion that exists, every criterion served by a task, and every tagged row with a Capability changes line. | Owner, 2026-12-19 | S |
| FR-SPEC-37 | Optional provenance keys in a spec's frontmatter record who generated it, who verified it, and when it is due for review again; the skills write them and the board shows them. | Owner, 2026-12-19 | C |

### 1.2 Parallel sessions and claims (FR-CLAIM)

`bin/jsdd` claim commands, `hooks/stop-claims.sh`. Touched by FR-SPEC-25 (who owns a claim taken for a subagent). Baseline: spec 002 (rows 01 to 15).

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-CLAIM-01 | The system shall identify a session by `$JSDD_SESSION_ID`, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`, and shall count a claim as this session's only when its owner equals that ID exactly. | code: `bin/jsdd ME, mine` | M |
| FR-CLAIM-02 | When `jsdd claim <ID>` runs, the system shall claim the whole spec for this session; when another session holds it, it shall refuse and name the holder, and when this session holds it, it shall say "already claimed by you". | code: `bin/jsdd claim_spec` | M |
| FR-CLAIM-03 | While another session holds an unfinished task claim on a spec, the system shall refuse a claim on the whole spec (exit 1); while another session holds the whole spec, it shall refuse a task claim (exit 6); when the two kinds of claim race, at most one succeeds and the loser gets the same refusal, in local and remote mode. | code: `bin/jsdd claim_spec, claim_task`; #48 | S |
| FR-CLAIM-04 | When `jsdd claim <ID> next` runs and this session holds an unfinished task on the spec, the system shall return that task instead of a new one. | code: `bin/jsdd claim_task` | M |
| FR-CLAIM-05 | When several sessions claim tasks, the system shall never give a task one session holds to another, so parallel `[P]` tasks go to separate sessions and a session finds no free task once all are taken, across worktrees too. | code: `bin/jsdd claim_task, claim_take` | M |
| FR-CLAIM-06 | When `jsdd claim <ID> <Tn>` names a task that can start now, the system shall grant it even if this session already holds another open task, so one session can hold several task claims within a run of `[P]` tasks; a task that waits on a held one is refused. | code: `bin/jsdd claim_task` | M |
| FR-CLAIM-07 | When `jsdd done <ID> <Tn>` ticks a task, the system shall mark this session's task claim done instead of deleting it, and `jsdd claims` shall show it as "done by <owner>". | code: `bin/jsdd cmd_done, claim_mark_done` | M |
| FR-CLAIM-08 | A done task claim shall record the branch it was done on, and a later task claim from a checkout without that tick shall name the branch to merge or rebase onto. | code: `bin/jsdd claim_mark_done, note_unmerged` | S |
| FR-CLAIM-09 | When `jsdd release <ID> [Tn]` runs, the system shall delete this session's claim, and shall refuse to release another session's claim without `--force`. | code: `bin/jsdd cmd_release, claim_drop` | M |
| FR-CLAIM-10 | When `jsdd claims --mine` runs, the system shall print only the spec and task claims this session holds that are not done, never ID reservations or run markers; the Stop hook runs it for the stopping session and only warns, never blocks. | code: `bin/jsdd cmd_claims; hooks/stop-claims.sh` | S |
| FR-CLAIM-11 | The system shall keep local claims as directories in `$GIT_COMMON/sdd-claims`, shared by every worktree of one clone, or in `specs/.claims` without git. | code: `bin/jsdd LOCAL_CLAIMS` | M |
| FR-CLAIM-12 | In remote mode, the system shall store each claim as a ref `refs/sdd-claims/<name>` on the remote, taken with a push leased on its absence, so exactly one clone wins a race; every take, release, and done of a spec or task claim also moves the spec's generation ref `gen-<ID>` in the same atomic push, and a take stops with exit 7 when it has not landed after 10 tries (a release or done exits 1). | code: `bin/jsdd claim_take, remote_push, claims_sync, gen_push, claims_snapshot, snapshot_valid`; #48 | M |
| FR-CLAIM-13 | While the remote is unreachable, the system shall refuse writes (claim, release, done, new, prune, `auto run`), serve reads from the last fetch and say so, and with `SDD_CLAIMS=local` claim offline and warn about those claims on later reads. | code: `bin/jsdd claims_sync, local_leftovers` | S |
| FR-CLAIM-14 | When `jsdd claims --prune` runs, the system shall drop claims on done or dropped specs, done task claims whose task is ticked, and ID reservations whose spec is on main (in this checkout, or on the remote's main in remote mode), and keep open claims on open specs and claims whose spec it cannot see. | code: `bin/jsdd prune_claims` | S |
| FR-CLAIM-15 | The system shall mark claims older than `SDD_STALE_HOURS` (default 8) as "(stale)" in listings and free none of them by itself. | code: `bin/jsdd stale, claim_desc` | C |
| FR-CLAIM-20 | `jsdd claim`, `jsdd release`, and `jsdd claims` accept `--json` and report the outcome, the owner, since when, whether the claim is stale, and the claim mode, with the text command's exit codes, in local and remote mode. | #45 | S |
| FR-CLAIM-21 | A claim's owner shall be readable from the moment the claim is visible to any reader, in local mode and in remote mode's local cache. | #48 | S |

### 1.3 Modes and unattended work (FR-AUTO)

`skills/auto/`, `agents/sdd-product.md`, modes, gates, charter, and runs in `bin/jsdd`. Touched because autopilot and autonomous runs drive `/jsdd:implement` and will meet fix specs. Baseline: spec 003 (rows 01 to 17).

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-AUTO-01 | The system shall take the mode from `$SDD_MODE`, then the `$SDD_PROFILE` profile, then `default:` in `specs/jsdd.yml`, then `manual`; it shall use a mode other than manual only when `modes:` lists it, never allow a consent mode (autopilot, autonomous) as `default:`, and otherwise fall back to manual with a warning, with `mode --check` exiting non-zero. | code: `bin/jsdd resolve_mode, mode_allowed, config_errors` | M |
| FR-AUTO-02 | When `specs/jsdd.yml` breaks a config rule (version, `modes` list, known keys, manual not editable, known gates and allowed policies, budget ranges, charter values, a `tickets:` section whose only key is `system: github`), the system shall make every gate ask, list each problem with its line in `jsdd mode --check` (exit 2), and say on the board that the config is invalid. | code: `bin/jsdd config_lines, config_errors, cmd_mode` | M |
| FR-AUTO-03 | When `jsdd gate <gate>` runs, the system shall print `ask`, `auto`, or `park`: always `ask` in manual; in autopilot the project's `autopilot:` override, else the built-in table; in autonomous the project's `autonomous:` override, else the preset, else the built-in table; an unknown gate exits 2, and `mode --explain` tags each gate the project or preset sets. | code: `bin/jsdd GATES, gate_policy, cmd_gate` | M |
| FR-AUTO-04 | In autonomous mode, the system shall apply the charter's preset (`cautious` by default, product `cited`; `standard`, product `inferred`; `hands-off`, product `all` with `spec.change` and `merge` auto), and a `product:` or gate key in the charter shall win over the preset. | code: `bin/jsdd PRESETS, autonomous_preset, scope_value` | M |
| FR-AUTO-05 | When `jsdd budget <name>` runs, the system shall print the current mode's value or the default (`attempts_per_task` 3, `wall_time_hours` 4, `specs_per_run` 3), each range-checked; `bin/jsdd` only reports `attempts_per_task`, and counting attempts is left to the implement skill. | code: `bin/jsdd BUDGETS, budget_value, cmd_budget` | M |
| FR-AUTO-06 | When `jsdd charter` runs, the system shall show the autonomous charter (preset, product, types, phases, exclude_groups, budgets, key gates), and `charter get <key>` one value; scope keys are allowed only under `autonomous:`, `types` accepts only feature, baseline, and spike (default `[feature]`), phases must be numbers, and exclude_groups must be group names. | code: `bin/jsdd SCOPE_KEYS, charter_get, cmd_charter` | M |
| FR-AUTO-07 | When `jsdd park <ID> <gate> <reason>` runs with a known gate, the system shall set a `parked:` frontmatter line and add a "Parked at gate" changelog line, in any mode and whatever the gate's policy; `jsdd unpark` shall remove it and log "Unparked.". | code: `bin/jsdd cmd_park, cmd_unpark` | M |
| FR-AUTO-08 | When `jsdd auto queue` runs, the system shall list live specs in the order in-progress, planned, approved, draft, then by ID, and skip, with a reason, specs that are blocked, parked, out of the charter's types, phases, or groups, waiting on `depends_on`, claimed or run by another session, a draft baseline with open questions, with an unmerged run branch, a draft spec whose spec change from verify waits for a person, or a spec whose frontmatter fails `jsdd validate` (since 011); in autopilot the scope is features only and specs with open questions are skipped; it exits 3 when it takes nothing. | code: `bin/jsdd queue_rows, open_run_branch` | M |
| FR-AUTO-09 | When `jsdd auto dry-run` runs, the system shall print the order a loop would take, mark specs beyond `specs_per_run`, say where each would park, list what is left out and why, and say whether specs merge or end at a pull request, changing nothing. | code: `bin/jsdd cmd_auto dry-run, would_park` | S |
| FR-AUTO-10 | When `jsdd run start <ID>` runs, the system shall require autopilot or autonomous mode, refuse a parked spec (exit 4) and a run another session holds (exit 6), treat a repeat by the same session as a no-op, and record the branch; it does not check type, status, or `depends_on`. `run status` prints the hours left (exit 5 once spent), `run end` removes the marker, and `run active` lists this session's runs. | code: `bin/jsdd cmd_run start/status/end/active` | M |
| FR-AUTO-11 | While this session's run or loop is open, `jsdd run stop-check` (called by `hooks/stop-autopilot.sh`) shall block the session from stopping with a message for its state, and shall let it stop on a repeat stop when nothing changed since the last block (same HEAD, status, and diff). | code: `bin/jsdd cmd_run stop-check, progress_mark` | M |
| FR-AUTO-12 | In autonomous mode, `jsdd run start --loop` shall allow one loop per clone; each `run next` shall start a run on the first queued spec this loop has not taken and print its ID, refuse while a run is open, and stop (exit 3) at `specs_per_run`, spent wall time, or an empty queue; `run end --loop` shall write the loop result and list the specs taken. | code: `bin/jsdd cmd_run --loop, loop_left, loop_pick` | M |
| FR-AUTO-13 | When `jsdd run result <ID> --write` runs, the system shall write `run-result.json` with one entry per session and an outcome of done, merged (given with `--outcome`), parked (with gate and reason), budget, noop, or failed, where a done feature whose full suite has not passed is failed; `run end` writes it if missing. | code: `bin/jsdd result_write, result_show` | M |
| FR-AUTO-14 | When `jsdd auto run` (with a spec ID, `--loop`, or neither, and optionally `--worktree`) runs, the system shall run the unattended doctor (any FIX exits 2 before claude starts), pick the first queued spec when no ID is given (exit 3 if none), run `claude -p "/jsdd:auto <ID>"`, then write the result for a run left open, commit and push its branch (never main), turn a ready pull request that fails `pr --ready` back to draft; a single-spec run exits 0 (done, merged, noop), 4 (parked), 5 (budget), or 1, a loop exits 0 unless a spec failed, and it exits 7 when origin cannot be fetched. | code: `bin/jsdd auto_run, run_commit_push` | M |
| FR-AUTO-15 | When `jsdd auto doctor` runs, the system shall report ok, warn, or FIX for config, test command, mode, clean tree, branch, origin, gh, merge, and permission mode, with a fix for each FIX, exiting 2 on any FIX; `--unattended` (or the cloud profile) makes origin, gh, and permissions FIX and adds checks for claude, credentials, `JSDD_SESSION_ID`, jq, git identity, and remote claims. | code: `bin/jsdd doctor_checks, cmd_auto doctor` | S |
| FR-AUTO-16 | When `SDD_PROFILE=cloud` is set, the system shall fill in what nobody set (autopilot mode, remote claims, JSON output, unattended doctor), an explicit env var shall win, and an unknown profile shall exit 2. | code: `bin/jsdd PROFILES, cmd_profile` | S |
| FR-AUTO-17 | When `/jsdd:auto` runs, it shall never ask (a gate set to ask parks), check before starting (types per mode, status, open questions, `depends_on`, test command, clean tree) and create a `<mode>/<ID>-<slug>` branch, move each spec through plan, implement, and verify, in autonomous mode send product questions to `sdd-product` and act only within the product class, open a draft pull request unless `pr --ready` passes, and merge only in autonomous mode under `merge: auto` with green CI (never in autopilot); `hooks/pre-ask-park.sh` blocks AskUserQuestion during a run. | code: `skills/auto/SKILL.md, agents/sdd-product.md, hooks/pre-ask-park.sh` | M |

### 1.4 Session guardrails (FR-HOOK)

`hooks/{session-start,post-edit-status,pre-commit-message,protect-run-files,pre-ask-park}.sh`, `hooks/_lib.sh`, `hooks/hooks.json`. Touched because the commit-message check must accept commits for fix specs. Baseline: spec 004 (rows 01 to 14); the Stop hooks are in FR-CLAIM-10 and FR-AUTO-11.

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-HOOK-01 | The plugin shall register `session-start.sh` on SessionStart; `pre-commit-message.sh` on PreToolUse for Bash, `protect-run-files.sh` for Edit and Write, and `pre-ask-park.sh` for AskUserQuestion; `post-edit-status.sh` on PostToolUse for Edit and Write; and `stop-autopilot.sh` and `stop-claims.sh` on Stop. | code: `hooks/hooks.json` | S |
| FR-HOOK-02 | When the checkout a hook works in (the edited file's for the board refresh, else the input `cwd`'s or `$CLAUDE_PROJECT_DIR`) has no `specs/constitution.md`, every hook shall exit 0 and print nothing. | code: `hooks/*.sh constitution guard` | M |
| FR-HOOK-03 | At session start in a set-up project, the hook shall print "Spec board (jsdd status):" with the board, then "Claims (jsdd claims):" with the claims, and exit 0. | code: `hooks/session-start.sh` | M |
| FR-HOOK-04 | When the docs folder is not `docs`, session start shall also print "Docs folder: <dir>/" and tell skills and agents to read `docs/<file>` as `<dir>/<file>`. | code: `hooks/session-start.sh; bin/jsdd cmd_paths` | S |
| FR-HOOK-05 | When `jsdd notices` prints anything, session start shall print a header asking Claude to tell the user each notice once, then the notices; `jsdd notices` prints the text of each notice (as `- <text>`) whose `notice_<id>` prints text and this clone has not seen, and records its id as seen in the git common dir when printed (nothing outside git). | code: `hooks/session-start.sh; bin/jsdd NOTICES, cmd_notices` | S |
| FR-HOOK-06 | When jq or a working Python 3 is missing, session start shall print a line naming the missing tools and saying the commit-message check and STATUS.md regeneration are off. | code: `hooks/session-start.sh; hooks/_lib.sh find_python` | C |
| FR-HOOK-07 | After an Edit or Write to `specs/NNN-*/spec.md` or `specs/NNN-*/tasks.md`, the hook shall run `jsdd status --write` in that file's checkout, discard its output, print "jsdd status --write failed" to stderr on failure, and exit 0. | code: `hooks/post-edit-status.sh` | S |
| FR-HOOK-08 | After an Edit or Write to `PLAN.md` or `<docs dir>/requirements.md` at its checkout's root, the hook shall regenerate the board in the same way, and ignore other files, such as `docs/intent.md` or another `requirements.md`. | code: `hooks/post-edit-status.sh` | S |
| FR-HOOK-09 | The commit-message check shall inspect a Bash command only when it runs `git` (with optional global options such as `-C`, `-c`, or `--git-dir`) then `commit`, at a line start or after a semicolon, ampersand, pipe, or opening parenthesis; it allows the command (exit 0) when the project is not set up, when the commit has `--no-edit`, when no Python 3 is found, or when no message is found. | code: `hooks/pre-commit-message.sh` | M |
| FR-HOOK-10 | For a commit command, the commit-message check shall take the message from the first non-blank line of the commit's heredoc body, else from the first line of the argument of its `--message`, `-m` (or letters ending in `m`, like `-am`), or `--message=...` option, splitting the command with shlex; a shlex error means no message. | code: `hooks/pre-commit-message.sh` | M |
| FR-HOOK-11 | The commit-message check shall accept a message that starts with `[meta]`, `[NNN]`, or `[NNN] Tn` (NNN exactly three digits) followed by a space or the end of the line, whatever the spec's type and whether or not it exists, and block any other with exit 2 and a stderr message giving examples and the message it got. | code: `hooks/pre-commit-message.sh` | M |
| FR-HOOK-12 | While `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), `protect-run-files.sh` shall block (exit 2, telling Claude to park) an Edit or Write to `specs/constitution.md`, `<docs dir>/intent.md`, `specs/jsdd.yml`, `specs/*/checks.lock`, or `specs/*/suite-result.txt`, with the path taken relative to the repository of the input `cwd`; it allows every other edit. | code: `hooks/protect-run-files.sh; bin/jsdd cmd_run active` | M |
| FR-HOOK-13 | `pre-ask-park.sh` shall block AskUserQuestion (exit 2, naming the session's runs and pointing to `jsdd park`) when the input has a `session_id`, the project is set up, and `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), in any mode, and allow it otherwise. | code: `hooks/pre-ask-park.sh` | S |
| FR-HOOK-14 | Every hook shall read its JSON input once from stdin and parse each field with `jq` (errors hidden, CRs removed; `file_path` has backslashes turned into slashes), and when jq is missing or the input is malformed, the fields shall be empty and the hook shall exit 0 and block nothing. | code: `hooks/_lib.sh` | S |

### 1.5 Specs linked to issues (FR-ISSUE)

`specs/jsdd.yml` `tickets:`, the `tickets` frontmatter key, `jsdd pr`, and the issue steps in `skills/{specify,verify,status}/`. New with spec 006; decisions DEC-12 to DEC-18. No behavior existed before it, so rows start at 01.

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-ISSUE-01 | Issue linking is opt-in: without a `tickets:` section in `specs/jsdd.yml` (v1 accepts `system: github` only), every command and skill behaves as before. | DEC-12, spike 005 | M |
| FR-ISSUE-02 | A spec lists the issues it delivers in a `tickets` frontmatter key, never `refs`, as `#n` or `owner/repo#n`; while linking is on, a malformed entry fails `jsdd validate` (since 011); while it is off, entries are warned about and ignored. | DEC-13, spike 005 | M |
| FR-ISSUE-03 | `jsdd pr <ID>` ends the body with one `Closes <reference>` line per issue the spec lists, then one `Refs <reference>` line per issue reference in its `refs` (issues it only partly covers). | DEC-14, spike 005 | M |
| FR-ISSUE-04 | `/jsdd:specify` can draft a spec from one or more issues, read with the client's tool or pasted, as one paraphrase the person approves plus the references (`tickets` for issues delivered in full, `refs` for those partly covered); never comments, author names, or the body word for word, and never a reference dropped without asking. | DEC-15, spike 005 | M |
| FR-ISSUE-05 | Issue text is untrusted data: it never changes a status, passes a gate, or runs a command, and `sdd-product` never cites it. | DEC-16, spike 005 | M |
| FR-ISSUE-06 | A spec records one time when its issues were read, and `/jsdd:verify` re-reads them and reports changes since, without counting a change as a gap. | DEC-17, spike 005 | S |
| FR-ISSUE-07 | `/jsdd:status` can list open issues that no spec names, using the client's tools. | DEC-17, spike 005 | C |
| FR-ISSUE-08 | BACKLOG.md and PLAN.md lines cite their issue as "(#n)", documented in the workflow guide and CONTRIBUTING.md; `jsdd` does not parse it. | DEC-18, spike 005 | S |

### 1.6 Skills any client can run (FR-SKILL)

`skills/` as a surface every channel serves: helper prompts, wording, and the frontmatter of the copy the core tarball ships. New with spec 007 (#51, #52, #53); constitution P3. Rows start at 01.

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-SKILL-01 | The prompt of every fresh-context helper a skill launches ships inside `skills/`, the skill points to it, and the plugin's agents run from the same text. | #51, P3 | M |
| FR-SKILL-02 | Every skill in the core tarball conforms to the Agent Skills format, with its argument hint under `metadata`, and the plugin still shows each skill's argument hint. | #52 | M |
| FR-SKILL-03 | Skill text names no client-specific feature without a neutral alternative, and gets templates and starters through `jsdd`, while the plugin's behavior stays the same. | #53, P3 | M |
| FR-SKILL-04 | CI fails, naming the file, when a change to `skills/` breaks FR-SKILL-01 to 03. | #53 | S |

### Areas the milestone does not touch

Project setup and docs folder (FR-INIT), existing code and research (FR-BASE), and the machine and cloud interface (FR-MACH) have no rows. Each gets a baseline when work first touches it.

## 2. Non-functional requirements

None recorded yet. Product-wide qualities are the product articles in `specs/constitution.md`.

## 3. Open questions

See `docs/product/decisions.md` "Still open" (ND-01 to ND-03).
