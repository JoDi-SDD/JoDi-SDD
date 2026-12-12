# 010 · Plan: Exclusive spec and task claims

## Approach

Close the two windows #48 names, in `bin/jsdd` only:

1. **A claim appears and disappears whole.** In local mode, `claim_take` builds the claim in a hidden temporary directory and moves it into place in one rename. Every removal first renames the entry to a hidden name, then deletes it. So no reader ever sees a claim directory without its `owner`. Remote mode's cache writers (`claim_store`, `claims_rebuild`) follow the same two rules.
2. **The cross-kind check and the take become one step.**
   - Local mode: a spec claim and a task claim each run their check and take under a short per-spec lock, `lock-<ID>`, taken with the same rename.
   - Remote mode: a claim fetches the claims into a snapshot of its own, checks against it, and pushes its claim ref and a per-spec generation ref `gen-<ID>` in one atomic push. The push is leased on the claim's absence and on the generation the snapshot holds. Every take and release of a spec or task claim moves the generation, and the generation names the change it came with, so a snapshot that caught another push half-way is detected and fetched again. Of two racing pushes exactly one lands, and the loser fetches again and re-checks. Nothing is left behind.

A refused claim takes the same path, message, exit code, and `--json` outcome as a sequential one.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | Unchanged: no tick or approval path is touched. |
| P2 Plain Markdown and one script | All in `bin/jsdd`, with `mv`, `mkdir`, `sleep`, `git fetch`, and `git push --atomic`; no new tool. |
| P3 The core never names a channel | No skill text changes; new messages name only `jsdd` commands. |
| P4 The machine contract is stable | Additive only, documented in `docs/machine-output.md`: <br>- a `jsdd.claim/1` reason `claim_in_progress` (exit 6, which `held_by_other` already uses);<br>- a `jsdd.claims/1` field `locks[]`;<br>- a `jsdd.release/1` field `lock` (the lock it cleared, or null);<br>- the `gen-<ID>` refs under `refs/sdd-claims/`.<br>Existing outcomes, reasons, fields, and exit codes stay. A patch release is enough; the CHANGELOG notes it. |
| 1 Happy path first | Only the two windows #48 names. Exit-code alignment, stale-lock breaking, and same-session exclusion stay out (spec Scope). |
| 2 Tests prove acceptance criteria | Every AC maps to a step in the new scenario 17 or an existing scenario (Test strategy). |
| 3 Small, traceable increments | Six tasks, one commit each. |
| 4 Specs are living | No spec change needed; any found while building goes to the spec first. |
| 5 Decisions are written down | Decisions table below. None settles an ND or binds later specs, so no DEC row. |
| 6 Verify current docs | Git 2.50.1 here. Per git-push(1), `--atomic` (since 2.4) updates all refs or none, and several `--force-with-lease=<ref>:<expect>` options each check their own ref. Per git-update-ref(1), a concurrent reader may see a subset of a transaction's ref updates, while each ref changes atomically; the generation's `change=` line handles that (Design). No feature newer than git 2.4 is used. The scenario's bare remote and GitHub both support atomic pushes. |
| Architecture: bash 3.2, POSIX awk | No new bashisms; fractional `sleep` works in the macOS, Linux, and Git Bash coreutils. |
| Architecture: one scenario per workflow | New `tests/scenarios/17-exclusive-claims.sh`; Project specifics updated to 17 scenarios. |

## Design

### Claim entries that appear and disappear whole (R4)

**Taking**, `claim_take <name> [<ID>]`, local mode:

1. Remove a leftover `$CLAIMS/.new-<name>.$$`, since PIDs are reused. Build `$CLAIMS/.new-<name>.$$/owner` with `owner=`, `since=`, `at=`, and a new `nonce=` line (`$$-$RANDOM-<epoch>`, as `claim_commit` makes).
2. `mv "$CLAIMS/.new-<name>.$$" "$CLAIMS/<name>"`. If `<name>` did not exist, the whole directory, owner included, is in place at once. If it existed, `mv` either fails (a rename onto a non-empty directory) or moves the temporary directory inside it.
3. The claim is ours exactly when `claim_get <name> nonce` is our nonce. Otherwise remove `$CLAIMS/<name>/.new-<name>.$$` and `$CLAIMS/.new-<name>.$$`, whichever is there. If `<name>` no longer exists (its holder removed it in between), try again from step 1, up to 3 times. Otherwise return 1.

