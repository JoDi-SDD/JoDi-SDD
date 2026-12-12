---
id: 010
title: "Exclusive spec and task claims"
type: feature
status: done
phase: 2
depends_on: []
refs: ["FR-CLAIM-03", "FR-CLAIM-12", "FR-CLAIM-21"]
tickets: ["#48"]
tickets_read: "2026-12-12T15:05:18Z"
updated: 2026-12-12
---

# 010 · Exclusive spec and task claims

## Problem

The kit's MCP server (jsdd-mcp) lets several clients, or several sessions of one client, claim work through the same `bin/jsdd`. It filed a kit request (#48) because two of today's claim guarantees hold only when claims arrive one at a time:

- **Spec and task claims can both win.** A claim on a whole spec first looks for other sessions' task claims on it, and a task claim first looks for another session's claim on the whole spec; each then takes its own claim in a separate step. When the two run at the same moment, both checks can pass before either claim exists, so one session holds the spec while another holds a task of it. That is the state FR-CLAIM-03 says never happens.
- **A claim can be seen without its owner.** In local mode the claim appears first and its owner is written just after, so a reader in between (`jsdd claims`, another session's claim, the Stop hook) sees a claim nobody owns: it cannot say who holds it, and may count it as someone else's.

The request asks that a spec claim and a task claim on the same spec never both succeed, in local and remote mode, and that a claim's owner be readable as soon as the claim is. It modifies FR-CLAIM-03 and FR-CLAIM-12, and adds FR-CLAIM-21.

## Scope

**In:**

- Spec claims and task claims by different sessions on the same spec exclude each other under concurrency, in local mode (worktrees of one clone) and in remote mode (separate clones).
- A claim is never visible without its owner, in local mode and in remote mode's local cache.
- The race loser gets the same refusal, exit code, and `--json` outcome it would get if the claims had arrived one after the other.
- Race tests for both, in local and remote mode.

**Out:**

- One session holding its own spec claim and task claims together. That stays allowed, as FR-CLAIM-03 allows it today: the exclusion is between different sessions.
- Claims taken offline with `SDD_CLAIMS=local` while the remote is unreachable (FR-CLAIM-13). They are local by design and cannot exclude claims on the remote; their warning stays as it is.
- Races between two task claims or between two spec claims. Those already go through one atomic take per claim (FR-CLAIM-05, FR-CLAIM-12). Their outcome does not change; in remote mode they now also contend on the spec's generation (R7), so they may retry.
- The inconsistent exit codes for "held by another" (BACKLOG "Consistent claim exit codes"). This spec keeps today's codes; aligning them is its own item.

## User scenarios

### S1 · Two sessions race for a spec and one of its tasks

A client wants to claim spec 012 for verification while another session asks for its next task at the same moment, so that exactly one of them goes ahead and the other is told who holds it.

1. Session A runs `jsdd claim 012`; session B runs `jsdd claim 012 next` at the same time.
2. Exactly one succeeds. If A wins, B is refused because the spec is held, naming A (exit 6). If B wins, A is refused because a task is held by another session, naming B and the task (exit 1).
3. `jsdd claims` afterwards shows only the winner's claim.

### S2 · A reader looks while a claim is being taken

The MCP server lists claims while another session is claiming a task, so that every claim it shows has an owner.

1. Session A runs `jsdd claim 012 T3`.
2. At any moment during that, `jsdd claims --json` from another session either does not list `012 T3` or lists it with A as owner.

### S3 · The same race across clones

Two clones in remote mode race a spec claim against a task claim on the same spec, so that the remote decides, as it already does for two claims of the same kind.

1. Clone A runs `jsdd claim 012`; clone B runs `jsdd claim 012 T1` at the same time.
2. Exactly one succeeds, and every later read in either clone shows only the winner's claim.

## Requirements

- **R1** (FR-CLAIM-03) When a session claims a whole spec and another session claims a task of that spec at the same time, the system shall let at most one of the two claims succeed, in local and in remote mode.
- **R2** (FR-CLAIM-03) If a spec claim loses that race, then the system shall refuse it as it refuses a spec claim while another session holds an unfinished task (exit 1, naming the task claims); if a task claim loses it, then the system shall refuse it as it refuses a task claim while another session holds the spec (exit 6, naming the holder); with `--json`, the outcome and reason shall be the ones that refusal reports (FR-CLAIM-20).
- **R3** (FR-CLAIM-03) If a claim attempt is refused, then the system shall leave no claim of the refused session's behind, so the refused session can try again once the winner releases.
- **R4** (FR-CLAIM-21) The system shall make a claim's owner readable from the moment the claim is visible to any reader, in local mode and in remote mode's local cache.
- **R5** (FR-CLAIM-03) While one session holds both a claim on a spec and task claims on it, the system shall keep accepting that session's claims as it does today.
- **R6** (FR-CLAIM-03) If a claim attempt is interrupted part way (its process is killed), then anything it leaves that blocks other claims on the spec shall be listed by `jsdd claims` with its owner, like any other claim, and `jsdd release --force` shall clear it.
- **R7** (FR-CLAIM-12) In remote mode, the system shall push every take, release, and done of a spec or task claim together with the spec's generation ref `refs/sdd-claims/gen-<ID>` in one atomic push, leased on the claim ref and on the generation it last read; when the generation keeps moving and a take has not landed after 10 tries, it shall stop with exit 7 and say to run again, while a release or done that has not landed after 10 tries keeps today's refusal (exit 1, "run again").

## Acceptance criteria

- **AC-1** (R1, R2, S1) Given a spec with free tasks in local mode, when two sessions in two worktrees run `jsdd claim <ID>` and `jsdd claim <ID> next` concurrently, repeated 50 times, then in every round exactly one succeeds, the other exits with the code R2 names, and `jsdd claims` lists only the winner's claim.
- **AC-2** (R1, R2, S3) Given two clones sharing a remote in remote mode, when one runs `jsdd claim <ID>` and the other `jsdd claim <ID> <Tn>` concurrently, repeated 20 times, then in every round exactly one succeeds and both clones then read only the winner's claim.
- **AC-3** (R2) Given either race, when the loser runs with `--json`, then its document reports the outcome and reason the sequential refusal reports (`held_by_other`, or `refused` with `tasks_held_by_others`), with the same exit code.
- **AC-4** (R3) Given a round where a session lost, when the winner releases its claim and the loser claims again, then the loser's claim succeeds.
- **AC-5** (R4, S2) Given a claim being taken repeatedly in local mode, when another process reads the claims in a loop at the same time, then no read ever shows a claim without an owner; the same holds for remote mode's cache while it is rebuilt from a fetch.
- **AC-6** (R5) Given a session that holds a spec claim, when the same session claims a task of that spec, then the claim succeeds as today; and given a session that holds task claims on a spec, when it claims the whole spec, then that succeeds as today.
- **AC-7** (R6) Given a claim attempt killed part way in local mode, when `jsdd claims` runs, then anything it left that blocks claims on the spec is listed with its owner, and after `jsdd release <ID> --force` (with the task, when the leftover is a task claim) both kinds of claim on the spec succeed again.
- **AC-9** (R7) Given remote mode, when a session takes, marks done, and releases task claims on a spec, then after each write the remote's `refs/sdd-claims/gen-<ID>` has moved and its commit names that change, and `jsdd claims` never lists `gen-<ID>` as a claim.
- **AC-8** (R1) The existing claim scenarios (`bash tests/scenarios/run.sh 04 07 16`) still pass.

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-CLAIM-03 | modifies | R1, R2, R3, R5, R6 |
| FR-CLAIM-12 | modifies | R7 |
| FR-CLAIM-21 | adds | R4 |

## Open questions

- Q: Is the paraphrase of #48 right? A: Yes, approved as written (owner, 2026-12-12).
- Q: May an interrupted claim leave something that blocks the other kind of claim until cleared? A: Yes, as a killed session's claim already does today, as long as it shows in `jsdd claims` with an owner and `release --force` clears it; written as R6 and AC-7 (owner, 2026-12-12).
- Q: How many rounds do the race tests run? A: 50 in local mode, 20 in remote mode; written into AC-1 and AC-2 (owner, 2026-12-12).
- Q: Does one session keep holding its own spec claim and task claims together? A: Yes, the exclusion is only between different sessions (R5, Scope Out) (owner, 2026-12-12).

## Changelog

- 2026-12-12 Created from #48.
- 2026-12-12 Clarified: paraphrase approved, R6 and AC-7 for interrupted claims, race rounds set in AC-1 and AC-2, same-session claims stay allowed.
- 2026-12-12 Approved (by JoDi27, by running /jsdd:plan).
- 2026-12-12 Planned: plan.md and tasks.md (6 tasks), after three rounds of plan review.
- 2026-12-12 Plan review round 4: no blocking findings; snapshots for done and prune, which chain is validated, and prune's generation deletion written into the plan and T4/T5.
- 2026-12-12 Implementing (plan approved by JoDi27, by running /jsdd:implement).
- 2026-12-12 Verification round 1 found gaps; spec changes approved (G7), see verify-report.md.
- 2026-12-12 Verify round 1/G7: R7 and AC-9 added for FR-CLAIM-12 (every spec or task claim write moves the spec's generation; exit 7 after 10 tries); FR-CLAIM-12 added to refs and Capability changes, and its row reworded.
- 2026-12-12 Revised spec approved (by JoDi27, by running /jsdd:plan); gaps planned as amendment A1.
- 2026-12-12 Amendment A1 planned (T7 to T11) after plan review; status planned.
- 2026-12-12 Implementing amendment A1 (approved by JoDi27, by running /jsdd:implement).
- 2026-12-12 Verification round 2 found gaps; spec changes approved (G10), see verify-report.md.
- 2026-12-12 Verify round 2/G10: R7 reworded: only a take exits 7 after 10 tries; a release or done keeps its exit 1, as `jsdd.release/1` documents. FR-CLAIM-12 row reworded to match.
- 2026-12-12 Revised spec approved (by JoDi27, by running /jsdd:plan); round 2's gaps planned as amendment A2 (T12).
- 2026-12-12 Implementing amendment A2 (approved by JoDi27, by running /jsdd:implement).
- 2026-12-12 Verified (round 3, converged): every AC passes, R1 to R7 delivered, full suite 18 of 18 on 9228948. Capability changes merged into docs/product/capabilities/claim.md (FR-CLAIM-03, FR-CLAIM-12 modified; FR-CLAIM-21 added). Done.
