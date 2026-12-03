---
id: 003
title: "Modes and unattended work: current behavior"
type: baseline
status: done
phase: 0
depends_on: []
refs: ["PLAN.md: Baseline: Modes and unattended work", "FR-AUTO-01", "FR-AUTO-02", "FR-AUTO-03", "FR-AUTO-04", "FR-AUTO-05", "FR-AUTO-06", "FR-AUTO-07", "FR-AUTO-08", "FR-AUTO-09", "FR-AUTO-10", "FR-AUTO-11", "FR-AUTO-12", "FR-AUTO-13", "FR-AUTO-14", "FR-AUTO-15", "FR-AUTO-16", "FR-AUTO-17"]
updated: 2026-12-03
---

# 003 · Modes and unattended work: current behavior

<!--
A baseline records what an area of an existing product already does, so the requirements it covers count as done
without being built again. It is written by /jsdd:baseline from a survey of the code, confirmed by the user, and
closed by /jsdd:verify once every acceptance criterion's check passes. It describes the code as it is today: a bug
found along the way is a finding (a BACKLOG item or a new spec), never a requirement here.
Progress counts the checkboxes in Acceptance criteria. Each is ticked only by `jsdd done 003 AC-n`, which runs its check.
-->

## Area

Modes and unattended work: the runtime modes (manual, autopilot, autonomous) and how one is chosen and consented to, gates and their policies, parking and unparking, the autonomous charter, the headless run (`jsdd auto run`) with its budgets and run report, and the `sdd-product` agent's decisions.

Code: `skills/auto/`, `agents/sdd-product.md`, and the mode, gate, park, charter, budget, and run commands in `bin/jsdd`.

Prompted by PLAN.md Phase 0 "Baseline: Modes and unattended work", ahead of Phase 1: autopilot and autonomous runs drive `/jsdd:implement` (which FR-SPEC-24 and 25 change to hand each task to a fresh context) and will meet the new fix specs (FR-SPEC-20 to 23).

## Current behavior

