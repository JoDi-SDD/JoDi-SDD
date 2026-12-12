# 009 · Plan: Machine output for claims, done, and coverage

## Approach

Everything goes through the JSON machinery `bin/jsdd` already has. The dispatcher strips `--json`, `json_schema` names the command's schema, and `json_wrap` runs the command and wraps whatever it prints on stdout in the envelope. So each new JSON command does two things when `$JSON` is set: it prints one JSON data object on stdout instead of its text lines, and it keeps its messages on stderr and its exit codes. `json_wrap` then turns those messages into `warnings` or `errors`.

Two shared helpers carry the new data:

- `claims_json` lists every claim as an object.
- `coverage_json` gives the coverage entries and the per-priority summary.

`claims --json` and `status --json` both use `claims_json`. `coverage --json` and `status --json` both use `coverage_json`. `next_rows` gets one more column, the skill its hint names, so `next_json` can add an `action` without parsing the hint text.

All five commands print JSON only with `--json`, because skills and hooks read their text (R18, DEC-20). A "flag-only" marker in the dispatcher keeps `JSDD_OUTPUT=json` from switching them.

A tail of up to 64 KB is too large to pass to jq on the command line: Windows caps a native program's command line at 32,767 characters. So `json_wrap` reads the data from a file, not `--argjson`, and `done` builds the tail with `jq --rawfile`.

One new scenario, `tests/scenarios/16-json-for-clients.sh`, acts out an MCP client. Each task adds its steps to it before writing the code.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | `done --json` reuses `cmd_done` unchanged: it ticks only on a passing check or a `--manual` note. JSON only reports it. |
| P2 Plain Markdown and one script | All code is in `bin/jsdd`, bash and jq, with jq behind `need_jq` (the dispatcher already calls it for every JSON command). |
| P3 The core never names a channel | `bin/jsdd` and `docs/machine-output.md` say "a client" or "a script"; the MCP server is named only in the spec and the changelog, which are not core text. `action.skill` is the skill's name (`plan`), not `/jsdd:plan`. |
| P4 The machine contract is stable | Additive only. New schemas start at `/1`. `jsdd.status/1` and `jsdd.next/1` gain fields and keep every existing one (R16, AC-10). No exit code changes. `docs/machine-output.md` documents all of it (T9). |
| Article 1 Happy path first | Only what the four issues ask for. `claims --mine` and `--prune` stay text-only. `done` gets no `next` action. |
| Article 2 Tests prove acceptance criteria | Every AC maps to steps in scenario 16 (Test strategy). |
| Article 3 Small, traceable increments | Nine tasks, one commit each. |
| Article 6 Verify current docs | jq is the only tool used. It is already required, and the plan uses only builtins jq 1.6 has: `todate`, `tonumber`, `group_by`, `select`, and `$ARGS`. No regex functions, so a jq build without Oniguruma still works. Checked against jq 1.7.1 here. |
| Architecture: rules only in `bin/jsdd` | No rule moves out. The skills are not changed. |
| Architecture: bash 3.2 and POSIX awk | No arrays beyond what the file uses today, no `mapfile`, no `${var,,}`. The `next_rows` change is plain awk. |
| Architecture: one scenario per workflow | A client driving the kit through JSON is a workflow of its own, so it gets scenario 16. Scenario 09 keeps the cloud profile and the envelope. |

## Design

### Dispatcher (`json_schema`, the `--json` block at the end of `bin/jsdd`)

| Command | Schema | Follows `JSDD_OUTPUT=json` |
| --- | --- | --- |
| `coverage` | `jsdd.coverage/1` | no, only with `--json` |
| `claims` (no argument) | `jsdd.claims/1` | no, only with `--json` |
| `claims --mine`, `claims --prune` | none: `--json` exits 2, as today | no |
| `claim` | `jsdd.claim/1` | no, only with `--json` |
| `release` | `jsdd.release/1` | no, only with `--json` |
| `done` | `jsdd.done/1` | no, only with `--json` |

`json_schema` also sets `SCHEMA_FLAG_ONLY=1` for all five. The final condition becomes: JSON when `--json` was given, or when `JSDD_OUTPUT=json` and the schema is not flag-only.

`json_wrap` writes the command's stdout to a temporary file and passes it with `--slurpfile`, not `--argjson`, so no data travels on jq's command line. Its result is the same document, and scenario 09 still checks the envelope of every existing JSON command.

### The claim object (`claim_obj <name>`, `claims_json`)

A claim's fields come from its `owner` file (`claim_get`), the `done` marker, and `stale`:

