# Modes and unattended work (FR-AUTO)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-AUTO-01 · The system shall take the mode from `$SDD_MODE`, then the `$SDD_PROFILE` profile, then `default:` in `specs/jsdd.yml`, then `manual`; it shall use a mode other than manual only when `modes:` lists it, never allow a consent mode (autopilot, autonomous) as `default:`, and otherwise fall back to manual with a warning, with `mode --check` exiting non-zero.

Last changed: 003 (2026-12-03)

- The system shall take the mode from `$SDD_MODE`, then the `$SDD_PROFILE` profile, then `default:` in `specs/jsdd.yml`, then `manual`; it shall use a mode other than manual only when `modes:` lists it, never allow a consent mode (autopilot, autonomous) as `default:`, and otherwise fall back to manual with a warning, with `mode --check` exiting non-zero. (`bin/jsdd resolve_mode, mode_allowed, config_errors`)

**Proven by:** AC-1: `bash tests/scenarios/run.sh 05 06 09`

## FR-AUTO-02 · When `specs/jsdd.yml` breaks a config rule (version, `modes` list, known keys, manual not editable, known gates and allowed policies, budget ranges, charter values, a `tickets:` section whose only key is `system: github`, the keys and values of an `implement:` section, the value of `session_names`), the system shall make every gate ask, list each problem with its line in `jsdd mode --check` (exit 2), and say on the board that the config is invalid.

Last changed: 014 (2026-12-28)

- When `specs/jsdd.yml` breaks a config rule (version, `modes` list, known keys, manual not editable, known gates and allowed policies, budget ranges, charter values, and a `tickets:` section whose only key is `system` with the value `github`), the system shall make every gate ask, list each problem with its line in `jsdd mode --check` (exit 2), and say on the board that the config is invalid. (`bin/jsdd config_lines, config_errors, cmd_mode`)
- When the `implement:` section has an unknown key, a `context` outside the three values, a `fresh_from` that is not a whole number from 1 to 999999999, or a `light_model` that is empty or not a single word, the system shall treat `specs/jsdd.yml` as invalid, as for the rules above: every gate asks, `jsdd mode --check` lists the problem with its line and exits 2, and the board says that the config is invalid. (`bin/jsdd config_errors`)
- When `session_names` has a value other than `on` and `off`, the system shall treat `specs/jsdd.yml` as invalid in the same way, naming the line, the value, and the allowed values. (`bin/jsdd config_errors`)

**Proven by:** AC-2 (spec 003): `bash tests/scenarios/run.sh 05 08 06 09`; AC-2 (spec 006): `bash tests/scenarios/run.sh 14`; AC-8 (spec 013): `bash tests/scenarios/run.sh 21`; AC-12 (spec 014): `bash tests/scenarios/run.sh 22`

## FR-AUTO-03 · When `jsdd gate <gate>` runs, the system shall print `ask`, `auto`, or `park`: always `ask` in manual; in autopilot the project's `autopilot:` override, else the built-in table; in autonomous the project's `autonomous:` override, else the preset, else the built-in table; an unknown gate exits 2, and `mode --explain` tags each gate the project or preset sets.

Last changed: 003 (2026-12-03)

- When `jsdd gate <gate>` runs, the system shall print `ask`, `auto`, or `park`: always `ask` in manual; in autopilot the project's `autopilot:` override, else the built-in table; in autonomous the project's `autonomous:` override, else the preset, else the built-in table; an unknown gate exits 2, and `mode --explain` tags each gate the project or preset sets. (`bin/jsdd GATES, gate_policy, cmd_gate`)

**Proven by:** AC-3: `bash tests/scenarios/run.sh 05 06 08`

## FR-AUTO-04 · In autonomous mode, the system shall apply the charter's preset (`cautious` by default, product `cited`; `standard`, product `inferred`; `hands-off`, product `all` with `spec.change` and `merge` auto), and a `product:` or gate key in the charter shall win over the preset.

Last changed: 003 (2026-12-03)

- In autonomous mode, the system shall apply the charter's preset (`cautious` by default, product `cited`; `standard`, product `inferred`; `hands-off`, product `all` with `spec.change` and `merge` auto), and a `product:` or gate key in the charter shall win over the preset. (`bin/jsdd PRESETS, autonomous_preset, scope_value`)

**Proven by:** AC-4: `bash tests/scenarios/run.sh 08`

## FR-AUTO-05 · When `jsdd budget <name>` runs, the system shall print the current mode's value or the default (`attempts_per_task` 3, `wall_time_hours` 4, `specs_per_run` 3), each range-checked; `bin/jsdd` only reports `attempts_per_task`, and counting attempts is left to the implement skill.

Last changed: 003 (2026-12-03)

