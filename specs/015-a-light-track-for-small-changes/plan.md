# 015 · Plan: A light track for small changes

## Approach

Add `fix` to the spec types and reuse everything a feature already has: the same IDs, statuses, `tasks.md`, claims, `jsdd done`, suite, coverage, and capability merge. `bin/jsdd` changes only where it assumes a type: creating a spec, the next command, where Deviations are, the suite rule for pull requests, and the queue. The rest is skill text: the specify skill writes the fix and its tasks, the implement skill approves and builds it, and the verify skill checks it without a reviewer unless behavior changes. No new skill, status, gate, or command.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | Tasks are ticked by `jsdd done` on a passing check, as today. A fix closes on its checks and a fresh `jsdd suite` pass, both machine checks. Its spec and tasks are approved by a person, who starts the implement skill. A fix that changes behavior also gets the reviewer |
| P2 Plain Markdown and one script | Two Markdown templates and changes in `bin/jsdd` (bash 3.2, POSIX awk). No new dependency |
| P3 The core never names a channel | New skill text names skills as "the implement skill (`/jsdd:implement`)" and helpers by the DEC-19 wording. `check-skills.sh` runs on it in scenario 23 |
| P4 The machine contract is stable | `type` can now be `fix` in the documents that carry a type, and `jsdd.queue/1` keeps its reason codes (`type_out_of_scope`). No field is removed or renamed. The changelog says so |
| 1 Happy path first | Unattended runs are left to BACKLOG.md, as the spec says |
| 2 Tests prove acceptance criteria | Scenario 23 proves what `jsdd` does and pins the skill text; a recorded live walkthrough (T10) proves what a session does with it |
| 3 Small, traceable increments | Ten tasks, one commit each |
| 5 Decisions are written down | D1 settles ND-01 (DEC-28), D2 settles ND-02 (DEC-29), D3 is DEC-30 |
| 6 Verify current docs | No library, SDK, or outside tool is added or used in a new way |
| Architecture checklist | Rules stay in `bin/jsdd`; skills set `status:` at the step that says so; no gate is added, and the `GATES` descriptions name the skills that now reach each gate; the new workflow gets its own scenario |

## Design

### The type and its templates

- `SPEC_TYPES="feature fix spike baseline"`. `spec_problems` and its messages follow from it, so `jsdd validate` accepts `fix` and lists the four types. `tests/scenarios/19-spec-schema.sh` pins the old list on five lines and changes with it.
- `cmd_new` gets `fix) tpl=fix.md`, and its error reads `unknown type '<x>' (use feature, fix, spike, or baseline)`. The usage text says `new <feature|fix|spike|baseline> <title>`.
- `templates/fix.md`: the frontmatter of `spec.md` with `type: fix`, then `## Problem`, `## Requirements`, `## Acceptance criteria`, `## Capability changes`, and `## Changelog`. Its comments say that the table stays empty when the fix restores what a row already says, and that open questions go in as clarification markers, and their answers into the text and one changelog line. Its Capability changes table has only the header rows, so an untouched one means "none".
- `templates/fix-tasks.md`: `## Tasks` with one example task in the block form of `tasks.md`, whose `refs:` line is `refs: none`; `## Deviations`; and `## Evidence`. Its comment gives the task rules in a few lines and points to no plan. `jsdd template` lists both files without a code change.
- `jsdd new fix` creates only `spec.md`, like every type. The specify skill writes `tasks.md` from `jsdd template fix-tasks`.

### What to run next

`next_rows` gets a branch for `type[k] == "fix"`, after the claimed case and beside the spike and baseline cases:

| State of the fix | Hint | Skill |
| --- | --- | --- |
| every task ticked | `/jsdd:verify <ID>` | verify |
| no task free | the task note, as for a feature | none |
| `in-progress` (or `planned`) | `/jsdd:implement <ID>` with the task note | implement |
| `draft`, spec change approved at verification | `/jsdd:specify <ID>, then /jsdd:implement <ID>` | specify |
| `draft` with open markers | `/jsdd:specify <ID>` with the count | specify |
| `approved` (repairs approved at verification) | `/jsdd:implement <ID>` with "(repairs from verify)" | implement |
| `draft` | `review spec and tasks, then /jsdd:implement <ID>` | implement |