**Removing**, a new `claim_rm <name>`: remove a leftover `.del-<name>.$$` (PIDs are reused), `mv "$CLAIMS/<name>" "$CLAIMS/.del-<name>.$$"`, then `rm -rf` the hidden copy. On Git Bash a rename fails while another process has `owner` open, so the rename is retried every 0.1 s for up to 2 s before the release fails. Removing a directory unlinks `owner` before the directory itself; renaming first means no reader ever sees `<name>/` with no owner. It also closes the race where a loser's `mv` lands inside a directory that `rm -rf` is emptying, which would leave an empty `<name>/` that blocks everyone: after the rename, `<name>` is free, so the loser's move just succeeds. Every removal of a claim, local or cached, goes through it: `claim_drop`, `claim_store`, `spec_unlock`, `release --force`, and prune (through `claim_drop`).

**Remote cache.**

- `claim_store` builds the new entry in `.new-<name>.$$`, renames the old one aside with `claim_rm`, and moves the new one in.
- `claims_rebuild` moves the old cache aside (`$CLAIMS.old.$$`) before moving the new one in, and keeps its existing "moved inside" cleanup. A reader in that instant sees no cache, so no claims, never a claim without its owner.

Every reader iterates `"$CLAIMS"/[0-9]*/` or `"$CLAIMS"/*/`, or names a claim directly, so the hidden `.new-*` and `.del-*` entries are never read as claims. ID reservations (`id-*`) and run markers (`run-*`, `run-loop`) go through the same `claim_take` and `claim_drop`, so they get R4 too.

### Local mode: the per-spec lock (R1, R2, R3, R6)

- **`spec_lock <ID>`** takes `lock-<ID>` with the same build-then-move. The lock holds `owner=`, `since=`, `at=`, `nonce=`, `pid=`, and `host=`.
  - It retries every 0.1 s for up to 10 s.
  - On success it records the lock for `claim_cleanup` (One cleanup on exit).
  - On timeout it refuses: the text "`<ID>` is being claimed by <owner> since <time>; if that session is gone, run: jsdd release <ID> --force", then `claim_report refused claim_in_progress`, exit 6. The owner reads "you" when it is this session's own leftover.
- **`spec_unlock <ID>`** renames `lock-<ID>` aside and deletes the renamed copy, after checking its nonce. If the nonce isn't ours, a `release --force` and a new lock came in between; it deletes the copy anyway and warns. That needs a forced release racing a live claim, and moving it back could nest it inside a newer lock.
- **`claim_spec`** takes the lock before `others_tasks` and drops it after `claim_take`, on every path: success, `already_yours`, and each refusal (`claim_cleanup` covers the `exit` paths).
- **`claim_task`** takes the lock before its "spec held by another" check and drops it after its `claim_take` (by task, or in the `next` loop), on every path.
- Only spec and task claims take the lock. `release`, `done`, `new`, prune, and run markers don't: none of them can make a spec claim and a task claim of different sessions coexist.
- **Interrupted claim (R6).** A process killed while it holds `lock-<ID>` leaves the lock. After the 10 s wait, that lock refuses both kinds of claim on the spec. It always has an owner, because it was moved into place whole.
  - Text `jsdd claims` lists it: `  <ID>      locked   by <owner> since <time> (an interrupted claim; jsdd release <ID> --force clears it)`.
  - `jsdd claims --json` lists it in `locks[]` as `{ spec, owner, since }`. `claims[]` is unchanged.
  - `jsdd release <ID> --force` and `jsdd release <ID> <Tn> --force` both also remove `lock-<ID>`, saying "released the claim lock on `<ID>`".
  - In `jsdd.release/1`, `lock` is that lock (`{ spec, owner, since }`) or null. When a lock was cleared and no claim was there, `outcome` is `released` and `claim` is null; without a lock and a claim, it stays `no_claim`.
  - `jsdd claims --prune` drops `lock-<ID>` with the spec's other claims when the spec is done or dropped.
  - Nothing frees a lock on its own (see Decisions).

### Remote mode: a snapshot and the generation ref (R1, R2, R3, R6)

