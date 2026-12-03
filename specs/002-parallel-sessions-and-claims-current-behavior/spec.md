---
id: 002
title: "Parallel sessions and claims: current behavior"
type: baseline
status: done
phase: 0
depends_on: []
refs: ["PLAN.md: Baseline: Parallel sessions and claims", "FR-CLAIM-01", "FR-CLAIM-02", "FR-CLAIM-03", "FR-CLAIM-04", "FR-CLAIM-05", "FR-CLAIM-06", "FR-CLAIM-07", "FR-CLAIM-08", "FR-CLAIM-09", "FR-CLAIM-10", "FR-CLAIM-11", "FR-CLAIM-12", "FR-CLAIM-13", "FR-CLAIM-14", "FR-CLAIM-15"]
updated: 2026-12-03
---

# 002 · Parallel sessions and claims: current behavior

<!--
A baseline records what an area of an existing product already does, so the requirements it covers count as done
without being built again. It is written by /jsdd:baseline from a survey of the code, confirmed by the user, and
closed by /jsdd:verify once every acceptance criterion's check passes. It describes the code as it is today: a bug
found along the way is a finding (a BACKLOG item or a new spec), never a requirement here.
Progress counts the checkboxes in Acceptance criteria. Each is ticked only by `jsdd done 002 AC-n`, which runs its check.
-->

## Area

Parallel sessions and claims: how sessions, worktrees, and clones take, hold, release, and prune claims on specs and tasks, how a session is identified, local and remote claim storage, and the end-of-session check for claims left open.

Code: the claim commands in `bin/jsdd` (`claim`, `release`, `claims`, `claims --prune`, session identity, local and remote storage) and `hooks/stop-claims.sh`.

Prompted by PLAN.md Phase 0 "Baseline: Parallel sessions and claims", ahead of FR-SPEC-25: during `/jsdd:implement` the coordinating session claims tasks and hands them to fresh contexts, which raises who owns a claim taken for a subagent.

## Current behavior