- A `blocked` fix with a declined report says "resume with /jsdd:implement <ID>", with the implement skill as its action.
- `cmd_context` without a `tasks.md` says "plan it first" for a feature and "the specify skill writes a fix's tasks: /jsdd:specify <ID>" for a fix.
- The comments in `records` that name `/jsdd:plan` as the next step mention the fix too.

### Deviations, suite, and pull request

- `deviations_file <spec folder>` prints `tasks.md` for a fix and `plan.md` for any other type. `cmd_freeze` reads Deviations from it, and its error names that file: `--accept needs a row in tasks.md's Deviations that names T1`. `cmd_pr` reads it too, under the heading "Deviations" for a fix.
- `needs_suite <spec.md>` is true for the types that change code, `feature` and `fix`. `pr_ready` and `cmd_pr` use it instead of comparing with `feature`. The run result keeps its own comparison: runs do not take fixes yet (Scope).
- `suite`, `suite --check`, `done`, `claim`, `coverage`, `capabilities`, and the board do not look at the type for these steps, or treat anything but a baseline or spike as they treat a feature. They need no change; scenario 23 proves each on a fix.

### The queue

`queue_rows` first checks the frontmatter, so an invalid fix keeps `invalid_spec` and its reason, also when it is `blocked` or parked (changed in A2), and then checks for a fix, before `blocked` and every other reason, because those name the plan skill. For other types the order of reasons stays as it is. It prints `unattended runs do not take fixes yet: a person runs /jsdd:<skill> <ID>` with the code `type_out_of_scope`. The skill is `verify` when every task is ticked, `specify` when markers are open or a spec change waits, else `implement`. `docs/machine-output.md` says that the code covers a fix in every mode. The auto skill's Type check in step 1 names a fix as a type no mode runs, so a run started by ID refuses it as well.

### The specify skill

- **Step 2, choosing the type.** Propose `fix` when the work corrects or adjusts one behavior, needs no choice between real alternatives and no new dependency, and fits in at most three tasks. Otherwise propose `feature`. Say which and why in one line; the person's choice wins. When the input already names a type, use it, and say so if a limit is broken. Create it with `jsdd new fix "<title>"`.
- **Step 3, writing a fix.** The sections of its template, by the same rules as a feature (EARS, one AC per R, tags, `refs`, a new row when none describes the behavior). Exception to "one Capability changes line per tagged row": a fix that restores what the row's entry already says has no line for it. A behavior with no entry is `adds`.
- **Step 3, its tasks.** Write `tasks.md` in the same step from `jsdd template fix-tasks`: at most three tasks unless the person chose otherwise, each with files, exactly one check, the ACs it serves, and `refs: none`, because its own text and the spec must be enough.
- **Step 4** writes an answer into the text and adds it to the changelog as `Q: … A: … (date)`: a fix has no Open questions section.
- **Step 5** names the implement skill as the next step for a fix, and says that running it approves the spec and the tasks.
- **Step 3a** on a fix: the same edits, but the next step is the implement skill.
- **A spec that became a feature** (see "Growing into a feature"): add the sections a feature has and a fix lacks.
- The frontmatter `description` says it creates feature and fix specs.

### The implement skill

A short section, "Fix specs", placed before the gate and referred to from it, says what differs:

