# 010 · Verify report: Exclusive spec and task claims

**Round:** 2 · **Date:** 2026-12-12 · **Git range:** 3d5314f..HEAD (the `[010]` commits; round 1's fixes are 7449f4c..HEAD; local `main` is behind `origin/main`; e60fbc1 and c227de0 are separate `[meta]` fixes to the scenario runner)
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-12)
**Planned as:** round 1's gaps: A1 in plan.md (T7 to T11); round 2's: A2 in plan.md (T12)

**What passed:**
- Full suite: `jsdd suite 010` passed, 18 of 18 scenarios on 979d789, which is HEAD (`suite-result.txt`). Lint is clean.
- The fresh-context reviewer found every round-1 gap closed as its chosen option says, every AC passing, and R1 to R6 delivered. It checked AC-5's test against the old claim order in a scratch copy: the test catches it again.

**What is left:**
- Three gaps, all about the documents, not the code:
  - R7 promises exit 7 where release and done keep their documented exit 1 (G10);
  - one effect of G2's fix isn't written down (G11);
  - one Deviation row is out of date (G12).
- G10 and G11 are on Rs whose round-1 fix is built, so by the two-rounds rule they offer only a spec change or dropping the gap.
- G13 is a one-clause doc fix.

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

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 17, local race, 50 rounds (25 with the pause), checked by `one_winner` | |
| AC-2 | pass | Scenario 17, remote race: 20 rounds across clones, 10 between worktrees with a fetcher; and the "ref changed behind the generation's back" step | |
| AC-3 | pass | `one_winner`: `held_by_other`/6 and `refused`/`tasks_held_by_others`/1 in the even rounds of both races | |
| AC-4 | pass | Both "the loser claims again" steps, every round | |
| AC-5 | pass | Both owner steps; the ownerless-directory step; the owner step fails on the old claim order (T7, and the reviewer's scratch copy) | |
| AC-6 | pass | Scenario 17, both orders, local mode | |
| AC-7 | pass | Interrupted-claim and prune steps, and T10's remote leftovers step | |
| AC-8 | pass | `run.sh 04 07 11 16`; full suite 18 of 18 on HEAD | |
| AC-9 | pass | The remote's `gen-001` names the take, the done, and the release; `claims --json` never lists `gen*` | R7's exit-7 clause has no AC (G10) |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | Local: `spec_lock` in `claim_spec`/`claim_task`. Remote: `claims_snapshot`, `gen_push`, `claim_take` | G11 |
| R2 | delivered | Refusal paths in `claim_spec_locked`/`claim_task_locked`; `claim_retry` | |
| R3 | delivered | Check before take under the lock; atomic push; `claim_cleanup`; unlock retry | |
| R4 | delivered | `claim_place`, `claim_rm`, `cache_put`, `claims_rebuild`, run markers, `claim_obj` | |
| R5 | delivered | `others_tasks` skips this session's tasks; `claim_task_locked` accepts this session's spec claim | |
| R6 | delivered | Lock listed in text and `locks[]`, cleared by `release --force`; remote leftovers pruned | |
| R7 | partial | A take exits 7 after 10 tries. A release or done exits 1 after its 10th, as `jsdd.release/1` documents and the plan's Design says | G10 |

## Unrequested behavior

- **Unlock warning.** If `spec_unlock` gives up after 2 s, it warns "could not remove the claim lock …; jsdd release <ID> --force clears it". This follows from G3. (G12 records it.)
- **Prune fetches again.** Prune now re-fetches, up to 10 times, a spec that fails validation. That contradicts the A1/G6 Deviation row. (G12)

## Plan drift

- **Prune.** The A1/G6 row ("prune skips a spec … keeps prune to one fetch") and the Design's "Prune takes one snapshot, and fetches again only after a failed push" no longer match T8. (G12)
- **Accepted specs.** A1 Risks say each later snapshot pays a second fetch. Within one process, though, an accepted spec is never validated again (`ACCEPTED`). (G11)

## Tickets

#48 has not changed since `tickets_read` (2026-12-12T15:05:18Z): still open, last updated 2026-11-30, no comments.

## Proposed actions

- **G10** (repeated: R7 came from G7's built fix). R7 and the FR-CLAIM-12 row say every take, release, and done exits 7 after 10 tries. A release or done keeps today's exit 1, which `docs/machine-output.md` (`jsdd.release/1`) and the plan's Design say it should. Options:
  - (a) **Change the spec (recommended):** R7 says a take exits 7 after 10 tries, and a release or done keeps today's refusal (exit 1, "run again"); reword the FR-CLAIM-12 row to match. Switching release to exit 7 would break `jsdd.release/1`.
  - (b) Drop the gap.
  - Chosen: a (JoDi27)
- **G11** (repeated: R1 and AC-2, the area of G2's built fix). After a spec's stable view is accepted, later snapshots of that spec in the same process skip validation. This only happens after a write outside the chain, and every push stays leased on the generation. Options:
  - (a) **Record it in the plan (recommended):** A1 Risks say acceptance holds for the rest of the process.
  - (b) Drop the gap.
  - Chosen: a (JoDi27)
- **G12** Record a Deviation: replace the A1/G6 prune row with what T8 built. Prune re-fetches a spec that fails validation up to 10 times, accepts a stable view, and otherwise leaves the spec for the next prune. Correct the Design sentence. Add the unlock warning as a Deviation row. · `specs/010-exclusive-spec-and-task-claims/plan.md`
- **G13** Fix the docs: `docs/machine-output.md` describes a claim's `owner` as "the session ID" and never says it can be null. Since G1, it is null for a claim directory with no readable owner. Add that clause. Additive (P4). · check: `bash tests/scenarios/run.sh 17`

Reviewer note, not a gap: prune's sweep doesn't cover a killed process's `<cache>.tmp.<pid>`, `<cache>.old.<pid>`, or `.prune.<pid>`. Nothing reads them.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-12 | gaps found | approved (JoDi27, 2026-12-12) |
| 2 | 2026-12-12 | gaps found | approved (JoDi27, 2026-12-12) |