- **R1** (FR-CLAIM-01) The system shall identify a session by `$JSDD_SESSION_ID`, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`, and shall count a claim as this session's only when its owner equals that ID exactly. (`bin/jsdd ME, mine`)
- **R2** (FR-CLAIM-02) When `jsdd claim <ID>` runs, the system shall claim the whole spec for this session; when another session holds it, it shall refuse and name the holder, and when this session holds it, it shall say "already claimed by you". (`bin/jsdd claim_spec`)
- **R3** (FR-CLAIM-03) While another session holds an unfinished task claim on a spec, the system shall refuse a claim on the whole spec (exit 1); while another session holds the whole spec, it shall refuse a task claim (exit 6). (`bin/jsdd claim_spec, claim_task`)
- **R4** (FR-CLAIM-04) When `jsdd claim <ID> next` runs and this session holds an unfinished task on the spec, the system shall return that task instead of a new one. (`bin/jsdd claim_task`)
- **R5** (FR-CLAIM-05) When several sessions claim tasks, the system shall never give a task one session holds to another, so parallel `[P]` tasks go to separate sessions and a session finds no free task once all are taken, across worktrees too. (`bin/jsdd claim_task, claim_take`)
- **R6** (FR-CLAIM-06) When `jsdd claim <ID> <Tn>` names a task that can start now, the system shall grant it even if this session already holds another open task, so one session can hold several task claims within a run of `[P]` tasks; a task that waits on a held one is refused. (`bin/jsdd claim_task`)
- **R7** (FR-CLAIM-07) When `jsdd done <ID> <Tn>` ticks a task, the system shall mark this session's task claim done instead of deleting it, and `jsdd claims` shall show it as "done by <owner>". (`bin/jsdd cmd_done, claim_mark_done`)
- **R8** (FR-CLAIM-08) A done task claim shall record the branch it was done on, and a later task claim from a checkout without that tick shall name the branch to merge or rebase onto. (`bin/jsdd claim_mark_done, note_unmerged`)
- **R9** (FR-CLAIM-09) When `jsdd release <ID> [Tn]` runs, the system shall delete this session's claim, and shall refuse to release another session's claim without `--force`. (`bin/jsdd cmd_release, claim_drop`)
- **R10** (FR-CLAIM-10) When `jsdd claims --mine` runs, the system shall print only the spec and task claims this session holds that are not done, never ID reservations or run markers; the Stop hook runs it for the stopping session and only warns, never blocks. (`bin/jsdd cmd_claims; hooks/stop-claims.sh`)
- **R11** (FR-CLAIM-11) The system shall keep local claims as directories in `$GIT_COMMON/sdd-claims`, shared by every worktree of one clone, or in `specs/.claims` without git. (`bin/jsdd LOCAL_CLAIMS`)
- **R12** (FR-CLAIM-12) In remote mode, the system shall store each claim as a ref `refs/sdd-claims/<name>` on the remote, taken with a push leased on its absence, so exactly one clone wins a race. (`bin/jsdd claim_take, remote_push, claims_sync`)
- **R13** (FR-CLAIM-13) While the remote is unreachable, the system shall refuse writes (claim, release, done, new, prune, `auto run`), serve reads from the last fetch and say so, and with `SDD_CLAIMS=local` claim offline and warn about those claims on later reads. (`bin/jsdd claims_sync, local_leftovers`)
- **R14** (FR-CLAIM-14) When `jsdd claims --prune` runs, the system shall drop claims on done or dropped specs, done task claims whose task is ticked, and ID reservations whose spec is on main (in this checkout, or on the remote's main in remote mode), and keep open claims on open specs and claims whose spec it cannot see. (`bin/jsdd prune_claims`)
- **R15** (FR-CLAIM-15) The system shall mark claims older than `SDD_STALE_HOURS` (default 8) as "(stale)" in listings and free none of them by itself. (`bin/jsdd stale, claim_desc`)

## Acceptance criteria

- [x] **AC-1** Given two sessions with different session IDs, when one holds a claim, then the other is refused it · check: `bash tests/scenarios/run.sh 02 04` → R1
- [x] **AC-2** Given a spec claimed by one session, when another claims it, then it is refused with the holder named, and the holder sees it as its own · check: `bash tests/scenarios/run.sh 04 07` → R2
- [x] **AC-3** Given a task held by one session and a spec held by another, when the other kind of claim is tried, then each is refused · check: manual: read `claim_spec` (others_tasks) and `claim_task` (spec held) in `bin/jsdd`; no scenario covers it → R3 · checked: Claude read bin/jsdd: claim_spec (l.855-867) exits 1 when others_tasks lists another session's unfinished task claim; claim_task (l.869-873) exits 6 when another session holds the whole spec (2026-12-03)
- [x] **AC-4** Given a session holding T1, when it runs `claim <ID> next` again, then it gets T1 · check: `bash tests/scenarios/run.sh 02` → R4
- [x] **AC-5** Given parallel `[P]` tasks, when sessions in one or several worktrees claim next, then each gets a different task and a third finds none · check: `bash tests/scenarios/run.sh 02 10 04` → R5
- [x] **AC-6** Given a session holding an open `[P]` task, when it claims another task of the same `[P]` run by ID, then both claims are its own, and a task that waits on them is refused · check: manual: read `claim_task` and `task_gates` in `bin/jsdd`; no scenario covers it → R6 · checked: Claude read bin/jsdd claim_task (l.896-914) and task_gates (l.797-807): an explicit Tn is granted when its gate is free, with no check for other tasks this session holds; within a [P] run the gate excludes the held task, and a later task's gate lists it, so it is refused (exit 1, waits on) (2026-12-03)
- [x] **AC-7** Given a claimed task with a passing check, when `done` runs, then `jsdd claims` shows the task done by its owner · check: `bash tests/scenarios/run.sh 02` → R7
- [x] **AC-8** Given a task done on another branch in remote mode, when a checkout without the tick claims next, then it is told which branch to merge (local mode and explicit claims are untested) · check: `bash tests/scenarios/run.sh 07` → R8
- [x] **AC-9** Given a claim, when its owner releases it, then it is gone, and when another session releases it, then it is refused (remote mode) · check: `bash tests/scenarios/run.sh 04 07` → R9
- [x] **AC-10** Given claims held by several sessions and a run marker, when `claims --mine` runs, then each session sees only its open claims and no run marker · check: `bash tests/scenarios/run.sh 07 06` → R10
- [x] **AC-11** Given a claim taken in the main checkout, when a worktree lists or claims, then it sees that claim · check: `bash tests/scenarios/run.sh 04` → R11
- [x] **AC-12** Given several clones in remote mode, when they race for a claim, then exactly one wins each round, and a plain clone fetches no claim refs · check: `bash tests/scenarios/run.sh 07` → R12
- [x] **AC-13** Given an unreachable remote, when a write and a read run, then the write fails, the read says it uses the last fetch, and `SDD_CLAIMS=local` claims offline with a later warning · check: `bash tests/scenarios/run.sh 07` → R13
- [x] **AC-14** Given done task claims on a spec that closes, when `claims --prune` runs, then they are dropped (locally, and in remote mode only once the tick reaches main) · check: `bash tests/scenarios/run.sh 02 07` → R14
- [x] **AC-15** Given a claim older than `SDD_STALE_HOURS`, when claims are listed, then it is marked stale and still held · check: manual: read `stale` and `claim_desc` in `bin/jsdd`; no scenario covers it → R15 · checked: Claude read bin/jsdd: STALE_HOURS defaults to 8 (l.154); stale() (l.750) compares the claim's since; claim_desc prints (stale) (l.768); nothing else uses stale(), so no claim is freed by age (2026-12-03)

## Findings

### Questions for the owner

- **Q1 Several task claims in one session (R6).** Holding several task claims is allowed today, within a run of `[P]` tasks, but untested, and a coordinator handing out parallel `[P]` tasks needs it. Owner: intended. R6 kept; the missing scenario step went to BACKLOG.md "Next".
- **Q2 `claim next` resumes the held task (R4).** This protects single-session `/jsdd:implement`, but a coordinator calling `next` gets its held task back, never a new one. Owner: intended; a coordinator claims extra tasks by ID. Went to: BACKLOG.md ND-03.
- **Q3 The Stop hook only warns, and only on `Stop` (R10).** It is not registered on `SubagentStop`, so a subagent that ends with a claim open is not warned. Owner: intended; the coordinator owns the claims and is warned when it stops. Went to: BACKLOG.md ND-03.
- **Q4 Exit codes differ by refusal.** Another owner's claim exits 6, a spec claim refused for others' task claims exits 1, and a refused release exits 1. Owner: record today's codes (R3). Went to: BACKLOG.md "Next" (consistent exit codes).

### For the FR-SPEC-25 plan (ND-03)

- Who owns a claim taken for a subagent, and whether subagents see the parent's `CLAUDE_CODE_SESSION_ID`, is unknown: nothing in `bin/jsdd` or the hook can tell a subagent from its parent. Suggested: the coordinator owns every claim and runs `done` and `release` itself, and subagent prompts carry no claim commands. Went to: BACKLOG.md ND-03.

### Other findings

- **Hook vs. `JSDD_SESSION_ID`.** `hooks/stop-claims.sh` sets `CLAUDE_CODE_SESSION_ID` from the hook input, but an inherited `JSDD_SESSION_ID` wins in `ME`, so in cloud and `auto run` sessions the hook reports that ID's claims. Went to: BACKLOG.md "Next".
- **`done` offline.** `done` syncs before running its check, so with the remote unreachable it fails before ticking; the "already ticked; marked its claim done" recovery path is untested. Went to: BACKLOG.md "Next".
- **Releasing a done claim early.** `release` also removes done task claims; doing so before the tick is merged makes the task look free to worktrees that have not seen the tick. Went to: BACKLOG.md "Next".
- **Claiming a spec only on another branch.** `claim` resolves the spec folder in this checkout, so a spec that exists only on another worktree's branch cannot be claimed here, though its ID is reserved. Went to: BACKLOG.md "Next".
- **Abandoned claims never expire.** Prune keeps an open claim until its spec is done or dropped; "stale" only labels it. Went to: BACKLOG.md "Next".
- **Untested:** the "already claimed by you" reply; `--mine` leaving out ID reservations; offline release, done, new, and prune; the branch note in local mode and on explicit claims; the owner in `done by` (02 matches only a shared prefix); the `JSDD_SESSION_ID` and `user@host` identities; R3 both ways; R6; local refusal of another's release and `release --force`; the hook's warning; the no-git `specs/.claims` path; dropping an open claim on a done spec; staleness; the exit codes. Went to: BACKLOG.md "Next".

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `run.sh 02 04`: 2 ok |
| AC-2 | pass | `run.sh 04 07`: 2 ok |
| AC-3 | pass | Manual, Claude: `claim_spec` exits 1 on others' open task claims; `claim_task` exits 6 when another holds the spec |
| AC-4 | pass | `run.sh 02`: 1 ok |
| AC-5 | pass | `run.sh 02 10 04`: 3 ok |
| AC-6 | pass | Manual, Claude: `claim_task` grants a free-gated Tn with no check for other held tasks; `task_gates` refuses a task waiting on a held one |
| AC-7 | pass | `run.sh 02`: 1 ok |
| AC-8 | pass | `run.sh 07`: 1 ok |
| AC-9 | pass | `run.sh 04 07`: 2 ok |
| AC-10 | pass | `run.sh 07 06`: 2 ok |
| AC-11 | pass | `run.sh 04`: 1 ok |
| AC-12 | pass | `run.sh 07`: 1 ok |
| AC-13 | pass | `run.sh 07`: 1 ok |
| AC-14 | pass | `run.sh 02 07`: 2 ok |
| AC-15 | pass | Manual, Claude: `stale` and `claim_desc` label claims over `SDD_STALE_HOURS`; nothing frees them by age |

## Changelog

- 2026-12-03 Created.
- 2026-12-03 Current behavior confirmed by the owner (15 rows, FR-CLAIM-01 to 15); Q1 to Q4 answered as suggested. Ready for `/jsdd:verify 002`.
- 2026-12-03 Verify review: R6 narrowed to tasks that can start now (one `[P]` run); R8, R13, R14 widened to what the code does (and rows FR-CLAIM-06, 08, 13, 14); test gaps added to BACKLOG. All 15 criteria pass.
- 2026-12-03 Closed: verified, rows FR-CLAIM-01 to 15 merged into `docs/product/capabilities/claim.md`.