- **Modes.** Unattended runs do not take fixes yet, so a fix is always a person's work, whatever `jsdd mode` says. When this session has no open run (`jsdd run active` prints nothing), the person's start of the skill passes the two approval gates below, and every later gate asks, as in `manual` mode; the skill's autopilot and autonomous rules do not apply, and it runs no `jsdd freeze`. When a run is open, stop: say that runs do not take fixes yet. The verify and specify skills say the same for a fix.
- **Gate.** A fix may be `draft`, `approved`, `blocked` with a declined report, `planned`, or `in-progress`. Before starting, check that `spec.md` has no clarification marker, that `tasks.md` has a task, and that every task has a check. If not, name what is missing, change nothing, and suggest the specify skill. The same goes for a `draft` fix with an approved report while a kept spec-change gap has no changelog line "Verify round <r>/G<n>: …": the specify skill makes that change first.
- **Approval.** On a `draft` fix, running the skill is the person's approval of the spec and tasks together (gate `spec.approve`, then gate `plan.approve`): set `in-progress` and add the changelog line "Approved with its tasks (<person>); implementing."
- **Reading.** There is no `plan.md`: read `spec.md` and `tasks.md`. Deviations go in the Deviations section of `tasks.md`. A helper (step 2a) is given the paths that exist, and the Deviations from there.
- **Repairs.** With a `verify-report.md` whose Decision is `approved` and that has no "Planned as" yet, or whose Decision is `declined` (running the skill resumes it: ask which gaps to repair, gate `verify.gaps`), turn each kept gap into what its action says, before claiming anything: a new task under `### Repairs from verify round <n>`, ending `→ AC-n (G1)`; a Deviations row; a `BACKLOG.md` item; or, for a spec change the specify skill has made, a task when the code still has to change, and nothing otherwise. Fill "Planned as" with the task IDs, set `in-progress`, and go on. When no task came out of it, suggest the verify skill. When a person resumes a declined report, first record each answer on its gap (`Chosen: …` or `(dropped by <who>)`) and set Decision to `approved (<person>, via /jsdd:implement, <date>)`; only then change the status. When they keep a spec change, set `draft` and suggest the specify skill first, which `next` then names too. A gap with options and no `Chosen:` answer is asked about (gate `verify.gap_option`).
- **Limits.** When the work needs a choice between real alternatives, a new dependency, a second behavior, or a fourth task, stop, say which limit was broken, and ask whether to make it a feature or go on as a fix (gate `implement.stuck`). Repairs do not count towards the three tasks. When the person already accepted a broken limit, do not ask about it again: the changelog line that records the answer says so.
- **`GATES`.** The descriptions in `bin/jsdd` say which skills reach a gate: `spec.approve`, `verify.gaps`, and `verify.gap_option` now name the implement skill too.
- **Description.** The frontmatter's `description` says it builds planned features and approves and builds fix specs, from `draft`.
- **Finish.** Suggest the verify skill once every task is ticked; never start it.

The implementer's prompt (`references/sdd-implementer.md`) says that a fix has no `plan.md` and that its Deviations come from `tasks.md`. `sync-agents.sh` copies it to `agents/sdd-implementer.md`.

### The verify skill

- **Step 1 on a fix.** Where the gate sends a feature to the plan skill (gaps approved or declined, a spec change waiting), it sends a fix to the implement skill, after the specify skill for a spec change. The frontmatter's `description` says the same. The status skill, which says that a declined verification resumes with the plan skill, names the implement skill for a fix.
- **Step 2a on a fix.** Every check of a feature but the plan's: the AC checks come from the tasks and the spec, since there is no test strategy. Fill the Evidence table, run `jsdd suite <ID>`, and compare each R with the code as today.
- **Reviewer.** Start it only when the Capability changes table has a line. Tell it that the spec is a fix. With no line, say in the report that no reviewer ran, and why. If the code turns out to change a behavior that a row or its entry records while the table is empty, that is a gap: the table is wrong, or the code is.
- **Step 2d on a fix.** The same report and questions. Approved with no spec change: `approved`, and the next step is the implement skill. With a spec change: `draft`, then the specify skill, then the implement skill. Declined: `blocked`, resumed by the implement skill.
- **Two rounds.** A repeated gap on a fix offers (a) change the spec, (b) make it a feature, (c) drop the gap. On a fix, a gap is repeated when a repair for the same problem on the same AC or R was built in any earlier round, not only the one just before. Another problem on that AC or R is a new gap and can get a repair, and a repair built before the spec changed that AC or R does not count. The record is `tasks.md`: the ticked tasks under its "### Repairs from verify round <n>" headings, because each round overwrites the report. For other types the rule stays as it is. (changed in A1)
- **Step 3** closes a fix as it closes a feature, `jsdd suite <ID> --check` included.

