# 010 · Verify report: Exclusive spec and task claims

**Round:** 3 · **Date:** 2026-12-12 · **Git range:** 3d5314f..HEAD (the `[010]` commits; round 2's fixes are 46506f9..HEAD; local `main` is behind `origin/main`; e60fbc1 and c227de0 are separate `[meta]` fixes to the scenario runner)
**Outcome:** converged
**Decision:** none needed
**Planned as:** round 1's gaps: A1 in plan.md (T7 to T11); round 2's: A2 in plan.md (T12)

- Full suite: `jsdd suite 010` passed, 18 of 18 scenarios on 9228948, which is HEAD (`suite-result.txt`); `jsdd suite 010 --check` passes.
- The fresh-context reviewer found every round-2 gap closed as its chosen option says, every AC passing, every R (R1 to R7) delivered, and no new unrequested behavior or drift. Its one optional wording note (A1 Risks, "in a later command") was applied.

## Round 2 gaps

| Gap | Chosen | Closed by |
| --- | --- | --- |
| G10 | (a) spec change | spec.md R7 and the FR-CLAIM-12 row: only a take exits 7 after 10 tries; a release or done exits 1, as the code and `jsdd.release/1` do |
| G11 | (a) record in plan | A2 Risks: an accepted view holds for the rest of the command |
| G12 | Deviation | Deviations rows "A1/G6, A2/G12" (prune fetches again) and "A2/G12" (unlock warning); Design's prune sentence changed in A2 |
| G13 | fix docs | T12 (9228948): `docs/machine-output.md` says `owner` is null when the claim has no readable owner; scenario 17's doc step checks it |

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 17, local race, 50 rounds | |
| AC-2 | pass | Scenario 17, remote race (20 across clones, 10 between worktrees); the ref-changed-behind-the-chain step | |
| AC-3 | pass | `one_winner` in both races | |
| AC-4 | pass | Both "the loser claims again" steps | |
| AC-5 | pass | Owner steps; the ownerless-directory step; T12's doc check | |
| AC-6 | pass | Scenario 17, both orders, local mode | |
| AC-7 | pass | Interrupted-claim, prune, and remote leftovers steps | |
| AC-8 | pass | Full suite 18 of 18 on HEAD | |
| AC-9 | pass | Scenario 17: the remote's `gen-001` names each take, done, and release | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `spec_lock`; `claims_snapshot`, `gen_push`, `claim_take` | |
| R2 | delivered | Refusal paths in `claim_spec_locked`/`claim_task_locked`; `claim_retry` | |
| R3 | delivered | Check before take under the lock; atomic push; unlock retry | |
| R4 | delivered | `claim_place`, `claim_rm`, `cache_put`, `claims_rebuild`, `claim_obj` | |
| R5 | delivered | `others_tasks`, `claim_task_locked` | |
| R6 | delivered | Lock listed and cleared by `release --force`; remote leftovers pruned | |
| R7 | delivered | A take exits 7 through `claim_retry`; a release or done exits 1 after 10 tries | |

## Unrequested behavior

None.

## Plan drift

None unrecorded.

## Tickets

#48 has not changed since `tickets_read` (2026-12-12T15:05:18Z): still open, last updated 2026-11-30, no comments.

## Round 1 gaps

| Gap | Chosen | Closed by |
| --- | --- | --- |
| G1 | (a) re-read in `claim_obj` | T7 (706afc4): an ownerless directory is listed with `owner: null`; the owner steps fail again on the old claim order |
| G2 | (a) accept a stable view | T8 (175ff01): claim, done, release, and prune work after a ref is deleted behind the chain |
| G3 | fix | T9 (800aea0): `spec_unlock` retries the rename for 2 s (review and the Git Bash CI job) |
| G4 | fix | T10 (f9fcde9): prune removes dead processes' snapshot refs and directories and hidden cache leftovers |
| G5 | (a) `claim_rm` | T9: `run end` removes markers whole; BACKLOG.md "Next" item for remote run-marker refs |
| G6 | Deviations | plan.md Deviations rows A1/G6 (one now out of date: G12) |
| G7 | spec change | spec.md R7 and AC-9; FR-CLAIM-12 in Capability changes; the row reworded (see G10) |
| G8 | (a) 20 rounds across clones | T11 (979d789): rounds 1 to 20 across clones, 21 to 30 between worktrees |
| G9 | fix | T9: the push's error is kept; a pre-receive hook step checks release and done |

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-12 | gaps found | approved (JoDi27, 2026-12-12) |
| 2 | 2026-12-12 | gaps found | approved (JoDi27, 2026-12-12) |
| 3 | 2026-12-12 | converged | none needed |