- **R1** (FR-AUTO-01) The system shall take the mode from `$SDD_MODE`, then the `$SDD_PROFILE` profile, then `default:` in `specs/jsdd.yml`, then `manual`; it shall use a mode other than manual only when `modes:` lists it, never allow a consent mode (autopilot, autonomous) as `default:`, and otherwise fall back to manual with a warning, with `mode --check` exiting non-zero. (`bin/jsdd resolve_mode, mode_allowed, config_errors`)
- **R2** (FR-AUTO-02) When `specs/jsdd.yml` breaks a config rule (version, `modes` list, known keys, manual not editable, known gates and allowed policies, budget ranges, charter values), the system shall make every gate ask, list each problem with its line in `jsdd mode --check` (exit 2), and say on the board that the config is invalid. (`bin/jsdd config_lines, config_errors, cmd_mode`)
- **R3** (FR-AUTO-03) When `jsdd gate <gate>` runs, the system shall print `ask`, `auto`, or `park`: always `ask` in manual; in autopilot the project's `autopilot:` override, else the built-in table; in autonomous the project's `autonomous:` override, else the preset, else the built-in table; an unknown gate exits 2, and `mode --explain` tags each gate the project or preset sets. (`bin/jsdd GATES, gate_policy, cmd_gate`)
- **R4** (FR-AUTO-04) In autonomous mode, the system shall apply the charter's preset (`cautious` by default, product `cited`; `standard`, product `inferred`; `hands-off`, product `all` with `spec.change` and `merge` auto), and a `product:` or gate key in the charter shall win over the preset. (`bin/jsdd PRESETS, autonomous_preset, scope_value`)
- **R5** (FR-AUTO-05) When `jsdd budget <name>` runs, the system shall print the current mode's value or the default (`attempts_per_task` 3, `wall_time_hours` 4, `specs_per_run` 3), each range-checked; `bin/jsdd` only reports `attempts_per_task`, and counting attempts is left to the implement skill. (`bin/jsdd BUDGETS, budget_value, cmd_budget`)
- **R6** (FR-AUTO-06) When `jsdd charter` runs, the system shall show the autonomous charter (preset, product, types, phases, exclude_groups, budgets, key gates), and `charter get <key>` one value; scope keys are allowed only under `autonomous:`, `types` accepts only feature, baseline, and spike (default `[feature]`), phases must be numbers, and exclude_groups must be group names. (`bin/jsdd SCOPE_KEYS, charter_get, cmd_charter`)
- **R7** (FR-AUTO-07) When `jsdd park <ID> <gate> <reason>` runs with a known gate, the system shall set a `parked:` frontmatter line and add a "Parked at gate" changelog line, in any mode and whatever the gate's policy; `jsdd unpark` shall remove it and log "Unparked.". (`bin/jsdd cmd_park, cmd_unpark`)
- **R8** (FR-AUTO-08) When `jsdd auto queue` runs, the system shall list live specs in the order in-progress, planned, approved, draft, then by ID, and skip, with a reason, specs that are blocked, parked, out of the charter's types, phases, or groups, waiting on `depends_on`, claimed or run by another session, a draft baseline with open questions, with an unmerged run branch, or a draft spec whose spec change from verify waits for a person; in autopilot the scope is features only and specs with open questions are skipped; it exits 3 when it takes nothing. (`bin/jsdd queue_rows, open_run_branch`)
- **R9** (FR-AUTO-09) When `jsdd auto dry-run` runs, the system shall print the order a loop would take, mark specs beyond `specs_per_run`, say where each would park, list what is left out and why, and say whether specs merge or end at a pull request, changing nothing. (`bin/jsdd cmd_auto dry-run, would_park`)
- **R10** (FR-AUTO-10) When `jsdd run start <ID>` runs, the system shall require autopilot or autonomous mode, refuse a parked spec (exit 4) and a run another session holds (exit 6), treat a repeat by the same session as a no-op, and record the branch; it does not check type, status, or `depends_on`. `run status` prints the hours left (exit 5 once spent), `run end` removes the marker, and `run active` lists this session's runs. (`bin/jsdd cmd_run start/status/end/active`)
- **R11** (FR-AUTO-11) While this session's run or loop is open, `jsdd run stop-check` (called by `hooks/stop-autopilot.sh`) shall block the session from stopping with a message for its state, and shall let it stop on a repeat stop when nothing changed since the last block (same HEAD, status, and diff). (`bin/jsdd cmd_run stop-check, progress_mark`)
- **R12** (FR-AUTO-12) In autonomous mode, `jsdd run start --loop` shall allow one loop per clone; each `run next` shall start a run on the first queued spec this loop has not taken and print its ID, refuse while a run is open, and stop (exit 3) at `specs_per_run`, spent wall time, or an empty queue; `run end --loop` shall write the loop result and list the specs taken. (`bin/jsdd cmd_run --loop, loop_left, loop_pick`)
- **R13** (FR-AUTO-13) When `jsdd run result <ID> --write` runs, the system shall write `run-result.json` with one entry per session and an outcome of done, merged (given with `--outcome`), parked (with gate and reason), budget, noop, or failed, where a done feature whose full suite has not passed is failed; `run end` writes it if missing. (`bin/jsdd result_write, result_show`)
- **R14** (FR-AUTO-14) When `jsdd auto run` (with a spec ID, `--loop`, or neither, and optionally `--worktree`) runs, the system shall run the unattended doctor (any FIX exits 2 before claude starts), pick the first queued spec when no ID is given (exit 3 if none), run `claude -p "/jsdd:auto <ID>"`, then write the result for a run left open, commit and push its branch (never main), turn a ready pull request that fails `pr --ready` back to draft; a single-spec run exits 0 (done, merged, noop), 4 (parked), 5 (budget), or 1, a loop exits 0 unless a spec failed, and it exits 7 when origin cannot be fetched. (`bin/jsdd auto_run, run_commit_push`)
- **R15** (FR-AUTO-15) When `jsdd auto doctor` runs, the system shall report ok, warn, or FIX for config, test command, mode, clean tree, branch, origin, gh, merge, and permission mode, with a fix for each FIX, exiting 2 on any FIX; `--unattended` (or the cloud profile) makes origin, gh, and permissions FIX and adds checks for claude, credentials, `JSDD_SESSION_ID`, jq, git identity, and remote claims. (`bin/jsdd doctor_checks, cmd_auto doctor`)
- **R16** (FR-AUTO-16) When `SDD_PROFILE=cloud` is set, the system shall fill in what nobody set (autopilot mode, remote claims, JSON output, unattended doctor), an explicit env var shall win, and an unknown profile shall exit 2. (`bin/jsdd PROFILES, cmd_profile`)
- **R17** (FR-AUTO-17) When `/jsdd:auto` runs, it shall never ask (a gate set to ask parks), check before starting (types per mode, status, open questions, `depends_on`, test command, clean tree) and create a `<mode>/<ID>-<slug>` branch, move each spec through plan, implement, and verify, in autonomous mode send product questions to `sdd-product` and act only within the product class, open a draft pull request unless `pr --ready` passes, and merge only in autonomous mode under `merge: auto` with green CI (never in autopilot); `hooks/pre-ask-park.sh` blocks AskUserQuestion during a run. (`skills/auto/SKILL.md, agents/sdd-product.md, hooks/pre-ask-park.sh`)

## Acceptance criteria