- When `jsdd budget <name>` runs, the system shall print the current mode's value or the default (`attempts_per_task` 3, `wall_time_hours` 4, `specs_per_run` 3), each range-checked; `bin/jsdd` only reports `attempts_per_task`, and counting attempts is left to the implement skill. (`bin/jsdd BUDGETS, budget_value, cmd_budget`)

**Proven by:** AC-5: `bash tests/scenarios/run.sh 06 08`

## FR-AUTO-06 · When `jsdd charter` runs, the system shall show the autonomous charter (preset, product, types, phases, exclude_groups, budgets, key gates), and `charter get <key>` one value; scope keys are allowed only under `autonomous:`, `types` accepts only feature, baseline, and spike (default `[feature]`), phases must be numbers, and exclude_groups must be group names.

Last changed: 003 (2026-12-03)

- When `jsdd charter` runs, the system shall show the autonomous charter (preset, product, types, phases, exclude_groups, budgets, key gates), and `charter get <key>` one value; scope keys are allowed only under `autonomous:`, `types` accepts only feature, baseline, and spike (default `[feature]`), phases must be numbers, and exclude_groups must be group names. (`bin/jsdd SCOPE_KEYS, charter_get, cmd_charter`)

**Proven by:** AC-6: `bash tests/scenarios/run.sh 08 09`

## FR-AUTO-07 · When `jsdd park <ID> <gate> <reason>` runs with a known gate, the system shall set a `parked:` frontmatter line and add a "Parked at gate" changelog line, in any mode and whatever the gate's policy; `jsdd unpark` shall remove it and log "Unparked.".

Last changed: 003 (2026-12-03)

- When `jsdd park <ID> <gate> <reason>` runs with a known gate, the system shall set a `parked:` frontmatter line and add a "Parked at gate" changelog line, in any mode and whatever the gate's policy; `jsdd unpark` shall remove it and log "Unparked.". (`bin/jsdd cmd_park, cmd_unpark`)

**Proven by:** AC-7: `bash tests/scenarios/run.sh 06 08`

## FR-AUTO-08 · When `jsdd auto queue` runs, the system shall list live specs in the order in-progress, planned, approved, draft, then by ID, and skip, with a reason, specs that are blocked, parked, out of the charter's types, phases, or groups, waiting on `depends_on`, claimed or run by another session, a draft baseline with open questions, with an unmerged run branch, a draft spec whose spec change from verify waits for a person, or a spec whose frontmatter fails `jsdd validate` (since 011); in autopilot the scope is features only, a fix is skipped in every mode until unattended runs take fixes (015), and specs with open questions are skipped; it exits 3 when it takes nothing.

Last changed: 015 (2026-12-28)

- When `jsdd auto queue` runs, the system shall list live specs in the order in-progress, planned, approved, draft, then by ID, and skip, with a reason, specs that are blocked, parked, out of the charter's types, phases, or groups, waiting on `depends_on`, claimed or run by another session, a draft baseline with open questions, with an unmerged run branch, a draft spec whose spec change from verify waits for a person, or a spec whose frontmatter is invalid (the reason `invalid_spec`, after blocked and parked, under the number its folder starts with); in autopilot the scope is features only and specs with open questions are skipped; it exits 3 when it takes nothing. (`bin/jsdd queue_rows, open_run_branch, spec_problems`)
- While a run is in autopilot or autonomous mode, the queue shall skip a fix, whatever its state, with a reason that says unattended runs do not take fixes yet and names the skill a person can run instead (the code `type_out_of_scope`). A fix with invalid frontmatter is `invalid_spec` instead, also when it is blocked or parked; for other types blocked and parked come first. (`bin/jsdd queue_rows; skills/auto/SKILL.md`)
- If a spec is invalid, then, except for a claim on a spec that is a `draft` or whose status the kit does not know (FR-SPEC-30), `jsdd claim`, `jsdd pr`, and `jsdd auto run` on it shall refuse with a non-zero exit, name its problems, and point to `jsdd validate`; for those that have JSON output (`jsdd claim`, `jsdd auto run`), the refusal in `--json` shall carry the problems. An unattended loop shall not take an invalid spec.

**Proven by:** AC-8: `bash tests/scenarios/run.sh 08 09`; AC-9 (spec 011): `bash tests/scenarios/run.sh 19 06 08 09`; AC-18 (spec 015): `bash tests/scenarios/run.sh 23 08 09 19`

## FR-AUTO-09 · When `jsdd auto dry-run` runs, the system shall print the order a loop would take, mark specs beyond `specs_per_run`, say where each would park, list what is left out and why, and say whether specs merge or end at a pull request, changing nothing.

Last changed: 003 (2026-12-03)

- When `jsdd auto dry-run` runs, the system shall print the order a loop would take, mark specs beyond `specs_per_run`, say where each would park, list what is left out and why, and say whether specs merge or end at a pull request, changing nothing. (`bin/jsdd cmd_auto dry-run, would_park`)

