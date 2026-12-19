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

Any other key passes (R6). The existing `warning: … unknown status` from `records` stays.

### `jsdd validate [<ID>] [--json]` (new command)

- Text: one line per problem, `specs/011-x/spec.md: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)`, or `specs/011-x/spec.md: title is missing`; then a summary, `2 of 11 specs invalid`; with none, `11 specs valid`. Exit 1 when any problem, else 0. An unknown ID exits 2.
- JSON (`jsdd.validate/1`, through `json_wrap`): `data` = `{ valid, checked, invalid, specs[]: { id, file, valid, problems[]: { key, value, allowed, message } } }`. `json_schema` gets `validate) SCHEMA="jsdd.validate/1"; SCHEMA_FLAG_ONLY=1`: the skills and the hook read its text, so it prints JSON only with `--json` (DEC-20), and it joins the flag-only list in `docs/machine-output.md`.
- `usage` gets the command; `docs/machine-output.md` gets the schema row.

### Board and `status --json`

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
| T8 | `docs/linking-issues.md` and `specs/README.md` are edited too | The first still said a malformed `tickets` entry is ignored (FR-ISSUE-02 changed); the second is this project's copy of the starter |

## Amendments
