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
| FR-SPEC-03 | A spec's status is one of draft, approved, planned, in-progress, done, blocked, dropped; the skills set it at the steps that say so, and `jsdd` warns on an unknown status. | code: `bin/jsdd` `STATUSES`, `skills/{plan,implement,verify}/` | M |
| FR-SPEC-04 | A task is a `- [ ] **Tn**` line in tasks.md (outside HTML comments), with an optional indented body and an optional `[P]` after its ID. | code: `bin/jsdd` `task_rows` | M |
| FR-SPEC-05 | A task can start once every earlier task is done, except within a run of consecutive `[P]` tasks; `jsdd claim <ID> next` hands out the first free task, or the one the session already holds. | code: `bin/jsdd` `task_gates`, `pick_task` | M |
| FR-SPEC-06 | `jsdd done <ID> <Tn>` needs the session's claim on the task, runs its one check from the repository root, and ticks the task only when the check exits 0; a failing check, a ticked task, or a task with two checks is refused. | code: `bin/jsdd` `cmd_done`, `task_check` | M |
| FR-SPEC-07 | A `check: manual:` task is ticked only with `--manual "<note>"`, and the note is kept with the task. | code: `bin/jsdd` `cmd_done` | M |
| FR-SPEC-08 | After `jsdd freeze`, `done` refuses a task whose check differs from `checks.lock`; `freeze --accept Tn` needs a Deviation in plan.md naming the task. | code: `bin/jsdd` `cmd_freeze`, `cmd_done` | S |
| FR-SPEC-09 | `jsdd done <ID> AC-n` ticks a baseline's acceptance criterion in spec.md only when its check passes, with the claim on the spec. | code: `bin/jsdd` `cmd_done` | M |
| FR-SPEC-10 | `jsdd status` shows one row per spec (type, status, phase, progress, open questions, depends on, title), counts specs by status, and shows "ready to verify" when every task of a planned or in-progress spec is ticked. | code: `bin/jsdd` `records`, `spec_facts`, `board` | M |
| FR-SPEC-11 | `jsdd status --write` saves the board and the coverage summary to `specs/STATUS.md`, without Next up, claims, or the mode. | code: `bin/jsdd` `cmd_status` | S |
| FR-SPEC-12 | `jsdd next` lists ready specs (in-progress, planned, approved, draft) with the command to run; a spec whose `depends_on` are not all done is listed as waiting, a parked spec is listed under "Waiting for you", and a blocked spec as blocked. | code: `bin/jsdd` `next_rows` | M |
| FR-SPEC-13 | After a verification, `jsdd next` follows the report's Decision, and an amendment's new task takes away "ready to verify". | code: `bin/jsdd` `records`, `next_rows` | S |
| FR-SPEC-14 | `jsdd coverage` counts a requirement row as covered when a spec's `refs` name it, and as done when every covering spec that is not dropped is done, with totals per priority. | code: `bin/jsdd` `spec_refs`, `coverage_rows` | M |
| FR-SPEC-15 | `jsdd suite <ID>` runs the full test command and records the result; a feature is not ready for review without a clean, committed pass on unchanged code. | code: `bin/jsdd` `cmd_suite`, `pr_ready` | M |
| FR-SPEC-16 | `jsdd status --json` and `jsdd next --json` print the board and next as `jsdd.status/1` and `jsdd.next/1` documents. | code: `bin/jsdd` `status_json`, `next_json` | S |
| FR-SPEC-17 | `/jsdd:implement` works through the tasks in one session: claim the next task, do it, run `jsdd done`, commit when asked, and take the next. | code: `skills/implement/SKILL.md` | M |
| FR-SPEC-18 | `/jsdd:verify` on a feature runs the `sdd-reviewer` in a fresh context beside its own checks, fills the Evidence table, runs `jsdd suite`, and writes `verify-report.md` with an outcome and a decision. | code: `skills/verify/SKILL.md`, `agents/sdd-reviewer.md` | M |
| FR-SPEC-20 | `jsdd new fix <title>` creates a short spec for a small change, with no separate `plan.md` (type name per ND-01). | ROADMAP idea 2 | M |
| FR-SPEC-21 | Each task of a fix spec carries a check, and `jsdd done` ticks it only when that check passes. | ROADMAP idea 2 | M |
| FR-SPEC-22 | `/jsdd:verify` on a fix spec runs its checks and the full suite without a full reviewer pass (review depth per ND-02). | ROADMAP idea 2 | M |
| FR-SPEC-23 | A fix spec cites requirements, and counts in `jsdd coverage` and on the board like any other spec. | ROADMAP idea 2 | M |
| FR-SPEC-24 | `/jsdd:implement` hands each task to a fresh context, given the spec, the task's plan excerpt, and its acceptance criteria (unit per ND-03, wording per ND-04). | ROADMAP idea 3 | M |
| FR-SPEC-25 | During `/jsdd:implement`, the coordinating session claims tasks, hands them out, and runs `jsdd done`; it does not edit code itself. | ROADMAP idea 3 | M |

### 1.2 Parallel sessions and claims (FR-CLAIM)