**Proven by:** AC-9: `bash tests/scenarios/run.sh 08`

## FR-AUTO-10 · When `jsdd run start <ID>` runs, the system shall require autopilot or autonomous mode, refuse a parked spec (exit 4) and a run another session holds (exit 6), treat a repeat by the same session as a no-op, and record the branch; it does not check type, status, or `depends_on`. `run status` prints the hours left (exit 5 once spent), `run end` removes the marker, and `run active` lists this session's runs.

Last changed: 003 (2026-12-03)

- When `jsdd run start <ID>` runs, the system shall require autopilot or autonomous mode, refuse a parked spec (exit 4) and a run another session holds (exit 6), treat a repeat by the same session as a no-op, and record the branch; it does not check type, status, or `depends_on`. `run status` prints the hours left (exit 5 once spent), `run end` removes the marker, and `run active` lists this session's runs. (`bin/jsdd cmd_run start/status/end/active`)

**Proven by:** AC-10: `bash tests/scenarios/run.sh 06 09`

## FR-AUTO-11 · While this session's run or loop is open, `jsdd run stop-check` (called by `hooks/stop-autopilot.sh`) shall block the session from stopping with a message for its state, and shall let it stop on a repeat stop when nothing changed since the last block (same HEAD, status, and diff); while a helper of the session is still working, the hook lets the session pause for it.

Last changed: 013 (2026-12-22)

- While this session's run or loop is open, `jsdd run stop-check` (called by `hooks/stop-autopilot.sh`) shall block the session from stopping with a message for its state, and shall let it stop on a repeat stop when nothing changed since the last block (same HEAD, status, and diff). (`bin/jsdd cmd_run stop-check, progress_mark`)
- While a helper of the session is still working, the stop hook shall let the session pause for it, and the pause shall not count as a stop. (`hooks/stop-autopilot.sh`)

**Proven by:** AC-11: `bash tests/scenarios/run.sh 06 08`; AC-33 (spec 013): `bash tests/scenarios/run.sh 21`

## FR-AUTO-12 · In autonomous mode, `jsdd run start --loop` shall allow one loop per clone; each `run next` shall start a run on the first queued spec this loop has not taken and print its ID, refuse while a run is open, and stop (exit 3) at `specs_per_run`, spent wall time, or an empty queue; `run end --loop` shall write the loop result and list the specs taken.

Last changed: 003 (2026-12-03)

- In autonomous mode, `jsdd run start --loop` shall allow one loop per clone; each `run next` shall start a run on the first queued spec this loop has not taken and print its ID, refuse while a run is open, and stop (exit 3) at `specs_per_run`, spent wall time, or an empty queue; `run end --loop` shall write the loop result and list the specs taken. (`bin/jsdd cmd_run --loop, loop_left, loop_pick`)

**Proven by:** AC-12: `bash tests/scenarios/run.sh 08`

## FR-AUTO-13 · When `jsdd run result <ID> --write` runs, the system shall write `run-result.json` with one entry per session and an outcome of done, merged (given with `--outcome`), parked (with gate and reason), budget, noop, or failed, where a done feature whose full suite has not passed is failed; `run end` writes it if missing.

Last changed: 003 (2026-12-03)

- When `jsdd run result <ID> --write` runs, the system shall write `run-result.json` with one entry per session and an outcome of done, merged (given with `--outcome`), parked (with gate and reason), budget, noop, or failed, where a done feature whose full suite has not passed is failed; `run end` writes it if missing. (`bin/jsdd result_write, result_show`)

**Proven by:** AC-13: `bash tests/scenarios/run.sh 09`

## FR-AUTO-14 · When `jsdd auto run` (with a spec ID, `--loop`, or neither, and optionally `--worktree`) runs, the system shall run the unattended doctor (any FIX exits 2 before claude starts), pick the first queued spec when no ID is given (exit 3 if none), run `claude -p "/jsdd:auto <ID>"`, then write the result for a run left open, commit and push its branch (never main), turn a ready pull request that fails `pr --ready` back to draft; a single-spec run exits 0 (done, merged, noop), 4 (parked), 5 (budget), or 1, a loop exits 0 unless a spec failed, and it exits 7 when origin cannot be fetched.

Last changed: 003 (2026-12-03)

- When `jsdd auto run` (with a spec ID, `--loop`, or neither, and optionally `--worktree`) runs, the system shall run the unattended doctor (any FIX exits 2 before claude starts), pick the first queued spec when no ID is given (exit 3 if none), run `claude -p "/jsdd:auto <ID>"`, then write the result for a run left open, commit and push its branch (never main), turn a ready pull request that fails `pr --ready` back to draft; a single-spec run exits 0 (done, merged, noop), 4 (parked), 5 (budget), or 1, a loop exits 0 unless a spec failed, and it exits 7 when origin cannot be fetched. (`bin/jsdd auto_run, run_commit_push`)

