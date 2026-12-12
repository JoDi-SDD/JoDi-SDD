# 010 · Tasks: Exclusive spec and task claims

## Tasks

- [x] **T1** Write and remove claim entries whole → AC-5
  - files: `bin/jsdd` (`claim_take` local branch: clear a leftover `.new-<name>.$$`, build, move, check the nonce, retry up to 3 times when the entry vanished; new `claim_rm` that renames aside then deletes; `claim_drop` and `claim_store` use it, and `claim_store` builds then moves; `claims_rebuild` moves the old cache aside first; the `JSDD_TEST_CLAIM_PAUSE` seam between building and moving), `tests/scenarios/17-exclusive-claims.sh` (new: setup with one planned spec, two tasks, two worktrees, and a bare remote with two clones, the second with a worktree of its own; step "no claim is ever read without its owner", local and remote)
  - check: `bash tests/scenarios/run.sh 17 04 07`
  - Write the step first, and watch it fail against today's code with the pause put between `mkdir` and the owner write. Add the seam there first, then move it with the fix.

- [x] **T2** Lock a spec's check and take in local mode → AC-1, AC-3, AC-4, AC-6
  - files: `bin/jsdd` (new `spec_lock` and `spec_unlock` with the rename-aside nonce check, and `claim_cleanup` as the single EXIT trap; `claim_spec` and `claim_task`, the `next` loop included, take and drop the lock on every path; the pause between check and take), `tests/scenarios/17-exclusive-claims.sh` (steps "local: a spec claim and a task claim race, one winner in each of 50 rounds", "the loser claims again once the winner releases", "one session holds its spec claim and its task claims together")
  - check: `bash tests/scenarios/run.sh 17 04 10 16`
  - Write the race step first, and watch it fail with the pause. In half the rounds the loser runs with `--json`; compare its outcome and reason with a sequential refusal.

- [x] **T3** Report, list, and clear a leftover lock → AC-7
  - files: `bin/jsdd`:
    - the lock timeout: refusal text, `claim_report refused claim_in_progress`, exit 6, and the `JSDD_TEST_LOCK_WAIT` override of the 10 s wait;
    - `list_claims` prints `lock-*` as "locked", and `cmd_claims --json` adds `locks[]`;
    - `cmd_release --force`, with or without a task, removes `lock-<ID>`; `release_report` gets the `lock` field;
    - `prune_claims` drops `lock-<ID>` and `gen-<ID>` with a done or dropped spec, plus `.new-*` and `.del-*` entries whose PID is gone.
  - files: `tests/scenarios/17-exclusive-claims.sh` (step "an interrupted claim leaves a lock with an owner that release --force clears", with the kill in text mode and a prune line)
  - check: `bash tests/scenarios/run.sh 17 04 07 16`

- [x] **T4** Claim and release in remote mode from a validated private snapshot → AC-8
  - files: `bin/jsdd` (new `claims_snapshot`: one fetch into `refs/sdd-claims-remote/*`, `refs/sdd-claims-snap-$$/*`, and the main branch; rebuilds of the shared cache and `$CLAIMS.snap.$$`; the stamp; validation against the generation chain over its last 10 links, re-fetching up to 10 times, and accepting a spec with no generation yet; cleaned up by `claim_cleanup`, and by `prune_claims` for snapshot refs and directories whose PID is gone; `claims_rebuild` takes the ref prefix and target directory as arguments; `main`'s dispatcher runs `claims_snapshot` instead of `claims_sync write` for `claim` and `release`, keeping today's unreachable-remote message; `SHARED_CLAIMS` for the shared cache, which `claim_store`, `claim_report`, and `release_report` use), `tests/scenarios/17-exclusive-claims.sh` (step "remote: a claim decides from its own snapshot while another worktree re-fetches"; the JSON `claim` of a remote win has its owner and `since`)
  - check: `bash tests/scenarios/run.sh 17 07 09 16`
  - No behavior changes yet: no generation is pushed, so validation always passes. Scenario 07 and 16 pin that.