```json
{ "spec": "012", "task": "T3", "owner": "session-b", "user": null, "host": null,
  "since": "2026-12-04T11:25:00Z", "stale": false, "done": false, "branch": null }
```

- `task` is null for a spec claim.
- `user` and `host` are set only in remote mode.
- `since` is the stored epoch, turned into UTC with jq's `todate` (null when missing).
- `branch` is set once a task claim is done.

`claims_json` prints the array for every `"$CLAIMS"/[0-9]*` directory. That is the set `list_claims all` shows, so ID reservations and run markers are left out, as in the text.

### `jsdd.claims/1`

`data`:

- `mode`: `local` or `remote`.
- `remote`: null in local mode, else `{ name, fetched_at, offline }`, from `$CLAIMS_STAMP`, the same source as `claims_banner`. `offline` is true when the last fetch failed and the list comes from the cache. Before any fetch, `fetched_at` is null and `offline` is false.
- `claims[]`: claim objects.

The text's warning about claims still held in local mode stays a warning: it goes to stderr in JSON mode, so it lands in `warnings`. R7 doesn't ask for it as data.

### `jsdd.claim/1` (`claim_spec`, `claim_task`)

`data` has:

- `outcome`: `claimed`, `already_yours`, `held_by_other`, or `refused`.
- `reason`: null unless refused, then one of `tasks_held_by_others`, `no_task_free`, `all_tasks_done`, `waits_on`, `already_ticked`, `already_done`, `no_such_task`, or `no_tasks_md`.
- `spec`, `task`, and `mode`.
- `claim`: this session's claim, or the holder's claim when `held_by_other`.
- `others[]`: the blocking claims, for `tasks_held_by_others` and `no_task_free`.
- `waits_on[]`: for `waits_on`.

Every exit path in the two functions calls a small `claim_report` that prints this object when `$JSON` is set. It does nothing in text mode, so text paths are untouched, and the text echo to stdout is skipped in JSON mode. Exit codes are as today:

- 0 for claimed and already yours.
- 6 for held by another.
- 1 for the refusals.
- 7 for an unreachable remote. `claims_sync write` exits before the command runs, so `json_wrap` reports it with `data` null.

### `jsdd.release/1` (`cmd_release`)

`data`:

- `outcome`: `released`, `no_claim`, or `held_by_other`.
- `spec`, `task`, `mode`.
- `claim`: the released claim, or the holder's.

Exit codes are as today: 0, 0, and 1. A failed remote push exits 1 with the message in `errors`.

### `jsdd.done/1` (`cmd_done`)

`data`:

- `spec` and `item` (`T3` or `AC-2`).
- `ticked`.
- `already_ticked`: the existing path that only marks a claim done.
- `check`: `{ kind: "command" | "manual", command, note }`.
- `exit_code`: null when nothing ran.
- `output`: null when nothing ran, else `{ tail, bytes, lines, truncated }`.

- **Capturing the output.** In JSON mode the check runs with its stdout and stderr captured to a temporary file, not streamed. Afterwards:
  - `bytes` and `lines` are `wc -c` and `wc -l` of the whole file.
  - `tail` is `tail -n 200 | tail -c 65536` (R10).
  - `truncated` is true when either cut removed anything.
- **Text lines.** In JSON mode, `cmd_done` prints none of its text lines on stdout. `check: <cmd>` and "check passed; ticked …" or "ticked … (manual check recorded)" are dropped, because the data says the same. "already ticked; marked its claim done" and "every task … is ticked; next: /jsdd:verify" go to stderr, so they become warnings.
- **Building the tail.** The tail is written to a temporary file and read with `jq --rawfile`. Sizes come from `wc -c` and `wc -l` through `$((…))`, which strips the padding macOS adds. `lines` counts a last line with no trailing newline too.
- **When it prints.** The data object is printed once, right after the tick, and before `claim_mark_done`. So a remote failure to mark the claim still reports `ticked: true`, with the error and exit 1, as the text command exits.
- **When nothing runs.** A refusal before the check (no claim, ticked, two checks, frozen check changed, no such task) prints nothing on stdout. The envelope has `data: null` and the message in `errors`. A `manual:` check without `--manual` is a refusal that prints data, `{ ticked: false, check: { kind: "manual" } }`, so a client can tell "needs a person" apart from the other refusals (R11). A task with no check at all is reported the same way, with `kind: "none"`. With `--manual` it ticks as today, and `check.kind` stays `none`, with the note.

### `jsdd.coverage/1` (`cmd_coverage`, `coverage_json`)

