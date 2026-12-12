# 010 · Verify report: Exclusive spec and task claims

**Round:** 1 · **Date:** 2026-12-12 · **Git range:** 3d5314f..HEAD (the `[010]` commits; local `main` is behind `origin/main`; e60fbc1 is a separate `[meta]` fix to the scenario runner)
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-12)
**Planned as:** A1 in plan.md (T7 to T11)

**What passed:**
- Full suite: `jsdd suite 010` passed, 18 of 18 scenarios on e60fbc1 (`suite-result.txt`).
- Lint (`shellcheck -S warning`) is clean, and the hook smoke test passes.
- The races are closed in both modes: the local and remote race steps fail on the code before T2 and T5, and pass now.

**What blocks closing:**
- Two blocking findings:
  - AC-5's test can no longer see a claim without its owner (G1);
  - in remote mode, a spec can get stuck with no way out (G2).
- Smaller code gaps (G3 to G5, G9).
- Plan drift to record (G6).
- A missing Capability changes line (G7).
- An AC-2 round count short of what the spec says (G8).

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 17, "local: … 50 rounds": 25 rounds with the pause, 25 without. Exactly one winner each round; the loser exits 6 or 1; `claims` lists one claim. | |
| AC-2 | pass, rounds short | Scenario 17, "remote: … 20 rounds": one winner each round, both clones list only it. But only 10 rounds race across clones; the other 10 race two worktrees of one clone while a fetcher loops. | G8 |
| AC-3 | pass | `one_winner` checks `held_by_other` (exit 6) and `refused`/`tasks_held_by_others` (exit 1) in every even round of both races. | |
| AC-4 | pass | Scenario 17: the loser claims again after the winner releases, every round, in both modes. | |
| AC-5 | unproven | The step passes, but since T1's Deviation `claim_obj` prints nothing for a claim directory whose `owner` can't be read. A directory with no owner is therefore left out of `claims --json` instead of showing `owner: null`. The reader would no longer catch the old mkdir-then-write bug. | G1 |
| AC-6 | pass | Scenario 17: spec then task, and task then spec, for one session, in local mode. Remote mode is not exercised. | |
| AC-7 | pass | Scenario 17, "an interrupted claim …":<br>- a kill leaves the lock;<br>- `claims` lists it, and so does `locks[]`;<br>- both kinds are refused with `claim_in_progress`, exit 6;<br>- `release --force --json` reports the lock;<br>- both kinds succeed afterwards;<br>- prune drops a done spec's lock. | |
| AC-8 | pass | `run.sh 04 07 16` in T5's and T6's checks; full suite 18 of 18. | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | Local: `spec_lock` in `claim_spec` and `claim_task`. Remote: `claims_snapshot`, `snapshot_valid`, `gen_push`, and `claim_take` with an ID. | G2: a spec can get stuck |
| R2 | delivered | The loser re-checks and takes the existing refusal path. A remote push that loses returns 3, and `claim_retry` checks again. | G9: the message after the last failed release or done shows the wrong error |
| R3 | delivered | Local: the check runs before the take, under the lock, and `claim_cleanup` drops the lock on exit. Remote: the atomic push lands all refs or none. | G3: on Git Bash the lock can be left behind |
| R4 | partial | `claim_place`, `claim_rm`, `cache_put`, and `claims_rebuild` write and remove claims whole. | G5: run markers are still removed with `rm -rf`; G1: the test |
| R5 | delivered | `others_tasks` skips this session's tasks; `claim_task_locked` accepts the session's own spec claim. Tested in local mode only. | |
| R6 | delivered | The lock is placed whole, listed in text and `locks[]`, and cleared by `release [Tn] --force`. A remote atomic push leaves nothing. | G4: snapshot leftovers are never pruned |

## Unrequested behavior

- **Remote contention.** In remote mode every spec or task write now contends on `gen-<ID>`, and can exit 7 after 10 tries. That changes FR-CLAIM-12's recorded behavior ("a push leased on its absence"), and parallel task claims (FR-CLAIM-05). Neither row is in the Capability changes table. The CHANGELOG mentions it. (G7)
- **Prune skips specs.** `claims --prune` keeps a done spec's claims when its snapshot doesn't validate; the next prune tries again. (G6)
- **A local release can fail.** It exits 1 with "could not remove the claim … run again" when the rename keeps failing for 2 s. This follows from the Design's Git Bash retry. (G6)

## Plan drift

- **Snapshot cleanup missing.** Prune doesn't remove `refs/sdd-claims-snap-*` refs or `$CLAIMS.snap.*` directories of dead processes. In remote mode it doesn't clean the shared cache's `.new-*`/`.del-*` either. Design, T4, and Risks say it does. (G4)
- **Run markers.** `run end` still removes them with `rm -rf`; the Design says every removal goes through `claim_rm`. (G5)
- **Unrecorded Deviations** (G6):
  - prune skips a spec that fails validation, instead of fetching again;
  - `JSDD_TEST_CLAIM_PAUSE` doesn't pause in `claims_snapshot`;
  - the lock line reads "(being claimed, or an interrupted claim: …)";
  - `claim_report`/`release_report` read the snapshot, which `claim_store` also updates.