- [x] **AC-1** The assertions at 05:12, 22-25, 39, 44, 55-57; 06:20-27; 09:34-35 pass · check: `bash tests/scenarios/run.sh 05 06 09` → R1
- [x] **AC-2** The assertions at 05:71-78; 08:40-47; 06:43; 09:44-45 pass · check: `bash tests/scenarios/run.sh 05 08 06 09` → R2
- [x] **AC-3** The assertions at 05:14-17, 40, 45-48; 06:31-36; 08:64-65, 78-86 pass · check: `bash tests/scenarios/run.sh 05 06 08` → R3
- [x] **AC-4** The assertions at 08:61-65, 77-86 (`standard` untested) pass · check: `bash tests/scenarios/run.sh 08` → R4
- [x] **AC-5** The assertions at 06:39-43; 08:43, 72 pass · check: `bash tests/scenarios/run.sh 06 08` → R5
- [x] **AC-6** The assertions at 08:41-43, 63, 66-71, 77, 81; 09:49-53 pass · check: `bash tests/scenarios/run.sh 08 09` → R6
- [x] **AC-7** The assertions at 06:107-122; 08:100-104 pass · check: `bash tests/scenarios/run.sh 06 08` → R7
- [x] **AC-8** The assertions at 08:91-115; 09:72-74 (exit 3 of `auto queue` untested) pass · check: `bash tests/scenarios/run.sh 08 09` → R8
- [x] **AC-9** The assertions at 08:93-99, 103, 106, 112 pass · check: `bash tests/scenarios/run.sh 08` → R9
- [x] **AC-10** The assertions at 06:21, 47-53, 119, 135-137; 09:68 pass · check: `bash tests/scenarios/run.sh 06 09` → R10
- [x] **AC-11** The assertions at 06:54-61, 117-118, 136; 08:129, 133-134, 140-142 pass · check: `bash tests/scenarios/run.sh 06 08` → R11
- [x] **AC-12** The assertions at 08:117-154 (spent wall time untested) pass · check: `bash tests/scenarios/run.sh 08` → R12
- [x] **AC-13** The assertions at 09:91-100, 148, 165, 173 (budget and noop untested) pass · check: `bash tests/scenarios/run.sh 09` → R13
- [x] **AC-14** The assertions at 09:146-192 (the no-ID pick of a spec, `--loop`, never-main, and exit 5 untested; the no-ID empty-queue exit 3 is at 09:179) pass · check: `bash tests/scenarios/run.sh 09` → R14
- [x] **AC-15** The assertions at 08:158-165; 09:78-79, 181-182 pass · check: `bash tests/scenarios/run.sh 08 09` → R15
- [x] **AC-16** The assertions at 09:31-40 pass · check: `bash tests/scenarios/run.sh 09` → R16
- [x] **AC-17** Given `skills/auto/SKILL.md` and `agents/sdd-product.md`, when read against R17, then each rule is written there, and scenario 09 shows the AskUserQuestion block (09:81-88) · check: manual: read the skill's sections and run `bash tests/scenarios/run.sh 09` → R17 · checked: Claude read skills/auto/SKILL.md: l.32 never ask, ask parks; l.35 product decisions autonomous only, via sdd-product within the class; l.82-88 preflight (type per mode, status, open questions, not parked, depends_on, test command, clean tree, git switch -c <mode>/<ID>-<slug>); l.96-109 plan/implement/verify; l.124 draft PR unless pr --ready; l.126 merge only under merge auto with CI green, autopilot never merges. Scenario 09:81-88 shows hooks/pre-ask-park.sh blocking AskUserQuestion in a run (2026-12-03)

## Findings

### Questions for the owner (current behavior)

- **Q1 The queue never resumes a spec waiting on a spec change (R8).** It skips a draft spec with an approved verify report even under `hands-off`, where `spec.change` is auto and `skills/auto/SKILL.md` and `skills/implement/SKILL.md` expect the run to continue it; once that run ends, no loop picks it up again. Owner: a bug under `hands-off`; take it when `spec.change` is auto and the report records `auto: spec.change`, else skip as now. R8 records today's skip. Went to: BACKLOG.md "Next".
- **Q2 A loop reports "done" when its specs parked or ran out of budget (R14).** `auto run --loop` exits 0 with outcome `done` unless some spec failed. Owner: keep exit 0 (parking is a normal outcome); add counts by outcome to the loop result instead of a single "done". Went to: BACKLOG.md "Next".
- **Q3 In autopilot, a gate set to `ask` means "park if reached" (R17).** `spec.clarify`, `spec.split`, `baseline.rows`, and `spike.question` are `ask` in autopilot, and only the skill text says a run parks on them. Owner: intended, since autopilot's preflight already refuses open questions and non-feature types. Recorded in R17.
- **Q4 Dead preview-mode code.** Every mode is marked available, so `SDD_PREVIEW_MODES` and the "not available yet" branch never run. Owner: keep it as the way to add a mode. Went to: BACKLOG.md "Next" (scenario steps).