In remote mode `$CLAIMS` is a cache that every worktree of the clone shares and rebuilds on reads. A check against it and a lease read from it later can see different states, so the claim path doesn't decide from it. A single fetch is not enough either: git-update-ref(1) says a concurrent reader of a transaction "may still see a subset of the modifications", so one ref advertisement can show half of another session's atomic push. The design makes that detectable.

- **The generation names its change.** `refs/sdd-claims/gen-<ID>` points at an empty-tree commit made by `claim_commit gen-<ID>`, whose message also holds `change=take <name> <claim sha>`, `change=done <name> <claim sha>`, or `change=release <name>`, and whose parent is the previous generation, so the generations form a chain. Its nonce makes every generation a new commit. Every write to a spec or task claim ref of the spec (take, `done` marking a task claim done, release, and prune's drops) pushes its own ref and a new generation together, in one `--atomic` push leased on the generation it read, with the `gen-<ID>` refspec last. So the generation always names the latest change to the spec's spec and task claims.
- **The snapshot, validated.** The `claim` and `release` commands start with `claims_snapshot`:
  - one `git fetch --prune` of `+refs/sdd-claims/*` into both `refs/sdd-claims-remote/*` (the shared cache's refs, as today) and `refs/sdd-claims-snap-$$/*` (a namespace only this process writes), plus the main branch, as `claims_sync write` fetches today;
  - it rebuilds the shared cache from the first, writes `$CLAIMS_STAMP`, and rebuilds `$CLAIMS.snap.$$` from the second;
  - it validates the chain of the spec the command names (its ID comes from `norm_id` before `main` dispatches; prune validates each spec it drops claims from), walking back from the generation over at most its last 10 links (a bounded `git log -10` from the generation, stopping at the root; a spec with no generation yet validates as is), for each link whose `<name>` no newer link names, a `take` or `done` needs `<name>` at `<sha>`, and a `release` needs `<name>` absent. If not, the fetch caught a push half-way: fetch again, up to 10 times, then exit 7 with "claims on `<ID>` kept changing; run again".
  - The check, the `next` pick, and the lease all come from that validated snapshot. It replaces the fetch `claims_sync write` does for `claim` and `release` in `main`'s dispatcher, so it costs no extra round trip. The shared cache, the main branch, and the stamp are refreshed as before.
  - A fetch that can't reach the remote stops with today's "cannot reach the claims remote ... nothing was claimed or changed" message and exit 7.
- **Why validation is enough.** Each ref is updated atomically on its own, so a reader that sees the generation `gN` and the change it names has seen all of push N. Checking only the last link is not enough: a server may make push N-1's generation visible before its claim ref, and push N, leased on `gN-1`, can land in that gap (plan review round 3, finding 2). So validation checks every recent link whose ref no newer link changed. A gap like that lasts microseconds, far less than the time ten pushes take, so ten links cover it. A validated snapshot then reflects every change to the spec's claims up to `gN`, and a push leased on `gN` lands only if nothing changed since. The `gen-<ID>` refspec goes last in every push as well, so a server that writes a transaction's refs in order (git's files backend may write them sorted by name, where `<ID>`-led names sort before `gen-`; this is not documented, so the ten-link walk carries the argument) never opens the gap at all.
- **Two directories.** `SHARED_CLAIMS` keeps the shared cache's path. The checks read the snapshot. After a successful push, `claim_store` writes the new entries into both, and `claim_report`/`release_report` read the shared cache, so the JSON `claim` has its owner and `since`.
- **`claim_take <name> <ID>`** in remote mode pushes `<claim sha>:refs/sdd-claims/<name>` leased on absence, and `<gen sha>:refs/sdd-claims/gen-<ID>` leased on the snapshot's generation (absence when there is none). **`claim_drop <name> <ID>`** pushes the deletion leased on the claim's sha, and the new generation, the same way.
- **After a push.** On success, `claim_store` (both directories). On failure, a new validated snapshot, then:
  - a take: `<name>` now exists, return 1 (held), as today; else if the generation moved, return 3, "the spec changed; check again"; otherwise today's push-failed message, exit 7;
  - a release (or done, or a prune drop): if the generation moved and the claim is unchanged, push again, up to 10 times; otherwise, or after the tenth, today's message ("it changed since it was read; run again" for a release, exit 1, as `jsdd.release/1` documents; "could not mark … done" for done).
- **Retries.** `claim_spec` and `claim_task` loop on return 3: they re-run their checks against the new snapshot and push again, up to 10 times, then exit 7. The `next` loop re-picks a task each time, as it does today.
- **`done` and prune.** `main`'s dispatcher runs `claims_snapshot` for `done` and `claims --prune` as well, instead of `claims_sync write`. Prune takes one snapshot, and fetches again for a spec that fails validation (changed in A2). `claim_mark_done <name> <ID>` and prune's `claim_drop <name> <ID>` push with a new generation like a take or release (`change=done …`, `change=release …`). Without that, the generation would name a state that no longer exists after any `done`, and every later claim on the spec would fail validation (plan review round 3, finding 1).
- **Other writes.** `claim_take` and `claim_drop` without an `<ID>` (reservations, run markers) push as today, without a generation: they are not spec or task claims.
- **Interrupted claims (R6).** An atomic push lands every ref or none, so an interrupted remote claim leaves nothing on the remote. A killed process may leave its snapshot namespace and directory, which no reader looks at. Prune deletes `refs/sdd-claims-snap-*` refs and `$CLAIMS.snap.*` directories whose PID is gone.
- **Readers.** `list_claims`, `claims_json`, `--mine`, `others_tasks`, and `task_rows` read only `[0-9]*` names or name claims directly, so `gen-*` never shows as a claim. `prune_claims` drops `gen-<ID>` and `lock-<ID>` when the spec is done or dropped: a new case before `id=${name%%-*}` takes the ID from after the prefix. It deletes `gen-<ID>` after the spec's claims (name order puts it last), leased on the generation sha its snapshot holds at that point, and skips it when an earlier drop on that spec failed, so the chain stays while the spec still has claims. A push that loses to the deletion re-fetches, finds no generation, and starts a new chain.

### One cleanup on exit

bash keeps one EXIT trap. A single `claim_cleanup` function runs on EXIT: it drops this process's `lock-<ID>` (local) and deletes its snapshot namespace and directory (remote). `spec_lock` and `claims_snapshot` only record what it has to clean.

### Messages and JSON (R2)

The loser of a race reaches the same code as a sequential refusal, after re-checking under the lock or against a fresh snapshot. So the text, exit code, and `claim_report` are the existing ones:

- a spec claim gets `refused`/`tasks_held_by_others` (exit 1);
- a task claim gets `held_by_other` (exit 6).

Only the lock timeout is new: `refused`/`claim_in_progress`, exit 6, with `claim` null and `others` empty.

### Test seams

Two environment variables, for the scenarios only. Neither is part of the machine contract or documented in `docs/machine-output.md`; a comment in `bin/jsdd` says what they are for.

- `JSDD_TEST_CLAIM_PAUSE=<seconds>` makes `claim_spec` and `claim_task` sleep that long between their check and their take, makes local `claim_take` sleep between building the owner and the move, and in remote mode makes `claims_snapshot` sleep between its fetch and its validation. It widens the race windows, so the scenario fails reliably against today's code and proves the windows stay closed even when widened.
- `JSDD_TEST_LOCK_WAIT=<seconds>` shortens the 10 s lock wait, so the interrupted-claim step runs quickly.

```mermaid
sequenceDiagram
  participant A as Session A (claim 012)
  participant B as Session B (claim 012 next)
  participant L as lock-012 (local) / gen-012 (remote)
  A->>L: take lock (local) / snapshot with gen g1 (remote)
  B->>L: wait (local) / snapshot with gen g1 (remote)
  A->>A: check: no other task claims
  A->>L: take 012 (local) / atomic push 012 + gen g2 leased on g1
  A->>L: unlock (local)
  B->>B: (remote: push leased on g1 rejected, new snapshot)
  B->>B: check: 012 held by A → exit 6
```

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | Local: the per-spec lock around check and take. Remote: a private snapshot validated by its generation's `change=` line, then an atomic push leased on that generation. |
| R2 | The loser re-checks and takes the existing refusal path (Messages and JSON). |
| R3 | A refused claim never took its own claim. Under the lock it checks first; in remote mode a failed atomic push lands nothing. The lock is dropped on every exit. |
| R4 | Build-then-move for every claim written, rename-aside for every claim removed, and the same for both cache writers. |
| R5 | Unchanged checks: `others_tasks` skips this session's tasks, and `claim_task` accepts the session's own spec claim. The lock is per spec, not per session, but it is held only for one claim's check and take. |
| R6 | Local: a leftover `lock-<ID>` always has an owner, `jsdd claims` lists it (text and `locks[]`), and `release <ID> [Tn] --force` clears it. Remote: an atomic push leaves nothing. |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| 1 | Local mode: a per-spec lock held only for check and take | (a) Optimistic: take, then check, and drop on conflict. Two racing claims can each see the other and both drop. "Exactly one wins" then needs a tie-break both sides compute alike, which needs an ordering the filesystem doesn't give. (b) A generation counter, as in remote mode: a directory per generation can't be made atomic with placing the claim. | One machine, one filesystem: `mkdir`-style mutual exclusion is the simplest correct tool. The window it can leave behind is a few milliseconds, and R6 allows a leftover. |
| 2 | Remote mode: an atomic push with a per-spec generation ref | (a) A lock ref: two extra pushes per claim, and a killed process leaves a remote lock that every clone must clear. (b) Leasing on every task ref: a push can't lease on "no ref matching `012-T*`". | One push, as today; leaves nothing behind; the remote decides, as FR-CLAIM-12 already says. |
| 3 | Remote mode: check against a private snapshot, validated against the recent generation chain; every write to a spec or task claim ref moves the generation | (a) Take the local lock in remote mode too: it serializes one clone's worktrees, not clones. (b) A gen chain with drop-after-the-fact: claims that win and then withdraw confuse clients. (c) One ref per spec whose commit lists every claim: changes the claim layout every reader and FR-CLAIM-12 depend on | The shared cache is rebuilt by any worktree's read (plan review round 1, finding 1), and one fetch can show half of an atomic push (round 2, finding 1). Validation detects the half view with no new ref layout; the fetch replaces today's `claims_sync write` fetch, so no extra round trip. |
| 4 | Remove every claim by renaming it aside first | Keep `rm -rf` | `rm -rf` shows a claim without its owner while deleting, and races with a move into it (plan review, findings 2 and 3). |
| 5 | A stuck lock is cleared only by `release <ID> [Tn] --force` | Break a lock older than N seconds automatically | Breaking races: two sessions that both see a stale lock can each remove it, and the second removes the first's fresh lock. R6 allows a manual clear. |
| 6 | Lock wait 10 s, then refuse with the new reason `claim_in_progress` (exit 6) | Wait forever; reuse `held_by_other` with a fake claim | A check and take take milliseconds, so after 10 s the holder is gone. `held_by_other` needs a claim object, and a lock isn't one. Exit 6 already means "held by another". |
| 7 | Leftover locks in a separate `locks[]` field of `jsdd.claims/1` | Put them in `claims[]` | A lock isn't a claim: it has no task, stale, or done fields, and existing clients read every `claims[]` entry as a spec or task claim. |
| 8 | Remote: up to 10 attempts when the generation moves, then exit 7 | Unbounded retry | Bounded under heavy contention; exit 7 already means the remote push failed. |
| 9 | Test-only seams, `JSDD_TEST_CLAIM_PAUSE` and `JSDD_TEST_LOCK_WAIT` | Rely on chance timing over 50 rounds | Without a pause, the race scenario may pass against today's code, which would prove nothing. |
| 10 | Exit codes stay as today (1 and 6) | Align them now | BACKLOG "Consistent claim exit codes" is its own item (spec Scope). |

## Test strategy

New scenario `tests/scenarios/17-exclusive-claims.sh`.

- Each race runs two `jsdd` processes as different `CLAUDE_CODE_SESSION_ID`s. They start together behind a barrier file: each spins until the file exists.
- Races use `JSDD_TEST_CLAIM_PAUSE=0.2` unless a step says otherwise.
- Each round resets with `release --force`.

| Acceptance criterion | Verified by |
| --- | --- |
| AC-1 | Scenario 17, step "local: a spec claim and a task claim race, one winner in each of 50 rounds". Two worktrees of one clone run `claim 001` against `claim 001 next`. Exactly one exits 0; the other exits 6 (task lost) or 1 (spec lost), and `jsdd claims` lists only the winner. 25 rounds run with the pause and 25 without. |
| AC-2 | Scenario 17, step "remote: a spec claim and a task claim race, one winner in each of 20 rounds". Two clones of a bare remote run `claim 001` against `claim 001 T1`: 10 rounds across the clones, and 10 rounds between two worktrees of one clone while a third process there re-fetches in a loop (`SDD_CLAIMS_REUSE=0 jsdd claims`). There is one winner, `claims` everywhere lists only it, and `gen-001` is never listed. |
| AC-3 | Scenario 17: in half the rounds of both race steps, the loser runs with `--json`. It reports `held_by_other` (exit 6) or `refused`/`tasks_held_by_others` (exit 1), as the sequential refusal reports in the same step's setup. |
| AC-4 | Scenario 17, step "the loser claims again once the winner releases", after each race step. |
| AC-5 | Scenario 17, step "no claim is ever read without its owner". <br>- Local: one process claims and releases a task 50 times with `JSDD_TEST_CLAIM_PAUSE=0.05`, while another reads `jsdd claims --json` in a loop and fails on any claim whose `owner` is null.<br>- Remote: another clone claims and releases in a loop, while in the reading clone one worktree re-fetches in a loop (`SDD_CLAIMS_REUSE=0 jsdd claims`) and another reads `claims --json` from the cache. |
| AC-6 | Scenario 17, step "one session holds its spec claim and its task claims together", in both orders. |
| AC-7 | Scenario 17, step "an interrupted claim leaves a lock with an owner that release --force clears". <br>- Start `claim 001` in text mode (not `--json`, whose subshell would survive the kill) with `JSDD_TEST_CLAIM_PAUSE=5`, and kill it with SIGKILL while it holds the lock.<br>- `claims` lists `001 locked by <owner>`, and `claims --json` has it in `locks[]`.<br>- A claim of either kind is refused with `claim_in_progress`, exit 6, after `JSDD_TEST_LOCK_WAIT=1`.<br>- `release 001 --force --json` reports `released` with the lock, and both kinds of claim then succeed.<br>- A prune after the spec is done drops a lock. |
| AC-8 | `bash tests/scenarios/run.sh 04 07 16` (T6's check), and the full suite in `/jsdd:verify`. |

## Risks and unknowns

- **Mixed kit versions in remote mode.** A clone on an older kit pushes claims without moving `gen-<ID>`, so a race between an old and a new clone can still let both kinds win. Dependents pin one kit version per repository, so this lasts only during an upgrade. The CHANGELOG says to upgrade every clone.
- **Torn reads.** A fetch can show part of an atomic push (git-update-ref(1)). The generation chain detects that for every write to a spec or task claim ref; reservations and run markers have no generation and don't take part in the exclusion. The ten-link bound assumes a half-visible push is overtaken by fewer than ten later pushes on the same spec, which holds for gaps of microseconds. Scenario 17 races cannot reliably hit such a window, so the argument in Design, not the test, carries this part of R1.
- **`mv` semantics on Windows Git Bash.** The design relies on a rename onto an existing non-empty directory failing or moving inside it, never replacing it. `claims_rebuild` already relies on this, and CI runs the scenarios on Git Bash, so scenario 17 tests it there.
- **The 10 s lock wait under a slow filesystem.** A check and take slower than that would refuse a live claim with `claim_in_progress`. Unlikely on local disks; network home directories may be slower.
- **A stuck lock is invisible to `next` and `status`.** They can offer a spec whose claim then waits 10 s and is refused with a message that says how to clear it. Acceptable under R6.
- **More remote retries.** Every take, done, release, and prune drop of a spec or task claim on one spec now contends on `gen-<ID>`, so parallel `claim next` calls from many clones retry more often (one fetch and one push each). Past 10 retries a claim exits 7 where both used to succeed. The CHANGELOG states this as a behavior change.
- **Hidden leftovers** (`.new-*`, `.del-*`) of a process killed mid-move are never read. Prune removes those whose PID is gone, along with snapshot refs and directories.

## Deviations

| Task | Change | Why |
| --- | --- | --- |
| T1 | `claim_obj` reads a claim's owner file once and prints nothing when the claim is gone; `claim_report` falls back to null. | A reader could list a claim's directory, then read its owner after a release renamed it away, and report `owner: null` for a claim that no longer existed. Build-then-move and rename-aside alone did not cover that read (scenario 17 caught it). |
| T5 | `claims_snapshot` fetches the claims only into this process's `refs/sdd-claims-snap-<pid>/`, then rebuilds the shared cache directory and its own copy from them. It no longer fetches into `refs/sdd-claims-remote/*` or the main branch; `claims --prune` runs today's `claims_sync write` (for the main branch) before its snapshot. Updates of the shared refs after a push are best effort. | Design said one fetch fills both namespaces. Two processes in one clone fetching into the shared refs at once fail with "cannot lock ref", which a claim reported as an unreachable remote (exit 7; scenario 17, round 14 of the remote race). |
| T5 | `cache_put` builds a remote cache entry beside the cache directory, not inside it. | A rebuild that swapped the whole cache away took the half-built entry with it. |
| A1/G6, A2/G12 | `claims --prune` re-fetches a spec whose snapshot fails validation, up to 10 times, accepts a view two fetches show unchanged, and otherwise leaves the spec for the next prune. (Changed in A2: A1 first recorded that prune skipped such a spec after one fetch; T8 made it fetch again.) | A spec whose chain names a change made outside it would otherwise never be pruned (verify round 1, G2; round 2, G12). |
| CI (PR 63) | A read that fetches (`claims`, `status`, `next` past `$FETCH_REUSE`) does it as a claim's snapshot does (`claims_read_fetch`): into this process's `refs/sdd-claims-snap-<pid>/`, and lists from its own copy of the cache. The main branch comes in the same fetch, or the read fetches the claims alone when its ref is busy. | On Ubuntu CI, round 23 of the remote race (two worktrees and a fetcher) listed the wrong number of claims: a read's fetch into the shared refs lost the ref lock to the fetcher and fell back to a stale cache, or read the cache while the fetcher swapped it. Found after the close. |
| A2/G12 | If `spec_unlock` can't rename the lock aside within 2 s, it warns "could not remove the claim lock on <ID>; jsdd release <ID> --force clears it" and goes on. | Follows from the Git Bash retry (G3); the lock is then a leftover R6 already covers. |
| A1/G6 | `JSDD_TEST_CLAIM_PAUSE` does not pause in `claims_snapshot`. | The race windows the scenarios widen are between check and take, and between building and moving; a pause after the fetch added nothing the races needed. |
| A1/G6 | The lock line reads "(being claimed, or an interrupted claim: jsdd release <ID> --force clears it)". | A lock is also listed while a live claim holds it for a moment; "interrupted" alone would be wrong then. |
| A1/G6 | `claim_report` and `release_report` read the snapshot, not the shared cache. | `claim_store` writes the new entry into both, so the result is the same, and the snapshot can't be swapped by another worktree's rebuild. |
| A1/G6 | A local release exits 1 with "could not remove the claim … run again" when renaming the claim aside keeps failing for 2 s. | Follows from the Git Bash retry in `claim_rm`; the claim is left as it was, so running again is safe. |

## Amendments

### A1 · Verify round 1 (2026-12-12)

Source: verify-report.md round 1, approved by JoDi27 (2026-12-12), with the recommended option for every gap.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Fix the code: `claim_obj` reads the owner once more when the directory still exists, and reports `owner: null` if it is still missing (option a) | T7 |
| G2 | Fix the code: accept a snapshot that two fetches in a row show unchanged, though it fails validation, in claims and in prune (option a) | T8 |
| G3 | Fix the code: `spec_unlock` retries renaming the lock aside, as `claim_rm` does | T9 |
| G4 | Fix the code: prune removes snapshot refs and directories of dead processes, and the shared cache's hidden leftovers | T10 |
| G5 | Fix the code: `run end` removes run markers with `claim_rm` (option a); BACKLOG.md item for remote run-marker refs | T9; BACKLOG.md "Next": "`run end` in remote mode leaves `refs/sdd-claims/run-*`" |
| G6 | Record Deviations | Deviations rows A1/G6 |
| G7 | Change the spec: FR-CLAIM-12 | spec.md R7 and AC-9 added by /jsdd:specify; Capability changes and the row updated; AC-9 tested in T11 |
| G8 | Fix the test: 20 rounds across clones, plus the 10 worktree rounds (option a) | T11 |
| G9 | Fix the code: keep the push's error for the last failure message of done and release | T9 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: a, re-read in `claim_obj` (JoDi27) | b: the test scans directories itself | Keeps JSON honest for clients too: a claim without an owner shows as one, a gone claim shows as nothing. |
| A1-2 | G2: a, accept a view that holds still across two fetches (JoDi27) | b: document the manual recovery, fix later | A half-visible push lasts microseconds; one that holds across a round trip is not one, and every push stays leased on the generation, so a wrong acceptance can't land a conflicting claim. |
| A1-3 | G5: a, `claim_rm` for run markers (JoDi27) | b: Deviation, run markers outside R4 | One-line change the Design already called for. |
| A1-4 | G8: a, 20 rounds across clones (JoDi27) | b: reword AC-2 | The owner set 20 explicitly when clarifying. |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2 | All in `bin/jsdd` and the scenario; no new tool. |
| P4 | No contract change: `owner` was already nullable in the claim object; exit codes unchanged. |
| 2 | Each gap's fix has a scenario step or keeps an existing one able to fail (T7 proves the step fails on the old ordering). |
| Architecture: bash 3.2 | Same constructs as the rest of the claim code. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-2 | Scenario 17, remote race: 20 rounds across clones, then 10 between worktrees of one clone with a fetcher (T11). |
| AC-5 | Scenario 17, owner steps, now able to see a directory without an owner: proven by running the step once against mkdir-then-pause-then-write (T7). |
| AC-7 | Scenario 17, a prune line that plants a snapshot ref, a snapshot directory, and hidden cache leftovers of a dead PID (T10). |
| AC-9 | Scenario 17: after a take, a done, and a release, the remote's `gen-001` names each change; `claims` never lists it (T11). |
| AC-1 | Scenario 17 local race and lock steps still pass with the unlock retry (T9). |
| AC-2 (G2) | Scenario 17, step "a claim ref changed behind the generation's back does not wedge the spec": claims, done, release, and prune all work after a ref is deleted on the remote (T8). |
| AC-5 (G1) | Scenario 17, step "a claim directory without an owner is listed with owner null" (T7). |
| R2 (G9) | Scenario 17, step "a release that keeps failing reports the push's error": a `pre-receive` hook rejects claim refs; the message carries its text (T9). |
| R3 (G3) | Review, and CI's Git Bash job running scenario 17 (no portable test for a rename failing while a file is open). |

#### Risks

- After G2 accepts a view, the chain's last 10 links still name the change the remote no longer shows, so each later snapshot of that spec in a later command fails its first validation and pays a second fetch, until 10 newer links push the stale one out. Under contention the two fetches may disagree, so that spec retries more. Accepted: it only happens after a write outside the chain (an older kit, a hand edit).
- G2's acceptance could, in theory, accept a torn view that stays torn across two fetches; it would need a server that keeps one ref of an atomic push hidden for a whole round trip. Every push is still leased on the generation, so the worst case is a refusal or a retry, not two winners from that alone.

### A2 · Verify round 2 (2026-12-12)

Source: verify-report.md round 2, approved by JoDi27 (2026-12-12), with the recommended option for every gap.

| Gap | Action | Became |
| --- | --- | --- |
| G10 | Change the spec: R7's exit-7 clause covers a take only; a release or done keeps exit 1 (option a) | spec.md R7 and the FR-CLAIM-12 row reworded by /jsdd:specify; no code change, the code already does this |
| G11 | Record in the plan: acceptance holds for the rest of the command (option a) | A2 Risks |
| G12 | Record a Deviation | Deviations rows A1/G6, A2/G12 (prune), A2/G12 (unlock warning); Design's prune sentence changed in A2 |
| G13 | Fix the docs: a claim's `owner` can be null | T12 |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P4 | G13 documents what the code already emits (`owner: null` for a claim with no readable owner); nothing in the contract changes. G10 keeps `jsdd.release/1`'s exit 1. |
| 2 | T12's check greps the clause in `docs/machine-output.md` from scenario 17, as T6's doc step does. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-9 | Unchanged (scenario 17). R7's reworded exit clause matches the code: a take's retries end in exit 7 (`claim_retry`), a release's or done's in exit 1 (`cmd_release`, `cmd_done`). |
| AC-5 | Scenario 17, step "the new reason, fields, and refs are documented" also checks the `owner` null clause (T12). |

#### Risks

- Once a remote spec's view is accepted as stable (only after a write outside the chain), later snapshots of that spec in the same command skip validation (`ACCEPTED`). Every push is still leased on the generation, so this can cost a retry or a refusal, not a second winner (verify round 2, G11).
