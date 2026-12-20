# 011 · Plan: Spec frontmatter checked and enforced

## Approach

One awk program in `bin/jsdd`, `spec_problems`, reads the frontmatter of every spec in a single pass and prints one line per problem. Everything else reads it: a new `jsdd validate` command prints the problems as text or `jsdd.validate/1`; `jsdd status` and `status --json` mark the specs that have problems; `jsdd claim`, `jsdd pr`, and `jsdd auto run` refuse them (claims only once a spec is past draft, R11); the auto queue skips them; the plan and implement skills run `jsdd validate <ID>` at their gate; and the post-edit hook runs it on a written spec. An upgrade notice and an `### Upgrading` note ship with it. The schema rules live in that one place, so later keys (a tier, a flavor) add a rule there and every caller follows.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 (the agent can't tick its own boxes) | The check is a machine check in `bin/jsdd`, run by the skills, the commands, and the hook; nothing depends on a model noticing a bad spec. |
| P2 (plain Markdown and one script) | The rules are bash 3.2 and POSIX awk in `bin/jsdd`; jq only behind `need_jq`, for `--json`. No new files of state. |
| P3 (the core never names a channel) | The skill text says "run `jsdd validate <ID>`", with no client named. The hook is the plugin's, which may name Claude Code's hook protocol. |
| P4 (the machine contract is stable) | New schema `jsdd.validate/1`; additive fields only: `valid` and `problems[]` on `status --json` specs, `problems[]` on `jsdd.claim/1`, a new claim reason `invalid_spec`, a new queue skip reason `invalid_spec`. Exit codes keep their meanings: an invalid spec is exit 1 (`failed`). |
| Article 1 (happy path first) | Only frontmatter. Body checks, the git hook, and provenance stay in their own later specs (PLAN.md Phase 1). |
| Article 2 (tests prove ACs) | Every AC maps to a step in the new scenario `19-spec-schema.sh`, except AC-8's skill behavior and AC-12's hook, covered by the scenario's skill-text steps and the hook smoke test. |
| Article 3 (small increments) | Eight tasks, each one commit, each leaving the suite green. |
| Article 5 (decisions are written down) | D1 is cross-cutting (later schema work must use it): DEC-23 in `docs/product/decisions.md`. |
| Architecture checklist: "`bin/jsdd` checks only that the value is a known status" | No longer true once `jsdd validate` exists. Amend the line in `specs/constitution.md` (Amendments row) in T8: `bin/jsdd` checks the frontmatter (`jsdd validate`); the skills still set `status:`. |
| Architecture checklist: one scenario per workflow | New `tests/scenarios/19-spec-schema.sh`. |

## Design

### `spec_problems [<ID>]` (new, near `spec_facts`)

One `awk` over `specs/NNN-*/spec.md` (or one spec's), with these from the environment: the spec types (`SPEC_TYPES="feature spike baseline"`, a new constant beside `STATUSES`), `STATUSES`, the IDs that exist (from the folder names, so `depends_on` can be checked even when checking one spec), and whether ticketing is on (`tickets_on`). It takes and reports a spec by its folder number (as `spec_dir` and `cmd_claim` do), never by the frontmatter `id`, which may be missing or wrong. It prints one tab-separated line per problem: `id` (the folder number), `file` (from the repository root), `key`, `value` (the bad value, or `-` when missing), `allowed` (the allowed values or form, in words). Rules, in this order per spec:

| Key | Problem when |
| --- | --- |
| (frontmatter) | the file does not start with a `---` line, or it never closes |
| `id`, `title`, `type`, `status`, `updated` | missing or empty |
| `type` | not in `SPEC_TYPES` |
| `status` | not in `STATUSES` |
| `id` | not the three digits the folder name starts with |
| `updated` | not `YYYY-MM-DD`, or not a real calendar date (month, day, leap year) |
| `phase` | set and not a whole number (empty is allowed, as the template leaves it) |
| `depends_on`, `refs`, `tickets` | set and not a one-line list `[...]`: a key with no value followed by indented `- ` lines is a block list, reported once with "write it on one line: key: [\"a\", \"b\"]"; indented `- ` lines are consumed as the list first, so an item with a colon in it is never read as a key |
| `depends_on` | an entry that is not a spec ID, or names no spec folder |
| `tickets` | while ticketing is on, an entry that is not `#n` or `owner/repo#n`; while it is off, nothing (the board keeps its existing warning) |
| `tickets_read` | set and not a UTC time `YYYY-MM-DDTHH:MM:SSZ`, quoted or not |

Any other key passes (R6). The existing `warning: … unknown status` from `records` stays. (changed in A1) A tab in a bad value is replaced by a space before the message is built, so it cannot split the line.

### `jsdd validate [<ID>] [--json]` (new command)

- Text: one line per problem, `specs/011-x/spec.md: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)`, or `specs/011-x/spec.md: title is missing`; then a summary, `2 of 11 specs invalid`; with none, `11 specs valid`. Exit 1 when any problem, else 0. An unknown ID exits 2.
- JSON (`jsdd.validate/1`, through `json_wrap`): `data` = `{ valid, checked, invalid, specs[]: { id, file, valid, problems[]: { key, value, allowed, message } } }`. `json_schema` gets `validate) SCHEMA="jsdd.validate/1"; SCHEMA_FLAG_ONLY=1`: the skills and the hook read its text, so it prints JSON only with `--json` (DEC-20), and it joins the flag-only list in `docs/machine-output.md`.
- `usage` gets the command; `docs/machine-output.md` gets the schema row.

### Board and `status --json`

- (changed in A1) `next_rows` joins the same way and lists an invalid spec as `invalid`, not as ready, waiting, parked, or blocked; `next --json` gains `invalid[]`. See A1, Design.
- `board` reads `spec_problems` once and joins on the spec's folder (`records` column 10, `dir`), not the frontmatter `id`: an invalid spec's Status cell gets `, invalid` (as `, parked` today), and the summary line `N invalid`. `records` is unchanged, so `queue_rows` and other readers of its columns are untouched.
- `status_json` adds `valid` (boolean) to each spec, joined the same way; the problems themselves come from `jsdd validate`. `counts` stays by status. Scenario 14 pins the key list of a status spec entry: it gains `valid`.

### Refusals

- `cmd_claim`: after `norm_id`, if the spec has problems and its status is a known status other than `draft`, refuse: text `011 is invalid: <problems>; fix its frontmatter (jsdd validate 011)`, exit 1; JSON `claim_report refused invalid_spec` with `problems[]`. A `draft` spec, or one whose status is unknown, claims as today (R11). `claim_report` gains a `problems` argument; the field is `[]` on every other outcome.
- `cmd_pr` (body, `--title`, `--ready`) and `auto_run <ID>`: refuse with the same text on stderr and exit 1, before anything else. `pr` has no JSON output (DEC-20); for `auto run --json`, `json_wrap` puts the problems in `errors[].message`. Scenario 14 runs `jsdd pr` on a draft spec with a malformed `tickets` entry while ticketing is on: that step changes to expect the refusal, and a valid spec keeps the body check.
- `queue_rows`: a new skip, `invalid_spec`, "invalid frontmatter: run jsdd validate <ID>", checked after `blocked` and `parked`, so `auto run --loop` never takes one (R10, FR-AUTO-08). It joins the skip-reason table in `docs/machine-output.md`.

### Skills

- `skills/plan/SKILL.md` step 1 and `skills/implement/SKILL.md` step 1 (their Gate): "Run `jsdd validate <ID>`. If it fails, list its problems, change nothing, and stop: for a `draft` spec, suggest the specify skill (`/jsdd:specify <ID>`) or fixing the frontmatter by hand; past draft, fixing it by hand, since a claim on it is refused until it is valid." Placed before the claim, so a skill never claims an invalid spec. The specify skill is unchanged: it claims a draft spec, which R11 allows.

### Post-edit hook

`hooks/post-edit-status.sh`: when the edited file is a `spec.md`, after `status --write`, run `jsdd validate <ID>` (the ID from the folder name); if it fails, print its problems to stderr and exit 2. For a `PostToolUse` hook, exit 2 shows stderr to the agent and undoes nothing. Other files keep exit 0.

### Upgrade

- `NOTICES="docs-dir-1 spec-schema-1"` with `notice_spec_schema_1`: prints only when some spec is invalid ("Specs with invalid frontmatter now stop the plan and implement skills, jsdd claim, jsdd pr, and jsdd auto run. N specs here fail: run jsdd validate."), so a clean project never sees it.
- `CHANGELOG.md` "Unreleased": the entry, with an `### Upgrading` note: what now blocks, `jsdd validate`, and how to fix the common problems (a block list in `refs`, a missing `title`, an `id` that does not match its folder).
- The release is minor (`release:minor` label): it refuses input that passed before.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | `jsdd validate [<ID>]`, `spec_problems` |
| R2 | `spec_problems`: required keys |
| R3 | `spec_problems`: `type`, `status` |
| R4 | `spec_problems`: `id` against the folder |
| R5 | `spec_problems`: `updated`, `phase`, lists, `depends_on`, `tickets`, `tickets_read` |
| R6 | `spec_problems`: unknown keys pass |
| R7 | `jsdd validate` text output and exit codes |
| R8 | `jsdd validate --json`, `docs/machine-output.md` |
| R9 | plan and implement skills, step 1 |
| R10 | `cmd_claim`, `cmd_pr`, `auto_run`; the loop through `queue_rows` |
| R11 | `cmd_claim`: draft or unknown status still claims |
| R12 | `board`, `status_json` (`valid`) |
| R13 | `hooks/post-edit-status.sh` |
| R14 | `notice_spec_schema_1`, CHANGELOG `### Upgrading` |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | The schema rules live in one awk, `spec_problems`, that every caller reads; later keys add a rule there (DEC-23) | Each command checks what it needs; a schema file read at run time | One rule source behind every caller is P2's "rules run in `bin/jsdd`"; a schema file would need a parser bash 3.2 and awk don't have |
| D2 | `records` keeps its columns; the board and `status --json` join `spec_problems` by ID | A 15th column in `records` | `queue_rows` and others `read` records by position; a new column would shift them |
| D3 | An invalid spec is exit 1 (`failed`) everywhere | A new exit code | The exit table says codes change only compatibly; 1 already means a check failed |
| D4 | The claim refusal applies only past draft (R11); the skills check before claiming | Refuse every claim | The specify skill must claim a draft to fix it |
| D5 | `tickets` entries are checked only while ticketing is on | Always check them | With ticketing off they are ignored today, with a warning; failing them would block projects that never turned ticketing on |
| D6 | `validate` prints JSON only with `--json` (DEC-20) | Follow `JSDD_OUTPUT` | The skills and the hook read its text; under the cloud profile they would otherwise get the JSON envelope |
| D8 | Specs are keyed by folder number, never by frontmatter `id` | Key by `id` | A missing or mismatched `id` is one of the problems; keying by it would mark no spec, or the wrong one |
| D9 | `status --json` gets `valid` only, not the problems | Also `problems[]` | R12 asks only whether each spec is valid; `jsdd validate --json` has the detail |
| D7 | The hook reports through exit 2 on stderr | Print and exit 0 | Exit 0 output is not shown to the agent; exit 2 on `PostToolUse` is shown and undoes nothing |

## Test strategy

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-1 | Scenario 19: `widget`/`banana` spec, text output and exit 1 |
| AC-2 | Scenario 19: missing `title`, empty `status`, `jsdd validate` with no ID |
| AC-3 | Scenario 19: `id: 012` in folder `011-x` |
| AC-4 | Scenario 19: one spec per bad value (`updated`, `phase`, a block list whose item has a colon, missing `depends_on`, `tickets`, `tickets_read`); an unquoted valid `tickets_read` passes |
| AC-5 | Scenario 19: extra `owner:` key, exit 0 |
| AC-6 | Scenario 19 runs `jsdd validate` on a copy of this repository's `specs/` and expects exit 0 |
| AC-7 | Scenario 19: `--json` problems and exit code match the text; a grep that `docs/machine-output.md` lists `jsdd.validate/1` |
| AC-8 | Scenario 19: the plan and implement skills' Gate runs `jsdd validate` before the claim (text check); at verify, a manual run of the plan skill on an invalid spec |
| AC-9 | Scenario 19: `claim`, `pr`, `auto run` on a `planned` invalid spec exit non-zero naming the problems; `claim --json` has `invalid_spec` and `problems[]`; `auto run --json` has them in `errors[].message`; `auto queue --json` skips it as `invalid_spec`. Scenario 14's `pr` step expects the refusal |
| AC-10 | Scenario 19: claims on an invalid `draft` spec and a `banana` spec succeed |
| AC-11 | Scenario 19: board row `, invalid` and the count, including a spec whose `id` is wrong; `status --json` `valid` false only for that spec; scenarios 14 and 16 updated for the added key only |
| AC-12 | `.github/scripts/smoke.sh`: hook input for a `spec.md` with `status: banana` exits 2 naming it |
| AC-13 | Scenario 19: `jsdd notices` shows `spec-schema-1` once while a spec is invalid, and not while all are valid; a grep for `### Upgrading` in `CHANGELOG.md` Unreleased |

## Risks and unknowns

- **Speed of the board.** `spec_problems` adds one awk pass over every spec to `jsdd status`. T3 times `jsdd status` before and after on a 200-spec fixture and records the numbers in Deviations if it is more than 10% slower.
- **A run's pull request on a spec that turned invalid.** The auto skill's pull-request step runs `jsdd pr <ID>` and `--title`; on a spec that became invalid during the run they now refuse. T6 adds a line to that step: when `jsdd pr` refuses, the run stops with the problems in its report instead of opening a pull request.
- **AC-8 in an unattended run.** Its proof is a skill-text check plus a manual run at verify; fine for this interactive spec, not for autopilot.
- **Existing projects stop.** Any project with a sloppy header is blocked at its next plan, implement, claim, pr, or run. The notice, the board mark, and precise messages are the cushion (DEC-21). The three `jsdd-mcp` spikes with block-list `refs` were already fixed.
- **Windows and CRLF.** `spec_problems` strips `\r` like `fm`; the scenario writes one CRLF spec.
- **Dependents.** `jsdd-mcp` and `jsdd-runtime` pin a release; the new refusals reach them only when they move the pin, and the new JSON fields are additive.

## Deviations

| Task | Change | Why |
| --- | --- | --- |
| T1 | `spec_problems` prints seven columns, not five: the message as `jsdd validate` prints it, and whether there is a bad value | Every caller prints the same line without rebuilding it, and JSON can tell a missing key (`value: null`) from a bad value of `-` |
| T1 | An empty file, and a spec whose frontmatter never closes, get one `frontmatter` problem and no others | The keys of a block that is not there would each be reported as missing |
| T3 | No slowdown recorded: `jsdd status` on a 200-spec fixture took about 6.4 s before and 6.0 to 6.3 s after (five runs each, macOS) | The plan asked for the numbers; the extra awk pass is within the noise |
| T7 | The hook checks a `spec.md` only when it is `specs/NNN-slug/spec.md` from the root of its checkout | A `specs/` folder elsewhere in the tree (a test fixture) would otherwise be checked as the project's spec of the same number |
| A1/G3 | `jsdd validate <ID>` on a spec folder with no `spec.md` exits 1 with `NNN has no spec.md`; `jsdd validate` with no ID leaves the folder out; a `depends_on` that names it passes. | The plan covered only an unknown ID (exit 2). A folder with no `spec.md` is not a spec yet, and `records` already warns about it on the board. |
| A1/G3 | Unindented `- ` lines under a key with no value count as a block list too, not only indented ones. | YAML allows both forms, and either one is the list the kit cannot read. |
| A1/G3 | With `--json`, `jsdd validate` writes its summary (`N of M specs invalid`) to stderr, so it becomes `errors[0].message`. | The envelope's message would otherwise be "exit 1: failed". |
| T8 | `docs/linking-issues.md` and `specs/README.md` are edited too | The first still said a malformed `tickets` entry is ignored (FR-ISSUE-02 changed); the second is this project's copy of the starter |

## Amendments

### A1 · Verify round 1 (2026-12-20)

Source: verify-report.md round 1, approved by Jose Carpinteiro, in the session, 2026-12-20. The spec changes (G2, and the first part of G4) were made by /jsdd:specify on 2026-12-20: R2 and R5 reworded, R15, R16, AC-14, AC-15, and AC-16 added.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: a tab in a bad value cuts the problem's message and gives `value: null` | T9 |
| G2 | Change the spec: R2 and R5 name the mandatory and optional keys; an optional key that is missing or empty passes (option a, with the owner's addition) | spec.md R2 and R5 reworded, R16, AC-14, and AC-16 added by /jsdd:specify; T10 (AC-14, a test only: the code already passes), T12 (R16) |
| G3 | Record a Deviation | Deviations rows A1/G3 (three) |
| G4 | Split by the owner: (a) change the spec: `jsdd next` lists an invalid spec as invalid; (b) move the rest to BACKLOG.md | (a) spec.md R15 and AC-15 added by /jsdd:specify; T11. (b) BACKLOG.md "Next": "Check the form of `refs` entries", "Report a frontmatter key written twice", "Report two spec folders with one number" |
| G5 | Fix the skill text: the Gate's advice covers a spec whose status the kit does not know (option a) | T13 |

#### Design

- **`jsdd next` (R15).** `next_rows` reads `invalid_specs` once, as the board does. It keys every array it builds (status, type, title, dependencies, claims, parked, tickets) by the spec's folder number (`records` column 10), never the `id` key (D8), for every spec, valid or not, and looks `depends_on` entries up by that key: today it keys them by `id`, so a spec whose `id` repeats another's overwrites it and one with no `id` gets a row with an empty ID. For a valid spec the two are the same, so its rows do not change. A spec that is invalid and whose status is not `done` or `dropped` leaves every other kind and gets one row of a new kind, `invalid`, after the ready rows: the folder number as its ID, its type, status, and title as they are written (which may be missing or not ones the kit knows), `jsdd validate <ID>` as what to run, and no skill. Its status still counts for the specs that depend on it, as today. A spec whose status the kit does not know is not listed today; invalid, it now is.
- **Text.** `next_up` prints the invalid rows under a heading of their own, "Invalid frontmatter:", between the ready list and "Waiting for you:", one line each: `  002  jsdd validate 002`. The line "(nothing actionable; create a spec with /jsdd:specify)" is printed only when there is neither a ready row nor an invalid one. The "Next up" section under the board is the same function; `specs/STATUS.md` has no Next up, as today.
- **JSON.** `next_json` adds `invalid[]` to `jsdd.next/1` (and so to `next` in `jsdd.status/1`): each entry has the fields every entry has (`id`, `type`, `status`, `title`, `tickets[]`, `action`: null) plus `next`: the command. Its `id` is the folder number, which is the first three characters of `dir` in `jsdd.status/1` `specs[]` (whose `id` is the `id` key): a client joins the two on `dir`. `type` and `status` are null when the key is missing or empty, and `title` is an empty string when it is. The four existing lists keep their fields. `docs/machine-output.md` gets the list and these rules.
- **A tab in a bad value (G1).** `bad` takes the tabs out of the value before it builds the message, so the record `emit` prints has seven columns whatever the value holds.
- **The keys in the workflow guide (R16).** The frontmatter section of `starters/specs/README.md` gets the spec's table of keys (mandatory or optional, and the form of the value). The paragraph T8 wrote keeps its two other statements: other keys are the project's to add, and what refuses an invalid spec, to which `jsdd next` listing it as invalid is added. The YAML example above it gains `title`, which is mandatory. `specs/README.md` is this project's copy.
- **The Gate's advice (G5).** In the plan and implement skills: "for a `draft` spec, or one whose status the kit does not know, suggest the specify skill … or fixing the frontmatter by hand; for any other, fixing it by hand, since a claim on it is refused until it is valid", which is R11's rule.

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G2: change the spec, and say for each key whether it is mandatory or optional | (b) fix the code: an empty list key is a problem | Chosen by the owner: "optional fields should not throw errors. the schema definition should say if a field is optional or mandatory". An optional key with a malformed value still fails (owner, 2026-12-20) |
| A1-2 | G4: `jsdd next` not offering an invalid spec goes into this spec; the other three follow-ups go to BACKLOG.md | All four to BACKLOG.md | Chosen by the owner: shipping the block without it leaves `next` pointing at a step that refuses |
| A1-3 | G5: fix the skill text | (b) drop the gap | Chosen by the owner |
| A1-4 | `next --json` gets an added list, `invalid[]`; an invalid spec is in no other list | A `valid` field on every entry, with the spec left in its list | R15 asks for an added list and for the spec to leave ready, waiting, parked, and blocked; a client that reads only `ready[]` then never offers it |
| A1-5 | An invalid row's ID is the folder number | The `id` key | D8: the `id` key may be the problem; `jsdd validate <ID>` takes the folder number |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P1 | `next` reads the same machine check as every other caller; T9 to T13 each have a command as their check. |
| P2, DEC-23 | No new rule: `next_rows` reads `spec_problems` through `invalid_specs`. bash 3.2 and POSIX awk; jq only for `--json`. |
| P3 | The Gate's new wording names the specify skill before its `/jsdd:specify`; `.github/scripts/check-skills.sh` runs in scenario 15, in T13's check. |
| P4 | `invalid[]` is an added list in `jsdd.next/1`; no field is renamed or removed. An invalid spec leaves `ready[]`: the release is already minor and its CHANGELOG entry says so (T11). |
| Article 2 | AC-14, AC-15, and AC-16 each get steps in scenario 19; AC-1 and AC-7 get the tab step. |
| Article 3 | Five tasks, each one commit. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-1, AC-7 | Scenario 19, a new step: `status: a<TAB>b` prints the whole line with the tab as a space, and `--json` has a `value` that is not null and the same `message` (G1) |
| AC-8 | Scenario 19, the skill-text step, extended: the Gate line of the plan and implement skills names a status the kit does not know beside `draft` (G5); scenario 15 for the skill rules |
| AC-14 | Scenario 19, a new step: a spec with `phase:`, `depends_on:`, `refs:`, `tickets:`, and `tickets_read:` empty (ticketing on), and one with none of those keys: `jsdd validate` exits 0 for both |
| AC-15 | Scenario 19, new steps. (1) Invalid specs that are `planned`, `status: banana`, parked, waiting on a spec that is not done, `blocked`, `done`, and `dropped`, among valid ones: `jsdd next` lists the first five once each under "Invalid frontmatter:" with `jsdd validate <ID>`, none as ready, waiting, parked, or blocked, and not the `done` or `dropped` one; the valid specs' lines are as before; `jsdd status` shows the same lines under "Next up:"; `next --json` has them in `invalid[]` only, and the other lists' entries are unchanged; fixed, each is back where it was. (2) By folder: an invalid spec whose `id` is a valid spec's, and one with no `id`, `type`, or `title`: each is listed once with its folder number, the valid spec's line and `ready[]` entry are unchanged, no entry of `next --json` has an empty `id`, and the second has `type: null` and `title: ""`. (3) With only invalid specs unfinished, the "(nothing actionable…)" line is not printed. Scenario 16 still finds `status --json`'s `next` equal to `next --json` |
| AC-16 | Scenario 19, a new step: the frontmatter section of `starters/specs/README.md` has a row for each of the ten keys with "mandatory" or "optional", and the Value cell of `updated` and of `depends_on` says its form |

#### Risks

- **Clients that read `next --json`.** A client that shows only the four lists it knows (such as `jsdd-mcp` on a pinned kit) stops showing an invalid spec in `ready[]` and does not show it elsewhere until it reads `invalid[]`. The board and `status --json`'s `valid` still mark it. The CHANGELOG entry names the list.
- **Scenario 16 reads an action from the four lists by name.** Its fixture has no invalid spec, so it is untouched; T11's check runs it.
- **Two passes of `spec_problems` in `jsdd status`.** The board and Next up each read it (as `status --json` already does). T3 timed one pass within the noise on 200 specs; T11 times `jsdd status` again on that fixture and records it in Deviations if it is more than 10% slower.
- **T10 adds a test for behavior the code already has.** Its check passes before the task; it is there so AC-14 stays proven.

### A2 · Verify round 2 (2026-12-20)

Source: verify-report.md round 2, approved by Jose Carpinteiro, in the session, 2026-12-20.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: a tab in `status`, `type`, or `title` shifts the columns of `records`, so the board, `jsdd next`, and `status --json` misread the spec (option a) | T14 |

#### Design

- **`spec_facts`.** It reads each frontmatter value once, for `records` (and for `jsdd pr`, which takes only the tickets from it). It replaces every tab in a value with a space as it reads it, for every key, so no value can add a column to the tab-separated line `records` prints (`id`, `type`, `status`, `phase`, `depends_on`, `title`, `parked`, `tickets`). `spec_problems` already shows a bad value that way (A1, T9), so the board's Status cell and the problem's message show the same text: `a b`. A value with no tab is read as before. The function's comment says so for every value, not only `parked`.
- **The unknown-status warning.** `records` warns when a status is not one the kit knows, by looking for it between spaces in the list of statuses. With the tab now a space, `draft<TAB>approved` would be found there and lose its warning. `records` uses `known_status` instead, which refuses a value with white space in it, so the warning stays as it is today.
- **The readers.** The board, `jsdd next`, `status --json`, and the queue all read `records`; the one change covers them. `fm`, `coverage`, and `capabilities` do not go through `spec_facts` and are not changed.
- **`docs/machine-output.md`.** The `invalid[]` text says `type` and `status` are as written; it gains "(a tab as a space)".
- **What follows from it.** A spec with `status: a<TAB>b` is one row of the board, marked `, invalid` and counted; `jsdd next` lists it under "Invalid frontmatter:" and in `invalid[]`, with `status: "a b"`; `status --json` exits 0 with `valid: false` for it. A valid spec with a tab in its `title` keeps its ID, and its title is shown with a space.

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A2-1 | G1: fix the code | (b) move it to BACKLOG.md | Chosen by the owner. It is the input round 1's G1 was fixed for in `jsdd validate`; the board and `jsdd next` should not lose the spec that `validate` reports |
| A2-2 | Take the tabs out where `spec_facts` reads a value, for every key | Only `status`, `type`, and `title`; or where `records` prints its line | One place, before any reader; `depends_on` and `phase` shift the columns the same way |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2 | One change in `bin/jsdd`, POSIX awk. |
| P4 | No field is added or removed; `status --json` no longer fails on such a spec. |
| Article 2 | AC-11 and AC-15 get a step in scenario 19. |
| Article 3 | One task, one commit. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-11 | Scenario 19, a new step: with `status: a<TAB>b` in one spec, the board has one row for it, `a b, invalid`, the count says 1 invalid, the other rows are unchanged, and `status --json` exits 0 with `valid` false only for that spec |
| AC-15 | The same step: `jsdd next` lists the spec once under "Invalid frontmatter:" and `next --json` has it in `invalid[]` with `status: "a b"`; and a valid spec whose `title` has a tab is listed under its own ID, in `ready[]`, with the tab as a space; a valid spec with `depends_on: ["001",<TAB>"003"]` is listed as waiting on 001 and 003; and `jsdd auto queue --json` in autopilot mode takes the valid spec whose title has a tab, with nothing on stderr |
| (no AC: kept behavior) | The same step: `jsdd status` still warns `unknown status` for `status: draft<TAB>approved` |

#### Risks

- **A value that held a tab on purpose.** None is known: every key the kit reads is an ID, a word, a date, a list, or a title.

### A3 · Verify round 3 (2026-12-20)

Source: verify-report.md round 3, approved by Jose Carpinteiro, in the session, 2026-12-20.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: `jsdd auto queue` and `jsdd auto dry-run` skip an invalid spec with no `title` or no `id` under a wrong reason, with an awk error (option a) | T15 |

#### Design

- **`queue_rows`.** Its awk reads `records` and hands each live spec's line to a shell `read`, which splits on tabs and drops an empty column: a missing `id` (column 1) or `title` (column 9) shifts every column after it. The awk now writes `-` in any empty column of the line it prints, and puts the spec's folder number (the first three characters of column 10) in the ID column, so the `read` gets every column whatever the frontmatter holds.
- **Keyed by folder.** The awk keys each spec's status by its folder number and looks `depends_on` entries up by it, as `next_rows` does since A1 (D8, A1-5): a spec whose `id` is missing or another spec's can no longer change what another spec waits on. It sorts by the folder, not the `id` key. For a valid spec the two are the same, so its row does not change.
- **What follows from it.** An invalid spec with no `title` or no `id`, whose status the queue lists, is skipped as `invalid_spec` with "invalid frontmatter: run jsdd validate <ID>", its folder number as its ID, and nothing on stderr, in `jsdd auto queue` and `jsdd auto dry-run`, text and `--json`. The order of the skip reasons is unchanged: `blocked` and `parked` come first.
- **The warnings of `records`.** Its three warnings (an unknown status, a `tickets` entry it ignores, tickets while ticketing is off) name the spec by its `id` key: with no `id` the warning names no spec, and with another spec's `id` it blames that spec. They reach stderr and `warnings[]` of every `--json` command, the queue's included. They name the spec by its folder number instead; for a valid spec the text is the same.
- **`docs/machine-output.md`.** The `jsdd.queue/1` row says that an entry's `id` is the number the spec's folder starts with, and that `type` is `-` when the key is missing, as the `jsdd.next/1` row says for `invalid[]`.
- **Not changed.** A spec whose status the kit does not know is in no list of the queue, as before; `jsdd next` lists it as invalid (R15). `jsdd coverage` and `jsdd capabilities` still label a spec by its `id` key, and the board and `status --json` still sort by it: no R of this spec covers them.

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A3-1 | G1: fix the code | (b) move it to BACKLOG.md and record a Deviation | Chosen by the owner. A missing `title` is the first common problem the Upgrading note names, and the queue's reason is what a loop's report and a client show for it |
| A3-2 | Fill empty columns and set the folder number in `queue_rows`' own awk | Make `records` print `-` for an empty `id` or `title` | `records`' other readers (the board, `jsdd next`, `status --json`) read those columns as they are, and tests pin their output; the queue is the only reader that loses an empty column |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2 | One function in `bin/jsdd`, bash 3.2 and POSIX awk. |
| P4 | No field or reason is added: `invalid_spec` is already documented. An entry that had a garbled `id` now has the folder number. |
| Article 2 | AC-9 gets a step in scenario 19. |
| Article 3 | One task, one commit. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-9 | Scenario 19, a new step, in autopilot mode: a `planned` spec with no `title`, one with no `id`, and one whose `id` is a valid spec's are each in `skip[]` of `jsdd auto queue --json` with `reason: invalid_spec`, the folder number as `id`, and `detail` naming `jsdd validate <ID>`; no line of `warnings[]` has `awk`; the valid specs' entries in `take[]` and `skip[]` are the same as before those specs were broken (a valid spec that waits on the one whose `id` is repeated still waits on it alone); `jsdd auto dry-run` lists the three under "Left out:" with the same reason; a `blocked` spec with no `id` keeps the reason `blocked`, with its folder number as `id`; the text `jsdd auto queue` prints nothing on stderr but the warnings of `records`; fixed, each is taken again. And `jsdd status` warns `unknown status` naming the folder number for a spec with no `id` and for one with another spec's `id`. `docs/machine-output.md`'s `jsdd.queue/1` row says the `id` is the folder number |

#### Risks

- **A client that kept the garbled ID.** None can have relied on `id: "feature"`; the entry now has the folder number.