### For the Phase 1 plans

These shape Phase 1, not today's behavior. The owner accepted each suggestion; they went to the BACKLOG ND lines named.

- **P1 Runs and `fix` specs (ND-01).** Both modes skip any type but feature, baseline, and spike, the charter rejects `types: [fix]`, autopilot's skip reason points to a `/jsdd:fix` skill that does not exist, and the skill sends a spec with no `plan.md` to `/jsdd:plan`. Suggested: autopilot takes fix specs like features; autonomous takes them only when the charter lists `fix`, default staying `[feature]`.
- **P2 Full suite for fix specs (ND-02).** The full-suite rule in `run result` and `pr --ready`, and `would_park`'s `spec.approve` check, apply to features only. Suggested: apply them to every type that changes code (not baselines or spikes).
- **P3 Who counts `attempts_per_task` (ND-03).** Only the implement skill counts attempts. Suggested: the coordinator counts, one attempt per hand-off plus `jsdd done`.
- **P4 Subagents and run markers (ND-03).** Run markers and the hooks (protected files, the AskUserQuestion block) match on the session ID. Suggested: subagents count as the coordinator's session; confirm whether they get its ID before Phase 1.

### Other findings

- **`auto dry-run` in autopilot** builds the queue with autopilot scope but prints an autonomous header and checks parking with autonomous policies. Went to: BACKLOG.md "Next".
- **A loop past midnight** writes its result apart from its report, because `loop_result_file` looks for the report by today's date. Went to: BACKLOG.md "Next".
- **`run start` by ID** does not check type, status, or `depends_on`, so a spike can be started in autopilot; only the skill stops it. Went to: BACKLOG.md "Next".
- **Untested:** `run status` exit 5 and the budget-spent stop message; the `budget` and `noop` outcomes; `auto run` with no ID and with `--loop`; the doctor's config and test-command FIX; the `standard` preset; the cloud profile never widening `modes`; `auto queue` exit 3; `charter` exit 2; `run start` exit 6 and branch recording; `run next` exit 3; the loop result file; `run end` writing a missing result; a second run-result entry; config error line numbers; the exclude_groups name check; scope keys outside `autonomous:`; queue skips for blocked, autonomous type, and draft baseline; the unattended origin, gh, permissions, claude, jq, git identity, and remote-claims checks; and the skill-only rules of R17 (preflight refusals, product-class gating, AS-nn numbering, merge conditions, branch naming). Went to: BACKLOG.md "Next".

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `run.sh 05 06 09`: 3 ok |
| AC-2 | pass | `run.sh 05 08 06 09`: 4 ok |
| AC-3 | pass | `run.sh 05 06 08`: 3 ok |
| AC-4 | pass | `run.sh 08`: 1 ok |
| AC-5 | pass | `run.sh 06 08`: 2 ok |
| AC-6 | pass | `run.sh 08 09`: 2 ok |
| AC-7 | pass | `run.sh 06 08`: 2 ok |
| AC-8 | pass | `run.sh 08 09`: 2 ok |
| AC-9 | pass | `run.sh 08`: 1 ok |
| AC-10 | pass | `run.sh 06 09`: 2 ok |
| AC-11 | pass | `run.sh 06 08`: 2 ok |
| AC-12 | pass | `run.sh 08`: 1 ok |
| AC-13 | pass | `run.sh 09`: 1 ok |
| AC-14 | pass | `run.sh 09`: 1 ok |
| AC-15 | pass | `run.sh 08 09`: 2 ok |
| AC-16 | pass | `run.sh 09`: 1 ok |
| AC-17 | pass | Manual, Claude: `skills/auto/SKILL.md` l.32, 35, 82-88, 96-109, 124, 126 support each clause of R17; `run.sh 09` 09:81-88 shows the AskUserQuestion block |

## Changelog

- 2026-12-03 Created.
- 2026-12-03 Current behavior confirmed by the owner (17 rows, FR-AUTO-01 to 17); Q1 to Q4 and P1 to P4 answered as suggested. Ready for `/jsdd:verify 003`.
- 2026-12-03 Verify review: R3, R8, R10, R13, R14, R17 reworded to match the code (R8 records the spec-change skip again, per Q1's "else skip as now"); rows FR-AUTO-01 to 17 rewritten from the Rs (04 and 05 had been cut short); test gaps added to BACKLOG. All 17 criteria pass.
- 2026-12-03 Closed: verified, rows FR-AUTO-01 to 17 merged into `docs/product/capabilities/auto.md`.
