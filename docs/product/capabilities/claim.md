# Parallel sessions and claims (FR-CLAIM)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-CLAIM-01 · The system shall identify a session by `$JSDD_SESSION_ID`, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`, and shall count a claim as this session's only when its owner equals that ID exactly.

Last changed: 002 (2026-12-03)

- The system shall identify a session by `$JSDD_SESSION_ID`, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`, and shall count a claim as this session's only when its owner equals that ID exactly. (`bin/jsdd ME, mine`)

**Proven by:** AC-1: `bash tests/scenarios/run.sh 02 04`

## FR-CLAIM-02 · When `jsdd claim <ID>` runs, the system shall claim the whole spec for this session; when another session holds it, it shall refuse and name the holder, and when this session holds it, it shall say "already claimed by you".

Last changed: 002 (2026-12-03)

- When `jsdd claim <ID>` runs, the system shall claim the whole spec for this session; when another session holds it, it shall refuse and name the holder, and when this session holds it, it shall say "already claimed by you". (`bin/jsdd claim_spec`)

**Proven by:** AC-2: `bash tests/scenarios/run.sh 04 07`

## FR-CLAIM-03 · While another session holds an unfinished task claim on a spec, the system shall refuse a claim on the whole spec (exit 1); while another session holds the whole spec, it shall refuse a task claim (exit 6); when the two kinds of claim race, at most one succeeds and the loser gets the same refusal, in local and remote mode.

Last changed: 010 (2026-12-12)

- While another session holds an unfinished task claim on a spec, the system shall refuse a claim on the whole spec (exit 1); while another session holds the whole spec, it shall refuse a task claim (exit 6). (`bin/jsdd claim_spec, claim_task`)
- When a session claims a whole spec and another session claims a task of that spec at the same time, the system shall let at most one of the two claims succeed, in local and in remote mode. (`bin/jsdd spec_lock, claim_spec, claim_task, claims_snapshot, gen_push, claim_take`)
- If a spec claim loses that race, then the system shall refuse it as it refuses a spec claim while another session holds an unfinished task (exit 1, naming the task claims); if a task claim loses it, then the system shall refuse it as it refuses a task claim while another session holds the spec (exit 6, naming the holder); with `--json`, the outcome and reason shall be the ones that refusal reports (FR-CLAIM-20). (`bin/jsdd claim_spec_locked, claim_task_locked, claim_retry`)
- If a claim attempt is refused, then the system shall leave no claim of the refused session's behind, so the refused session can try again once the winner releases. (`bin/jsdd spec_lock, claim_cleanup, gen_push`)
- While one session holds both a claim on a spec and task claims on it, the system shall keep accepting that session's claims. (`bin/jsdd others_tasks, claim_task_locked`)
- If a claim attempt is interrupted part way (its process is killed), then anything it leaves that blocks other claims on the spec shall be listed by `jsdd claims` with its owner, like any other claim (in local mode, the spec's claim lock: "locked" in the text, `locks[]` in JSON, and refused claims report `claim_in_progress`, exit 6), and `jsdd release --force` shall clear it. (`bin/jsdd spec_lock, lock_refuse, list_claims, locks_json, cmd_release`)

**Proven by:** AC-3 of spec 002: manual check, recorded in spec 002 Evidence; AC-1, AC-2, AC-3, AC-4, AC-6, AC-7 of spec 010: `bash tests/scenarios/run.sh 17`

## FR-CLAIM-04 · When `jsdd claim <ID> next` runs and this session holds an unfinished task on the spec, the system shall return that task instead of a new one.

Last changed: 002 (2026-12-03)

- When `jsdd claim <ID> next` runs and this session holds an unfinished task on the spec, the system shall return that task instead of a new one. (`bin/jsdd claim_task`)

**Proven by:** AC-4: `bash tests/scenarios/run.sh 02`

## FR-CLAIM-05 · When several sessions claim tasks, the system shall never give a task one session holds to another, so parallel `[P]` tasks go to separate sessions and a session finds no free task once all are taken, across worktrees too.

Last changed: 002 (2026-12-03)

- When several sessions claim tasks, the system shall never give a task one session holds to another, so parallel `[P]` tasks go to separate sessions and a session finds no free task once all are taken, across worktrees too. (`bin/jsdd claim_task, claim_take`)

**Proven by:** AC-5: `bash tests/scenarios/run.sh 02 10 04`

## FR-CLAIM-06 · When `jsdd claim <ID> <Tn>` names a task that can start now, the system shall grant it even if this session already holds another open task, so one session can hold several task claims within a run of `[P]` tasks; a task that waits on a held one is refused.

Last changed: 002 (2026-12-03)

- When `jsdd claim <ID> <Tn>` names a task that can start now, the system shall grant it even if this session already holds another open task, so one session can hold several task claims within a run of `[P]` tasks; a task that waits on a held one is refused. (`bin/jsdd claim_task`)

**Proven by:** AC-6: manual check, recorded in spec 002 Evidence

## FR-CLAIM-07 · When `jsdd done <ID> <Tn>` ticks a task, the system shall mark this session's task claim done instead of deleting it, and `jsdd claims` shall show it as "done by <owner>".

Last changed: 002 (2026-12-03)

- When `jsdd done <ID> <Tn>` ticks a task, the system shall mark this session's task claim done instead of deleting it, and `jsdd claims` shall show it as "done by <owner>". (`bin/jsdd cmd_done, claim_mark_done`)

**Proven by:** AC-7: `bash tests/scenarios/run.sh 02`

## FR-CLAIM-08 · A done task claim shall record the branch it was done on, and a later task claim from a checkout without that tick shall name the branch to merge or rebase onto.

Last changed: 002 (2026-12-03)

- A done task claim shall record the branch it was done on, and a later task claim from a checkout without that tick shall name the branch to merge or rebase onto. (`bin/jsdd claim_mark_done, note_unmerged`)

**Proven by:** AC-8: `bash tests/scenarios/run.sh 07`

## FR-CLAIM-09 · When `jsdd release <ID> [Tn]` runs, the system shall delete this session's claim, and shall refuse to release another session's claim without `--force`.

Last changed: 002 (2026-12-03)

- When `jsdd release <ID> [Tn]` runs, the system shall delete this session's claim, and shall refuse to release another session's claim without `--force`. (`bin/jsdd cmd_release, claim_drop`)

**Proven by:** AC-9: `bash tests/scenarios/run.sh 04 07`

## FR-CLAIM-10 · When `jsdd claims --mine` runs, the system shall print only the spec and task claims this session holds that are not done, never ID reservations or run markers; the Stop hook runs it for the stopping session and only warns, never blocks.

Last changed: 002 (2026-12-03)

- When `jsdd claims --mine` runs, the system shall print only the spec and task claims this session holds that are not done, never ID reservations or run markers; the Stop hook runs it for the stopping session and only warns, never blocks. (`bin/jsdd cmd_claims; hooks/stop-claims.sh`)

**Proven by:** AC-10: `bash tests/scenarios/run.sh 07 06`

## FR-CLAIM-11 · The system shall keep local claims as directories in `$GIT_COMMON/sdd-claims`, shared by every worktree of one clone, or in `specs/.claims` without git.

Last changed: 002 (2026-12-03)

- The system shall keep local claims as directories in `$GIT_COMMON/sdd-claims`, shared by every worktree of one clone, or in `specs/.claims` without git. (`bin/jsdd LOCAL_CLAIMS`)

**Proven by:** AC-11: `bash tests/scenarios/run.sh 04`

## FR-CLAIM-12 · In remote mode, the system shall store each claim as a ref `refs/sdd-claims/<name>` on the remote, taken with a push leased on its absence, so exactly one clone wins a race; every take, release, and done of a spec or task claim also moves the spec's generation ref `gen-<ID>` in the same atomic push, and a take stops with exit 7 when it has not landed after 10 tries (a release or done exits 1).

Last changed: 010 (2026-12-12)

- In remote mode, the system shall store each claim as a ref `refs/sdd-claims/<name>` on the remote, taken with a push leased on its absence, so exactly one clone wins a race. (`bin/jsdd claim_take, remote_push, claims_sync`)
- In remote mode, the system shall push every take, release, and done of a spec or task claim together with the spec's generation ref `refs/sdd-claims/gen-<ID>` in one atomic push, leased on the claim ref and on the generation it last read; when the generation keeps moving and a take has not landed after 10 tries, it shall stop with exit 7 and say to run again, while a release or done that has not landed after 10 tries keeps today's refusal (exit 1, "run again"). (`bin/jsdd gen_push, claims_snapshot, snapshot_valid, claim_take, claim_drop, claim_mark_done`)

**Proven by:** AC-12 of spec 002: `bash tests/scenarios/run.sh 07`; AC-2, AC-9 of spec 010: `bash tests/scenarios/run.sh 17`

## FR-CLAIM-13 · While the remote is unreachable, the system shall refuse writes (claim, release, done, new, prune, `auto run`), serve reads from the last fetch and say so, and with `SDD_CLAIMS=local` claim offline and warn about those claims on later reads.

Last changed: 002 (2026-12-03)

- While the remote is unreachable, the system shall refuse writes (claim, release, done, new, prune, `auto run`), serve reads from the last fetch and say so, and with `SDD_CLAIMS=local` claim offline and warn about those claims on later reads. (`bin/jsdd claims_sync, local_leftovers`)

**Proven by:** AC-13: `bash tests/scenarios/run.sh 07`

## FR-CLAIM-14 · When `jsdd claims --prune` runs, the system shall drop claims on done or dropped specs, done task claims whose task is ticked, and ID reservations whose spec is on main (in this checkout, or on the remote's main in remote mode), and keep open claims on open specs and claims whose spec it cannot see.

Last changed: 002 (2026-12-03)

- When `jsdd claims --prune` runs, the system shall drop claims on done or dropped specs, done task claims whose task is ticked, and ID reservations whose spec is on main (in this checkout, or on the remote's main in remote mode), and keep open claims on open specs and claims whose spec it cannot see. (`bin/jsdd prune_claims`)

**Proven by:** AC-14: `bash tests/scenarios/run.sh 02 07`

## FR-CLAIM-15 · The system shall mark claims older than `SDD_STALE_HOURS` (default 8) as "(stale)" in listings and free none of them by itself.

Last changed: 002 (2026-12-03)

- The system shall mark claims older than `SDD_STALE_HOURS` (default 8) as "(stale)" in listings and free none of them by itself. (`bin/jsdd stale, claim_desc`)

**Proven by:** AC-15: manual check, recorded in spec 002 Evidence

## FR-CLAIM-20 · `jsdd claim`, `jsdd release`, and `jsdd claims` accept `--json` and report the outcome, the owner, since when, whether the claim is stale, and the claim mode, with the text command's exit codes, in local and remote mode.

Last changed: 009 (2026-12-12)

- When `jsdd claim <ID> [<Tn> | next] --json` runs, the system shall report the outcome (claimed, or already held by this session), the claim (spec, task if any, owner, since when, stale or not), and the claim mode (local or remote), with the same exit code as the text command. (`bin/jsdd claim_spec, claim_task, claim_report, claim_obj`)
- If the claim is refused, the system shall report why: held by another session (with that holder, since when, and stale or not), no task of the spec can start now, every task is ticked or done, or the task waits on others, with the same exit code as the text command. (`bin/jsdd claim_spec, claim_task, claim_report`)
- When `jsdd release <ID> [<Tn>] --json` runs, the system shall report whether the claim was released, there was no claim to release, or the release was refused because another session holds it and `--force` was not given, with the same exit code as the text command. (`bin/jsdd cmd_release, release_report`)
- When `jsdd claims --json` runs, the system shall list every claim the text listing shows (spec, task, owner, since when, stale or not, done or not, and the branch of a done task claim), the claim mode, and whether the list comes from the last fetch because the remote is unreachable. (`bin/jsdd cmd_claims, claims_json, claims_remote_json`)
- The claim commands shall behave the same with `--json` in local and in remote mode: the same claims are taken, refused, or released, and only the output differs. (`bin/jsdd claim_take, claim_drop`)
- `claim`, `release`, and `claims` shall print JSON only when `--json` is given; `JSDD_OUTPUT=json` shall leave their text unchanged (DEC-20). (`bin/jsdd json_schema`)

**Proven by:** AC-3, AC-4, AC-5, AC-6, AC-12 (spec 009): `bash tests/scenarios/run.sh 16`

## FR-CLAIM-21 · A claim's owner shall be readable from the moment the claim is visible to any reader, in local mode and in remote mode's local cache.

Last changed: 010 (2026-12-12)

- The system shall make a claim's owner readable from the moment the claim is visible to any reader, in local mode and in remote mode's local cache. (`bin/jsdd claim_place, claim_rm, cache_put, claims_rebuild, claim_obj`)

**Proven by:** AC-5 of spec 010: `bash tests/scenarios/run.sh 17`

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 002 | FR-CLAIM-01 | adds |
| 2026-12-03 | 002 | FR-CLAIM-02 | adds |
| 2026-12-03 | 002 | FR-CLAIM-03 | adds |
| 2026-12-03 | 002 | FR-CLAIM-04 | adds |
| 2026-12-03 | 002 | FR-CLAIM-05 | adds |
| 2026-12-03 | 002 | FR-CLAIM-06 | adds |
| 2026-12-03 | 002 | FR-CLAIM-07 | adds |
| 2026-12-03 | 002 | FR-CLAIM-08 | adds |
| 2026-12-03 | 002 | FR-CLAIM-09 | adds |
| 2026-12-03 | 002 | FR-CLAIM-10 | adds |
| 2026-12-03 | 002 | FR-CLAIM-11 | adds |
| 2026-12-03 | 002 | FR-CLAIM-12 | adds |
| 2026-12-03 | 002 | FR-CLAIM-13 | adds |
| 2026-12-03 | 002 | FR-CLAIM-14 | adds |
| 2026-12-03 | 002 | FR-CLAIM-15 | adds |
| 2026-12-12 | 009 | FR-CLAIM-20 | adds |
| 2026-12-12 | 010 | FR-CLAIM-03 | modifies |
| 2026-12-12 | 010 | FR-CLAIM-12 | modifies |
| 2026-12-12 | 010 | FR-CLAIM-21 | adds |