**Proven by:** AC-14: `bash tests/scenarios/run.sh 09`

## FR-AUTO-15 · When `jsdd auto doctor` runs, the system shall report ok, warn, or FIX for config, test command, mode, clean tree, branch, origin, gh, merge, and permission mode, with a fix for each FIX, exiting 2 on any FIX; `--unattended` (or the cloud profile) makes origin, gh, and permissions FIX and adds checks for claude, credentials, `JSDD_SESSION_ID`, jq, git identity, and remote claims.

Last changed: 003 (2026-12-03)

- When `jsdd auto doctor` runs, the system shall report ok, warn, or FIX for config, test command, mode, clean tree, branch, origin, gh, merge, and permission mode, with a fix for each FIX, exiting 2 on any FIX; `--unattended` (or the cloud profile) makes origin, gh, and permissions FIX and adds checks for claude, credentials, `JSDD_SESSION_ID`, jq, git identity, and remote claims. (`bin/jsdd doctor_checks, cmd_auto doctor`)

**Proven by:** AC-15: `bash tests/scenarios/run.sh 08 09`

## FR-AUTO-16 · When `SDD_PROFILE=cloud` is set, the system shall fill in what nobody set (autopilot mode, remote claims, JSON output, unattended doctor), an explicit env var shall win, and an unknown profile shall exit 2.

Last changed: 003 (2026-12-03)

- When `SDD_PROFILE=cloud` is set, the system shall fill in what nobody set (autopilot mode, remote claims, JSON output, unattended doctor), an explicit env var shall win, and an unknown profile shall exit 2. (`bin/jsdd PROFILES, cmd_profile`)

**Proven by:** AC-16: `bash tests/scenarios/run.sh 09`

## FR-AUTO-17 · When `/jsdd:auto` runs, it shall never ask (a gate set to ask parks), check before starting (types per mode, status, open questions, `depends_on`, test command, clean tree) and create a `<mode>/<ID>-<slug>` branch, move each spec through plan, implement, and verify, in autonomous mode send product questions to `sdd-product` and act only within the product class, open a draft pull request unless `pr --ready` passes, and merge only in autonomous mode under `merge: auto` with green CI (never in autopilot); `hooks/pre-ask-park.sh` blocks AskUserQuestion during a run.

Last changed: 003 (2026-12-03)

- When `/jsdd:auto` runs, it shall never ask (a gate set to ask parks), check before starting (types per mode, status, open questions, `depends_on`, test command, clean tree) and create a `<mode>/<ID>-<slug>` branch, move each spec through plan, implement, and verify, in autonomous mode send product questions to `sdd-product` and act only within the product class, open a draft pull request unless `pr --ready` passes, and merge only in autonomous mode under `merge: auto` with green CI (never in autopilot); `hooks/pre-ask-park.sh` blocks AskUserQuestion during a run. (`skills/auto/SKILL.md, agents/sdd-product.md, hooks/pre-ask-park.sh`)

**Proven by:** AC-17: manual check, recorded in spec 003 Evidence

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 003 | FR-AUTO-01 | adds |
| 2026-12-03 | 003 | FR-AUTO-02 | adds |
| 2026-12-03 | 003 | FR-AUTO-03 | adds |
| 2026-12-03 | 003 | FR-AUTO-04 | adds |
| 2026-12-03 | 003 | FR-AUTO-05 | adds |
| 2026-12-03 | 003 | FR-AUTO-06 | adds |
| 2026-12-03 | 003 | FR-AUTO-07 | adds |
| 2026-12-03 | 003 | FR-AUTO-08 | adds |
| 2026-12-03 | 003 | FR-AUTO-09 | adds |
| 2026-12-03 | 003 | FR-AUTO-10 | adds |
| 2026-12-03 | 003 | FR-AUTO-11 | adds |
| 2026-12-03 | 003 | FR-AUTO-12 | adds |
| 2026-12-03 | 003 | FR-AUTO-13 | adds |
| 2026-12-03 | 003 | FR-AUTO-14 | adds |
| 2026-12-03 | 003 | FR-AUTO-15 | adds |
| 2026-12-03 | 003 | FR-AUTO-16 | adds |
| 2026-12-03 | 003 | FR-AUTO-17 | adds |
| 2026-12-03 | 006 | FR-AUTO-02 | modifies |
| 2026-12-20 | 011 | FR-AUTO-08 | modifies |
| 2026-12-22 | 013 | FR-AUTO-02 | modifies |
| 2026-12-22 | 013 | FR-AUTO-11 | modifies |
| 2026-12-28 | 014 | FR-AUTO-02 | modifies |
| 2026-12-28 | 015 | FR-AUTO-08 | modifies |