The reviewer's prompt gets a paragraph in Verify mode: a fix has no `plan.md`; judge the ACs (item 2), the requirements against the code (item 3), and unrequested behavior (item 4); skip plan drift and the architecture checklist. `sync-agents.sh` copies it. The comments in `templates/verify-report.md` name the implement skill for a fix.

### Growing into a feature

One change of type, done by the implement skill (a limit broken, or the person asks) or the verify skill (option (b) on a repeated gap):

1. Set `type: feature` and `status: draft`, and add the changelog line "Became a feature: <why>." Add a clarification marker, `became a feature because <why>: what is in and out of scope, and what should happen?` under Problem, so `jsdd next` names the specify skill and the plan skill refuses the spec until it is settled. Keep the ID, the rest of the text, and `tasks.md` as they are. Release the claims and suggest the specify skill.
2. The specify skill sees that line in the changelog and no `plan.md`. It adds Scope and User scenarios, settles the marker with the person, and works the answer into the requirements. An approved report's kept gaps are handled by step 3a.
3. The plan skill writes `plan.md` as for a new feature. When `tasks.md` already exists, it keeps the ticked tasks unchanged, may rewrite the unticked ones, numbers new tasks after the last ID, moves the Deviations section into `plan.md`, and plans the kept gaps of a report that has no "Planned as". Amend mode applies only when `plan.md` exists.

The plan skill also stops on a spec that is still a fix: "a fix has no plan", and names the implement skill, changing nothing.

### Documents