`data`:

- `scope[]`: the IDs and groups given, after `--phase` is resolved.
- `filters`: `priority` and `missing`.
- `requirements[]`: `{ id, priority, text, specs: [{ id, status }], covered, done }`. `priority` is null for an NFR.
- `summary[]`: `{ priority: "M" | "S" | "C" | "W" | null, total, with_spec, done }`, in the text's order, with only the priorities that have rows.

Both come from `coverage_rows`, as the text does. The summary counts every row in scope, and `requirements[]` gets the `--priority` and `--missing` filters, which is exactly what the text prints (R2).

- **Nothing in scope.** When no row is in scope, `requirements` and `summary` are empty and the exit is 0. The text's "no requirements in scope" line goes to stderr in JSON mode, so it becomes a warning.
- **No requirements file.** `coverage_rows` exits 1 with its message, as today (R3).

### `status --json` and `next --json`

- **`specs[]` entries** gain `claim_detail` (the spec's claim object, or null) and `task_claims[]` (its task claim objects, done ones included). `claim` stays the text it is today.
- **Top level** gains `coverage`: the summary array, the same as `coverage_json`'s with no scope, or null without a requirements file.
- **`next_rows`** gets an eighth column: the skill the hint names (`spike`, `baseline`, `verify`, `implement`, `specify`, `plan`), or `-`.
  - A spec claimed by another session has hint "claimed by …", so its column is `-`.
  - A blocked spec whose verification was declined gets `plan`.
  - Parked and waiting specs get `-`.
- **`next_json`** adds `action: { skill, spec }`, or null, to every entry. The text's `next_up` reads only columns 2 to 6, so the text is unchanged.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | `coverage_json`: `requirements[]`, `summary[]` |
| R2 | The filters applied to `coverage_rows` output, as in the text |
| R3 | Empty scope: empty arrays, exit 0. No file: `coverage_rows`' exit 1 |
| R4 | `claim_report` on the claimed and already-yours paths, `claim_obj`, `mode` |
| R5 | `claim_report` on every refusal path, with `reason`, `others[]`, and `waits_on[]` |
| R6 | `cmd_release` outcomes |
| R7 | `jsdd.claims/1`: `claims[]`, `mode`, `remote.offline` |
| R8 | The JSON paths only add output. Claims are taken by the same `claim_take` and `claim_drop`, and scenario 16 runs the claim steps in both modes |
| R9 | `jsdd.done/1`, with the check's output captured in JSON mode |
| R10 | `tail -n 200 \| tail -c 65536`, read with `jq --rawfile`, plus `bytes` and `lines` of the whole output |
| R11 | The manual paths of `cmd_done` |
| R12 | The refusal paths print no data, and `errors` carries the message |
| R13 | `claim_detail` and `task_claims[]` in `status_json` |
| R14 | `coverage` in `status_json` |
| R15 | The `next_rows` skill column and `action` in `next_json` |
| R16 | Fields only added. Scenario 09's existing checks still pass, and scenario 16 checks every documented field and its type |
| R17 | The text paths are untouched: JSON output goes through `$JSON` branches only. Scenario 16 checks the exact filtered `coverage` text, and the task checks also run scenarios 02, 07, and 10, which check the text of `coverage`, `claim`, `release`, `claims`, and `done` |
| R18 | `SCHEMA_FLAG_ONLY` in the dispatcher |
| R19 | T9: `docs/machine-output.md`, plus the README's jq line |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | All five new JSON commands are flag-only: `JSDD_OUTPUT=json` leaves them as text | Follow `JSDD_OUTPUT` like every other JSON command; or only `coverage` and `claims` follow it (the person's first answer, on a wrong premise) | The person chose it (spec R18). Skills and the session-start hook read their text, and a session under `SDD_PROFILE=cloud` outside `jsdd auto run` would otherwise break. Recorded as DEC-20, because later commands the skills read must follow the same rule. |
| D8 | `json_wrap` reads the data from a file with `--slurpfile` | Keep `--argjson` and cap the tail lower | Windows caps a native command line at 32,767 characters, and the 64 KB tail the person chose wouldn't fit. Reading from a file has no limit and changes no output. |
| D2 | `next_rows` gets a skill column, which `next_json` reads | Parse `/jsdd:<skill> <ID>` out of the hint with a jq regex | One place decides the hint and its skill. jq regex needs Oniguruma, which some builds lack. The text output stays the same. |
| D3 | A new `claim_detail` field next to the existing `claim` text in `status --json` | Turn `claim` into an object | Changing the type of `claim` breaks `jsdd.status/1` (P4, R16). |
| D4 | One claim object shape for `claims`, `claim`, `release`, and `status` | A shape per command | A client reads one shape everywhere. |
| D5 | `done --json` refusals before the check print `data: null`, except a manual check | Print data for every refusal | The issue needs only manual told apart from the rest. The other refusals are plain errors, as in every other JSON command. |
| D6 | The claim object reports `since` as an ISO time in UTC from the stored epoch, and leaves out the local `at` time | Report `at` as stored | The stored `at` is local time with no zone, which a client can't compare. |
| D7 | A new scenario 16 for the client workflow | Add the steps to scenario 09 | Scenario 09 is the cloud profile and `jsdd auto run`. Driving claims and ticks through JSON is a different workflow (constitution: one scenario per workflow). |