- [x] **T5** Push every spec and task claim write with the spec's generation → AC-2, AC-3, AC-4, AC-6
  - files: `bin/jsdd` (`claim_commit` takes a parent (`commit-tree -p`), and `gen-<ID>` commits carry the `change=` line with the previous generation as parent; `main`'s dispatcher runs `claims_snapshot` for `done` and `claims --prune` too, and prune takes one snapshot and validates each spec it touches; prune's `gen-<ID>` deletion is leased on the snapshot's generation and skipped after a failed drop on that spec; `claim_take <name> <ID>`, `claim_drop <name> <ID>`, and `claim_mark_done <name> <ID>`: an `--atomic` push of the claim ref and `gen-<ID>` (last), leased on the claim and on the snapshot's generation; a take returns 3 when the generation moved, and `claim_spec` and `claim_task` retry on 3 up to 10 times, then exit 7; release, done, and prune drops retry up to 10 times, then keep today's messages and exit codes; `claim_store` for `gen-<ID>`), `tests/scenarios/17-exclusive-claims.sh` (step "remote: a spec claim and a task claim race, one winner in each of 20 rounds", across clones and between worktrees of one clone while a third process re-fetches; its "claims again" step; step "remote: claim, done, claim next, and claim the spec work after a done": no exit 7; `gen-001` never listed in `claims` or `claims --json`; a release and a done each move `gen-001`, and its commit names the change)
  - check: `bash tests/scenarios/run.sh 17 07 08 09 16`
  - Write the race step first, and watch it fail with the pause. If this task runs past half a day, split the done and prune paths, with the "claim, done, claim next" step, into a task of their own.

- [x] **T6** Document the lock, the generation ref, and the new fields → AC-7, AC-8
  - files:
    - `docs/machine-output.md`: the `jsdd.claim/1` reason `claim_in_progress` (exit 6), `jsdd.claims/1` `locks[]`, `jsdd.release/1` `lock`, and `refs/sdd-claims/gen-<ID>` with the atomic push, next to the remote claims description;
    - `bin/jsdd`: the layout comment above `remote_mode`, covering `lock-<ID>`, `gen-<ID>`, `.new-*`, `.del-*`, and the snapshot;
    - `CHANGELOG.md` (Unreleased): the fix for #48; that every clone sharing remote claims should upgrade together; and that heavy parallel claiming on one spec can now exit 7 after 10 retries;
    - `specs/constitution.md`: Project specifics, 17 scenarios;
    - `tests/scenarios/17-exclusive-claims.sh`: step "the new reason, fields, and refs are documented", which greps `docs/machine-output.md` for `claim_in_progress`, `locks[]`, and `gen-<ID>`.
  - check: `bash tests/scenarios/run.sh 17 04 07 16`
  - Before `/jsdd:verify`, run the lint CI runs: `shellcheck -S warning bin/jsdd hooks/*.sh .github/scripts/*.sh tests/scenarios/*.sh`.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 17`, step "local: a spec claim and a task claim race, one winner in each of 50 rounds" (two worktrees, `claim 001` against `claim 001 next`, 25 rounds with `JSDD_TEST_CLAIM_PAUSE=0.2` and 25 without): exactly one exit 0 each round, the loser exit 6 (task) or 1 (spec), `jsdd claims` lists one claim. The same step failed on round 1 before T2 (both won). |
| AC-2 | pass | scenario 17, step "remote: a spec claim and a task claim race, one winner in each of 20 rounds": 10 rounds across two clones, 10 between two worktrees of one clone while a third process re-fetches; one winner each round, a fresh `claims` in both clones lists one claim, `gen-001` never listed. Failed on round 1 before T5 (both won). |
| AC-3 | pass | scenario 17, both race steps: in even rounds the loser ran with `--json` and reported `held_by_other` (exit 6) or `refused`/`tasks_held_by_others` (exit 1), checked by `one_winner`. |
| AC-4 | pass | scenario 17, steps "the loser claims again once the winner releases" (local and remote), every round: after the winner's release the loser's claim succeeds. |
| AC-5 | unproven | The steps pass, but since T1's Deviation `claim_obj` leaves a claim directory without an owner out of `claims --json`, so the reader can no longer catch a claim visible without its owner (verify round 1, G1). |
| AC-6 | pass | scenario 17, step "one session holds its spec claim and its task claims together": spec then task, and task then spec, both succeed for one session. |
| AC-7 | pass | scenario 17, step "an interrupted claim leaves a lock with an owner that release --force clears": SIGKILL while holding the lock; `claims` lists `001 locked by s1`, `claims --json` has it in `locks[]`; spec and task claims refused with `claim_in_progress`, exit 6, naming `jsdd release 001 --force`; `release 001 --force --json` reports `released` with the lock and `claim` null; both kinds then succeed; `release 001 T1 --force` clears it too; prune drops a done spec's lock. |
| AC-8 | pass | `bash tests/scenarios/run.sh 04 07 16` inside T5's and T6's checks, and the full suite: `jsdd suite 010`, 18 of 18 scenarios, commit e60fbc1 (`suite-result.txt`). |