- `starters/specs/README.md`, and the same edits in this project's `specs/README.md`: a "Fixes" part under Lifecycle with a small flowchart, the table of when to use a fix, a feature, or `[meta]`, how a fix grows; the status table; the Artifacts table (a Fix column); the `type` values; the command lines for specify, plan, and implement.
- `README.md`: "Is this for me?" describes the light track instead of sending small fixes away, "How it works" mentions it, and the "My commit was blocked" answer no longer names a quick fix as work outside the kit. The "Verify found gaps" answer says that on a fix the implement skill also resumes a declined verification, and that a repeated gap has a third option, becoming a feature; the "Two rounds" entry of `GLOSSARY.md` and the "Fixes" part of both `specs/README.md` files name that option too. (changed in A1) The README's command table says that the specify skill creates a feature or fix spec, and that on a fix the implement skill also approves the spec and turns a verification's gaps into tasks; the glossary's `tasks.md` entry covers both. (changed in A2)
- `GLOSSARY.md`: a Fix entry, and Deviation, Spec, Converged, and Full suite mention it.
- `docs/first-feature.md` says that a fix skips the plan too, and `docs/autonomous-mode.md` that a run does not take fixes yet.
- `docs/product/requirements.md`, "Open questions": already updated with this plan.
- `CONTRIBUTING.md`: the two templates in the `templates/` row.
- `ROADMAP.md`: idea 2 moves to Shipped, and the links to its old heading change.
- `CHANGELOG.md`, Unreleased: the feature, and an `### Upgrading` note: everyone on a project, every runner, and every tool that pins the kit needs this version before the first fix spec is committed, because an older one reports `type: fix` as invalid. No upgrade notice: a project that creates no fix has nothing to do.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | "The type and its templates" |
| R2 | "The type and its templates"; "What to run next" (`context`); "The implement skill" (Reading); D3 |
| R3, R4, R17 | "The specify skill" |
| R5, R6 | "The implement skill" (Modes, Gate, Approval, Finish); D4, D7 |
| R7 | "Deviations, suite, and pull request": unchanged code, proven on a fix |
| R8 | "Growing into a feature" (last paragraph) |
| R9 | "Deviations, suite, and pull request" |
| R10 | "What to run next" |
| R11 | "The implement skill" (Limits) |
| R12 | "Growing into a feature" |
| R13 | "Deviations, suite, and pull request"; "The verify skill" |
| R14 | "The verify skill" (Reviewer); D2 |
| R15 | "The verify skill" (Step 2d); "The implement skill" (Repairs); D5 |
| R16 | "The verify skill" (Two rounds) |
| R18 | "Deviations, suite, and pull request"; "The verify skill" (Step 3) |
| R19 | "Documents" |
| R20 | "The queue" |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | One light type, called `fix` (DEC-28, settles ND-01) | `chore`; both | Work that touches no product behavior has no requirement to cite and stays `[meta]`; confirmed by the owner's approval of the spec |
| D2 | A reviewer on a fix only when its Capability changes table has a line (DEC-29, settles ND-02) | When it touches a Must row; never | Chosen by the owner. Most rows are Must, so the first would review most fixes. The table is on disk, so the rule does not rest on the session's judgment alone |
| D3 | A fix reuses the feature's statuses, `tasks.md`, and claims; it has no `plan.md`, its Deviations live in `tasks.md`, and it can change type in place (DEC-30) | Tasks in `spec.md`; a status or skill of its own; a new spec when it outgrows the track | The owner chose `tasks.md`; every command that reads tasks works unchanged, and traceability survives the change of type |
| D4 | The readiness check of R6 is a step of the implement skill | A new `jsdd ready` command; a rule in `jsdd validate` | The plan and implement skills check markers and status the same way. Nothing unsafe follows from a miss: `jsdd done` refuses a task without a check. `validate` covers frontmatter only (DEC-23); body checks are FR-SPEC-35 |
| D5 | Approved repairs are written into `tasks.md` by the implement skill, from the report | The verify skill writes them | Verify judges and does not fix; the person's start of the implement skill stays the go-ahead for new tasks |
| D6 | A separate `fix-tasks` template | The specify skill adds a Deviations section to `tasks.md`'s template | That template's comments explain plan references and amendments, which a fix lacks |
| D7 | A fix follows the rules of `manual` mode in every mode, and an open run refuses it | Pass its gates by the autopilot rules; refuse a fix whenever the mode is not `manual` | Those rules need a plan review and frozen checks, which a fix lacks, and runs are out of scope. Refusing would block a person who only has another mode set, and the queue sends them here |

## Test strategy

Scenario 23, `tests/scenarios/23-light-track.sh`, drives `jsdd` on fix specs and checks the words of the skills with `says`, as scenario 21 does. "Live" is the walkthrough of T10, recorded in Evidence.

| Acceptance criterion | Verified by |
| --- | --- |
| AC-1 | Scenario 23: new, the refusal, the older types; scenario 19: the type list |
| AC-2 | Scenario 23: the template's headings, a fix from `draft` to `done` with no `plan.md`, `context`'s message; live |
| AC-3 | Scenario 23: the limits in the specify skill; live, with one small and one design-heavy sentence, and an overruled choice |
| AC-4 | Scenario 23: the implement skill's text, its rule for modes included; live, once in `manual` and once with `SDD_MODE=autopilot` |
| AC-5 | Scenario 23: the implement skill's text; live on three broken fixes |
| AC-6 | Scenario 23: claim, a failing check, a passing check |
| AC-7 | Scenario 23: the plan skill's text; live |
| AC-8 | Scenario 23: freeze, a changed check, `--accept` with and without the Deviation |
| AC-9 | Scenario 23: `next` and `next --json` in each state of the table |
| AC-10 | Scenario 23: the implement skill's text; live |
| AC-11 | Scenario 23: a changed type stays valid with its ticks, and `next` names the specify skill while the marker is open, then the plan skill; the text of the three skills; live |
| AC-12 | Scenario 23: `suite --check` and `pr --ready` with no pass, a failed one, a stale one, and a fresh one; the verify skill's text |
| AC-13 | Scenario 23: the verify skill's text; live, one fix of each kind |
| AC-14 | Scenario 23: the text of the verify and implement skills, recording the answers of a resumed report included; `next` on an `approved` fix; live |
| AC-15 | Scenario 23: the specify skill's text; live |
| AC-16 | Scenario 23: the board, `coverage`, `capabilities --check`, and the `Closes` line of `jsdd pr` |
| AC-17 | Scenario 23: the documents say it, and the README no longer sends small fixes away |
| AC-18 | Scenario 23: `auto queue` in both modes, with the reason and its code, and an invalid fix still reported as `invalid_spec` |