## Test strategy

All in `tests/scenarios/16-json-for-clients.sh`, run with `bash tests/scenarios/run.sh 16`. The project has requirement rows, specs at several statuses, and a bare remote for remote mode. The full suite (`bash tests/scenarios/run.sh`) at verify guards the text output of the other scenarios (R17).

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-1 | Scenario 16, step "coverage as JSON": schema, an entry per row, per-priority counts; a group that matches nothing gives empty arrays and exit 0; with the requirements file moved away, `ok` false, the error names the file, exit 1 |
| AC-2 | Scenario 16, same step: for `--phase 1`, `--priority M`, `--missing`, and a group, the IDs in `requirements[]` equal the IDs in the text table, and each summary line's counts equal the text summary's. The filtered text runs are compared with exact expected output, recorded from the code before T1 changes it |
| AC-3 | Scenario 16, step "claim as JSON": spec claim, `claim next`, and a repeat give `claimed`, `claimed` with a task, and `already_yours`, with owner, `since`, `stale`, and `mode`; exit 0; run once with local claims and once with `SDD_CLAIMS=remote` against the bare remote |
| AC-4 | Scenario 16, same step: another session (`as session-b`) claims the held task and gets `held_by_other` with the holder, exit 6; a task that waits gives `refused`/`waits_on`, exit 1; in both modes |
| AC-5 | Scenario 16, step "release as JSON": own, another's (no `--force`), and none give `released` (exit 0), `held_by_other` (exit 1), and `no_claim` (exit 0) |
| AC-6 | Scenario 16, step "claims as JSON": spec claim, open and done task claims, the done one's `branch`; a claim whose `since` is set back past `SDD_STALE_HOURS` shows `stale: true`; after one successful fetch, with `SDD_CLAIMS_REUSE=0` and the remote URL pointed at a missing path, `remote.offline` is true; `claims --mine --json` and `claims --prune --json` exit 2 |
| AC-7 | Scenario 16, step "done as JSON: checks": a check that prints 300 lines then fails gives `ticked: false`, its exit code, a tail of 200 lines, `truncated: true`, the full byte and line counts, and stdout is one JSON document; a check printing one 100 KB line gives a tail of at most 65536 bytes, also on Windows; a tail full of quotes, backslashes, and control characters (an ANSI escape) gives valid JSON; a passing check gives `ticked: true`, exit 0; a baseline `AC-n` gives the same fields |
| AC-8 | Scenario 16, step "done as JSON: manual and refusals": a `manual:` task without `--manual` gives `check.kind: manual`, `ticked: false`, an untouched tasks.md, and no output from a check; with `--manual "note"`, ticked and `check.note` set; a task with no check gives `kind: none` |
| AC-9 | Scenario 16, same step: an unclaimed task and a ticked task give `data: null`, the message in `errors`, and exit 1 |
| AC-10 | Scenario 16, step "status as JSON": every field in the `jsdd.status/1` row of `docs/machine-output.md` from before this spec is present with its type; `claim_detail`, `task_claims` (one done), and `coverage` equal `coverage --json`'s summary; with no requirements file, `coverage` is null |
| AC-11 | Scenario 16, step "next as JSON": ready specs get `action` with the skill and ID (implement, plan, specify, verify); parked, waiting, and claimed-by-another specs get null; a verify-declined blocked spec gets `plan`; the same in `status --json`'s `next` |
| AC-12 | Scenario 16, the steps above: under `JSDD_OUTPUT=json` without `--json`, each of `coverage`, `claims`, `claim`, `release`, and `done` prints its text lines |
| AC-13 | Scenario 16, final step "every schema is documented": each schema seen in the scenario appears in `docs/machine-output.md`; the reviewer checks the fields against the output at verify |

## Risks and unknowns