`bin/jsdd` claim commands, `hooks/stop-claims.sh`. Touched by FR-SPEC-25 (who owns a claim taken for a subagent). Baseline: spec 002 (rows 01 to 15).

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-CLAIM-01 | The system shall identify a session by `$JSDD_SESSION_ID`, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`, and shall count a claim as this session's only when its owner equals that ID exactly. | code: `bin/jsdd ME, mine` | M |
| FR-CLAIM-02 | When `jsdd claim <ID>` runs, the system shall claim the whole spec for this session; when another session holds it, it shall refuse and name the holder, and when this session holds it, it shall say "already claimed by you". | code: `bin/jsdd claim_spec` | M |
| FR-CLAIM-03 | While another session holds an unfinished task claim on a spec, the system shall refuse a claim on the whole spec (exit 1); while another session holds the whole spec, it shall refuse a task claim (exit 6). | code: `bin/jsdd claim_spec, claim_task` | S |
| FR-CLAIM-04 | When `jsdd claim <ID> next` runs and this session holds an unfinished task on the spec, the system shall return that task instead of a new one. | code: `bin/jsdd claim_task` | M |
| FR-CLAIM-05 | When several sessions claim tasks, the system shall never give a task one session holds to another, so parallel `[P]` tasks go to separate sessions and a session finds no free task once all are taken, across worktrees too. | code: `bin/jsdd claim_task, claim_take` | M |
| FR-CLAIM-06 | When `jsdd claim <ID> <Tn>` names a task that can start now, the system shall grant it even if this session already holds another open task, so one session can hold several task claims within a run of `[P]` tasks; a task that waits on a held one is refused. | code: `bin/jsdd claim_task` | M |
| FR-CLAIM-07 | When `jsdd done <ID> <Tn>` ticks a task, the system shall mark this session's task claim done instead of deleting it, and `jsdd claims` shall show it as "done by <owner>". | code: `bin/jsdd cmd_done, claim_mark_done` | M |
| FR-CLAIM-08 | A done task claim shall record the branch it was done on, and a later task claim from a checkout without that tick shall name the branch to merge or rebase onto. | code: `bin/jsdd claim_mark_done, note_unmerged` | S |
| FR-CLAIM-09 | When `jsdd release <ID> [Tn]` runs, the system shall delete this session's claim, and shall refuse to release another session's claim without `--force`. | code: `bin/jsdd cmd_release, claim_drop` | M |
| FR-CLAIM-10 | When `jsdd claims --mine` runs, the system shall print only the spec and task claims this session holds that are not done, never ID reservations or run markers; the Stop hook runs it for the stopping session and only warns, never blocks. | code: `bin/jsdd cmd_claims; hooks/stop-claims.sh` | S |
| FR-CLAIM-11 | The system shall keep local claims as directories in `$GIT_COMMON/sdd-claims`, shared by every worktree of one clone, or in `specs/.claims` without git. | code: `bin/jsdd LOCAL_CLAIMS` | M |
| FR-CLAIM-12 | In remote mode, the system shall store each claim as a ref `refs/sdd-claims/<name>` on the remote, taken with a push leased on its absence, so exactly one clone wins a race. | code: `bin/jsdd claim_take, remote_push, claims_sync` | M |
| FR-CLAIM-13 | While the remote is unreachable, the system shall refuse writes (claim, release, done, new, prune, `auto run`), serve reads from the last fetch and say so, and with `SDD_CLAIMS=local` claim offline and warn about those claims on later reads. | code: `bin/jsdd claims_sync, local_leftovers` | S |
| FR-CLAIM-14 | When `jsdd claims --prune` runs, the system shall drop claims on done or dropped specs, done task claims whose task is ticked, and ID reservations whose spec is on main (in this checkout, or on the remote's main in remote mode), and keep open claims on open specs and claims whose spec it cannot see. | code: `bin/jsdd prune_claims` | S |
| FR-CLAIM-15 | The system shall mark claims older than `SDD_STALE_HOURS` (default 8) as "(stale)" in listings and free none of them by itself. | code: `bin/jsdd stale, claim_desc` | C |

### 1.3 Modes and unattended work (FR-AUTO)

`skills/auto/`, `agents/sdd-product.md`, modes, gates, charter, and runs in `bin/jsdd`. Touched because autopilot and autonomous runs drive `/jsdd:implement` and will meet fix specs. Baseline pending; no new rows yet.

### 1.4 Session guardrails (FR-HOOK)

`hooks/{session-start,post-edit-status,pre-commit-message}.sh`. Touched because the commit-message check must accept commits for fix specs. Baseline pending; no new rows yet.

### Areas the milestone does not touch

Project setup and docs folder (FR-INIT), existing code and research (FR-BASE), and the machine and cloud interface (FR-MACH) have no rows. Each gets a baseline when work first touches it.

## 2. Non-functional requirements

None recorded yet. Product-wide qualities are the product articles in `specs/constitution.md`.

## 3. Open questions

See `docs/product/decisions.md` "Still open" (ND-01 to ND-04).