## Risks and unknowns

- **Merge with spec 014.** Its branch adds DEC-27, scenario 22, and edits `bin/jsdd`, `starters/specs/README.md`, and `CHANGELOG.md`. This plan starts at DEC-28 and scenario 23. Whichever merges second rebases.
- **An older kit rejects `type: fix`.** Pinned dependents and teammates on an old version see an invalid spec. The Upgrading note says so; the release should be labelled minor.
- **The reviewer rule depends on an honest table.** A fix that changes behavior but leaves the table empty escapes the reviewer. The verify skill compares the code with the row and its entry, and treats a mismatch as a gap; the person also sees the table when approving.
- **Skill text is only pinned, not run, in CI.** The live walkthrough covers what sessions do with it, once.
- **A hint with one step too many.** A fix that was repaired after a verification and later became a feature keeps its approved report, so `next` says "/jsdd:specify, then /jsdd:plan" even once the marker is settled. It ends at the right skill, so this is accepted.
- **CI time.** Scenario 23 lands in the last Windows job by default. If that job becomes the longest, move a scenario to another one.

## Deviations

- T5: writing a fix is a step of its own in the specify skill (3b), not additions to step 3, so the feature's step reads as before. A broken limit the person accepts at that point is recorded in the changelog.
- T6, T7: the implement and verify skills each have a "Fix specs" section before their gate. The verify skill's differences are gathered there rather than spread over steps 1, 2a, and 2d.
- T4: the skip reason is checked in `auto dry-run` and in the `detail` of `auto queue --json`; the plain `auto queue` lists only what it takes.
- T10: `--plugin-dir` alone was not enough. The shell of a live session found the installed 0.13.3 `jsdd` first, so the runs put this branch's `bin/` first on PATH. Making a fix a feature from a repeated gap (option b) was offered live but not taken; that path is covered by scenario 23's text check only.
- A1/G1: once the specify skill has made a spec change that a verification approved, `jsdd next` still says "/jsdd:specify <ID>, then /jsdd:implement <ID>" for the `draft` fix, where R10 names the implement skill alone. `jsdd` does not read whether the change was made; a feature gets the same kind of hint, and it ends at the right skill.
- A1/G4: the ten tasks landed in one commit (0550f67), not one each: they were built before commits were asked for, and they edit the same files.
- A2/G3: T11 and T12 share one commit (3181156) as well, for the same reason as A1/G4.
- T13 and T14 are built together before a commit too, for the same reason.

## Amendments

### A1 · Verify round 1 (2026-12-28)