- **Lint.** No task check runs shellcheck, which CI runs. Run `shellcheck -S warning bin/jsdd hooks/*.sh .github/scripts/*.sh tests/scenarios/*.sh` before `/jsdd:verify`.
- **Changing `json_wrap`.** It is shared by every JSON command. Scenario 09 covers their envelopes, and T5's check runs it too.
- **Splitting a character in the tail.** `tail -c` can cut a UTF-8 character in two. jq turns the invalid bytes into U+FFFD, so the document stays valid JSON. A client may see one replacement character at the start of the tail. That is accepted.
- **Run time.** Scenario 16 runs the claim steps twice (local and remote), which adds a few seconds to the suite. CI already splits scenarios across jobs.
- **Interleaved output.** `claim next` in remote mode can loop over `claim_take` when it loses a race. Each retry prints nothing, and only the final outcome prints, so stdout stays one document.
- **Claim races (#48).** Spec and task claims are still checked in two steps, so a race can let both succeed. JSON reports what happened, not whether it was safe. #48 fixes it, in another spec.

## Deviations

| Task | What changed | Why |
| --- | --- | --- |
| T7 | `tests/scenarios/14-tickets.sh` also changed: its pinned key list of a `status --json` spec entry now includes `claim_detail` and `task_claims` | That step pins the exact keys, and R13 adds two on purpose (additive, P4); found by the full suite after T9 |
| T1 | `cmd_coverage` exits explicitly when `coverage_rows` fails (`\|\| exit $?`) | Under `json_wrap` the command runs in a `\|\| rc=$?` context, where `set -e` is off, so the missing-requirements error was ignored |
| T9 | A1/G1: `README.md` was not changed, although T9 and the R19 row named its jq line | Its line ("`jsdd` with `--json` or `JSDD_OUTPUT=json`") is still correct: the five new JSON commands need jq only with `--json`. Chosen by JoDi27 in verify round 1 |
| T5 | A1/G2: in JSON mode, `done` runs the check with stdin from `/dev/null`; in text mode it still reads the caller's stdin | A client that speaks over stdin, such as an MCP server on stdio, must never have a check read its pipe, which could hang or eat protocol bytes. Chosen by JoDi27 in verify round 1 |

## Amendments

### A1 · Verify round 1 (2026-12-12)

Source: verify-report.md round 1, approved by JoDi27 (2026-12-12).

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Record a Deviation: README.md unchanged; its jq line is still correct | Deviations row A1/G1 |
| G2 | Record a Deviation: the check's stdin is `/dev/null` in JSON mode | Deviations row A1/G2 |
| G3 | Move to BACKLOG.md: pass the claims to jq from a file in `status --json` and `claims --json` | BACKLOG.md "Next": "JSON claims on jq's command line" |
| G4 | Move to BACKLOG.md: `coverage --priority -` lists NFR rows in text but none in JSON | BACKLOG.md "Next": "`coverage --priority -` in JSON" |
| G5 | Fix the docs: the two missing `done` refusals and `release`'s exit codes in `docs/machine-output.md` | T10 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: (a) record a Deviation | (b) name the five commands in README.md's jq line | Chosen by JoDi27: the existing line is accurate |
| A1-2 | G2: (a) keep the closed stdin and record it | (b) let the check read stdin, as in text mode | Chosen by JoDi27: a stdio client must never have its pipe read by a check |
| A1-3 | G3: (a) BACKLOG.md | (b) read the claims with `--slurpfile` now | Chosen by JoDi27: no AC is affected, and it needs hundreds of claims at once |
| A1-4 | G4: (a) BACKLOG.md | (b) map `-` to null now | Chosen by JoDi27: `-` is not a documented value |
| A1-5 | G5: (a) fix the docs | (b) drop it | Chosen by JoDi27: the contract document must list every refusal and exit code a client sees (P4, R19) |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P4 The machine contract is stable | T10 only documents behavior that already exists; no output changes |
| Article 2 Tests prove acceptance criteria | T10 extends scenario 16's "every schema … is documented" step, which proves AC-13 |
| Article 4 Specs are living | Deviations A1/G1 and A1/G2 record both places where the code differs from the plan |
| Article 1 Happy path first | G3 and G4 go to BACKLOG.md "Next" instead of growing this spec |

#### Test strategy

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-13 | Scenario 16, step "every schema and new field a client reads here is documented", which T10 extends with the exact strings `no such task`, `has a check command`, and ``exit 0 (`released`, `no_claim`) or 1``, none of which the document holds today; the reviewer compares the rows with the output |