## Tickets

#48 has not changed since `tickets_read` (2026-12-12T15:05:18Z): still open, last updated 2026-11-30, no comments.

## Proposed actions

- **G1** AC-5 can't fail any more: a claim directory without an owner is left out of `claims --json`, not shown with `owner: null`. Options:
  - (a) **Fix the code (recommended):** in `claim_obj`, when `owner` can't be read but the directory still exists, read once more; report `owner: null` if it is still missing, and print nothing only when the claim is gone. Prove it by putting mkdir-pause-write back in `claim_place` once and watching the step fail. · `bin/jsdd` · check: `bash tests/scenarios/run.sh 17` → AC-5 (R4)
  - (b) Fix the test: the reader also scans `$CLAIMS/[0-9]*/` directly for directories without `owner`.
  - Chosen: a (JoDi27)
- **G2** A remote spec gets stuck when a claim ref changes without `gen-<ID>` moving. An older-kit clone or a hand edit can do that. Then `snapshot_valid` fails on every fetch, and every claim, release (even `--force`), and done on that spec exits 7. Prune skips it, and no command clears it. Options:
  - (a) **Fix the code (recommended):** when two fetches in a row show the same generation and the same claim refs and still fail validation, accept the snapshot. A half-visible push lasts microseconds, so a view that holds still across a round trip isn't one, and pushes stay leased on the generation. Add a step that deletes `refs/sdd-claims/001-T1` on the bare remote behind the chain's back, then claims 001. · `bin/jsdd` (`claims_snapshot`) · check: `bash tests/scenarios/run.sh 17` → AC-2 (R1)
  - (b) Document the recovery (delete `gen-<ID>` on the remote) in the CHANGELOG, and move the fix to BACKLOG.md.
  - Chosen: a (JoDi27)
- **G3** Fix the code: `spec_unlock` renames `lock-<ID>` once, without `claim_rm`'s 2 s retry. On Git Bash the rename fails while a waiting claim reads the lock's owner, which leaves the lock and blocks the spec after 10 s. Retry the rename as `claim_rm` does, keeping the nonce warning. · `bin/jsdd` · check: `bash tests/scenarios/run.sh 17` → AC-1 (R1, R3)
- **G4** Fix the code: prune removes `refs/sdd-claims-snap-<pid>/*` and `<cache>.snap.<pid>` of dead processes. In remote mode it also removes `.new-*`/`.del-*` in the shared cache and `<cache>.new-*` beside it. Add a step that plants a snapshot ref and directory for a dead PID, then prunes. · `bin/jsdd` (`prune_claims`), `tests/scenarios/17-exclusive-claims.sh` · check: `bash tests/scenarios/run.sh 17` → AC-7 (R6)
- **G5** Run markers are removed with `rm -rf`. Options:
  - (a) **Fix the code (recommended):** use `claim_rm "$r"` in `run end` (two places). Separately, add a BACKLOG.md item: in remote mode, `run end` seems to delete only the cached marker, never `refs/sdd-claims/run-*` (this predates the spec). · `bin/jsdd` · check: `bash tests/scenarios/run.sh 17 11` → AC-5 (R4)
  - (b) Record a Deviation that run markers are outside R4.
  - Chosen: a (JoDi27)
- **G6** Record Deviations in plan.md for: prune skipping a spec that fails validation (and the next prune retrying); the missing pause in `claims_snapshot`; the lock line's wording; the reports reading the snapshot; a local release failing after 2 s of failed renames.
- **G7** Change the spec: add `FR-CLAIM-12 | modifies | R1` to Capability changes. Every spec or task claim push is also leased on `gen-<ID>`, with exit 7 after 10 tries. Reword the FR-CLAIM-12 row in `docs/product/requirements.md` to match, so claim.md's entry is right when the spec closes.
- **G8** AC-2 races only 10 rounds across clones; the spec says 20. Options:
  - (a) **Fix the test (recommended):** 20 rounds across clones, and keep the 10 worktree rounds as extra. · `tests/scenarios/17-exclusive-claims.sh` · check: `bash tests/scenarios/run.sh 17` → AC-2 (R1)
  - (b) Change AC-2's wording to the 10 + 10 split.
  - Chosen: a (JoDi27)
- **G9** Fix the code: after the last failed push in `claim_mark_done` and `claim_drop`, the message prints the following fetch's (empty) error. Keep the push's error before `claims_snapshot`, as `claim_take` does. · `bin/jsdd` · check: `bash tests/scenarios/run.sh 17 07` → R2

Reviewer notes, not gaps:
- Text readers (`claim_desc`, `others_tasks`) still show a claim released mid-read as "by another session"; JSON was fixed.
- Under heavy local contention, the 10 s lock wait could refuse a live claim with a message that suggests the holder is gone.
- AC-6 and R5 are tested only locally.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-12 | gaps found | approved (JoDi27, 2026-12-12) |