Source: verify-report.md round 1, approved by JoDi27, 2026-12-28.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Record a Deviation (option a) | Deviations row A1/G1 |
| G2 | Fix the code: on a fix, a repair built in any earlier round makes a gap repeated | T11 |
| G3 | Fix the code: the README's "Verify found gaps" answer is complete for a fix | T12 |
| G4 | Record a Deviation | Deviations row A1/G4 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: record a Deviation | (b) change R10; (c) have `records` look for the "Verify round" changelog line | Chosen by JoDi27. Features behave the same way, and the hint ends at the right skill |
| A1-2 | G2: earlier repairs are read from `tasks.md` | The report's History table; the git history of the report | The report keeps no gaps of older rounds. Repair tasks stay in `tasks.md` under their round's heading, name their AC, and are ticked only when built |
| A1-3 | G2: the new rule holds for a fix only, and for the same problem, not every gap on the same AC or R | Change the rule for features as well; match on the AC or R alone, as step 2d does | R16 is about fixes and "the same gap", and features behave as before (note in tasks.md). A fix often has one R, so matching on it across all rounds would refuse the repairs R15 promises |
| A1-4 | G3: the same omission is corrected in the glossary's "Two rounds" entry and in the workflow guide's "Fixes" part | The README alone | R19 covers all three documents, and correcting one would leave them disagreeing |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P3 The core never names a channel | The new skill sentence names no client; `check-skills.sh` runs in scenario 23 |
| 2 Tests prove acceptance criteria | Each task adds its assertions to scenario 23 first and sees them fail |
| 3 Small, traceable increments | Two tasks, each naming its gap |
| 4 Documents before code | G1 and G4 are Deviations, and the Design is changed before the code |
| 5 Decisions are written down | A1-1 to A1-4; none binds later specs, so none needs a DEC row |
| Architecture checklist | One scenario per workflow: the new assertions join scenario 23 |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-14 | Scenario 23: the verify skill's "Fix specs" text names any earlier round and `tasks.md` as the record. Live, at verification round 2, replacing the round 1 evidence: a fix with a repair built in round 1, whose gap comes back in round 3 and was absent in round 2, is offered the three options and no repair |
| AC-17 | Scenario 23: the README answer, the glossary entry, and both workflow guides name the third option, and the README names the implement skill for a declined fix |

#### Risks

- **The capability entry for FR-SPEC-12.** Closing merges R10 into `docs/product/capabilities/spec.md`. Copied as written it would contradict Deviation A1/G1, so the entry must carry that exception.
- **"The same problem" is a judgment.** The verify skill compares the gap with the repair task's text. The person sees the gap and its options, and can say otherwise.

### A2 · Verify round 2 (2026-12-28)

Source: verify-report.md round 2, approved by JoDi27, 2026-12-28.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code (option a): an invalid fix is `invalid_spec`, also when it is blocked or parked | T13 |
| G2 | Fix the wording: the README's command table and the glossary's `tasks.md` entry cover a fix | T14 |
| G3 | Record a Deviation | Deviations row A2/G3 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A2-1 | G1: fix the code | (b) record a Deviation | Chosen by JoDi27. The Design already says it, and the queue should not name a skill that refuses the spec |
| A2-2 | G1: only a fix is checked for validity before the blocked and parked reasons | Move the validity check first for every type | The Design keeps the order of reasons for other types, and tools read the codes (P4) |
| A2-3 | G2: T14 also covers the README's `/jsdd:implement` row | Leave it as it is | Added by JoDi27 when approving A2: the row leaves out fixes in the same way |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2 Plain Markdown and one script | One more branch in `queue_rows`, bash 3.2 |
| P4 The machine contract is stable | No new reason code: a fix that was reported as `blocked` or `parked` is now `invalid_spec`, and `fix` is not released yet |
| 2 Tests prove acceptance criteria | Each task adds its assertions to scenario 23 first and sees them fail |
| 3 Small, traceable increments | Two tasks, each naming its gap |
| 4 Documents before code | G3 is a Deviation, and the Design is changed before the code |
| 5 Decisions are written down | A2-1 to A2-3; none binds later specs, so none needs a DEC row |
| Architecture checklist | The rule stays in `bin/jsdd`; the new assertions join scenario 23 |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-18 | Scenario 23: an invalid fix is `invalid_spec`, with the reason that names `jsdd validate`, as `draft`, `blocked`, and parked, in both modes; scenario 19: other types keep the order, with `blocked` and parked before `invalid_spec`; scenarios 08 and 09: the rest of the queue is unchanged |
| AC-17 | Scenario 23: the README's `/jsdd:specify` and `/jsdd:implement` rows and the glossary's `tasks.md` entry name a fix |

#### Risks

- **The capability entry for FR-AUTO-08.** `docs/product/capabilities/auto.md` says `invalid_spec` comes after blocked and parked. At the close, the entry must say that an invalid fix is `invalid_spec` before both, and that other types keep the order. R20 as written does not mention this.
