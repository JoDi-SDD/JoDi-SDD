# Running jsdd from scripts and the cloud

This page is for scripts that drive the kit with nobody watching: a cron line, a CI job, or a container such as [sdd-runtime](https://github.com/JoDi-SDD/sdd-runtime). It covers:

- the `cloud` profile
- JSON output and exit codes
- the run result
- events
- `jsdd auto run`, the headless runner
- the core tarball each release ships, for tools that bundle the kit

People never need any of it. Autopilot and autonomous mode work the same with or without it ([Autonomous mode](autonomous-mode.md)).

## In one line

```bash
SDD_PROFILE=cloud jsdd auto run --json -- --permission-mode bypassPermissions
```

In a fresh clone with Claude Code installed, this:

1. checks what an unattended run needs
2. picks the next spec autopilot accepts
3. runs `/jsdd:auto <ID>` with `claude -p`
4. records how the run ended, commits that record, and pushes the branch, however the session ended
5. exits with a code that says what happened

## Profiles

A profile is a named, built-in set of settings, picked with `SDD_PROFILE`. It fills in only the settings nobody set. The order is:

1. an env var
2. the profile
3. `specs/jsdd.yml`
4. the built-in default

A profile never widens what the project allows. The mode it picks must still be listed under `modes:` in `specs/jsdd.yml`. A profile is never set in `specs/jsdd.yml`, so a clone that pulls the repository behaves as before.

| Setting | `local` (default) | `cloud` |
| --- | --- | --- |
| Mode | `SDD_MODE`, else the `specs/jsdd.yml` default, else manual | autopilot (`SDD_MODE=autopilot`) |
| Output | text | JSON from the commands below (`JSDD_OUTPUT=json`) |
| Claims | `SDD_CLAIMS`, else `git config jsdd.claims`, else `claims:` in `specs/jsdd.yml`, else local | remote (`SDD_CLAIMS=remote`) |
| Context for tasks (`jsdd context`) | `SDD_CONTEXT`, else `implement.context` in `specs/jsdd.yml`, else session | as `local` |
| Light model | `SDD_LIGHT_MODEL`, else `git config jsdd.lightModel`, else `implement.light_model` in `specs/jsdd.yml`, else none | as `local`; a fresh clone has no git config of yours |
| Session names (`jsdd session-title`) | `SDD_SESSION_NAMES`, else `git config jsdd.sessionNames`, else `session_names` in `specs/jsdd.yml`, else on | as `local` |
| `auto doctor` | the checks for a session someone watches | adds the unattended checks, as FIX (`JSDD_UNATTENDED=1`) |

`SDD_PROFILE=cloud SDD_MODE=autonomous` is a hands-off loop in the cloud. `jsdd profile` prints each setting with where it came from, and `jsdd profile --explain` lists the profiles. An unknown profile exits 2.

The claim owner is `$JSDD_SESSION_ID` when set, else `$CLAUDE_CODE_SESSION_ID`, else `user@host`. `jsdd auto run` sets it and passes the same UUID to `claude --session-id`, so the runner and the session own the same claims and runs. Don't export one `JSDD_SESSION_ID` into several interactive sessions: they would become one owner.

Remote claims are refs under `refs/sdd-claims/` on the claims remote: `<ID>` for a spec, `<ID>-T<n>` for a task, `id-<ID>` for a reserved ID, `run-*` for runs, and `gen-<ID>`, a spec's generation, which is not a claim. Every write to a spec or task claim of a spec moves `gen-<ID>` in the same atomic push (`git push --atomic`), so of a spec claim and a task claim that race, exactly one lands. A client that reads the refs itself should leave out `gen-*`; `jsdd claims` never lists them.

## JSON output

These commands print JSON with `--json`, or when `JSDD_OUTPUT=json`:

- `next`, `status`, `mode`, `charter`, `profile`, `paths`, `version`
- `auto queue`, `auto dry-run`, `auto doctor`, `auto run`
- `run status`, `run result`

These print JSON only with `--json`, because skills and hooks read their text, so `JSDD_OUTPUT=json` leaves them as text (DEC-20):

- `coverage`, `claims` (without `--mine` or `--prune`)
- `claim`, `release`, `done`
- `validate`
- `context`

Other commands refuse `--json` (exit 2). `JSDD_OUTPUT` never changes the commands that skills, hooks, or GitHub read as text: `pr`, `gate`, `budget`, `charter get`, `run next`, `run stop-check`, `claims --mine`, `session-title`, and the seven above. `jsdd auto run` also gives the session it starts `JSDD_OUTPUT=text`.

Every JSON command prints exactly one document on stdout, also when it fails. stderr becomes `warnings` on success, or the error message on failure.

```json
{ "schema": "jsdd.queue/1", "jsdd": "0.8.0", "ok": true, "exit": 0,
  "data": { … }, "warnings": [], "errors": [] }
```

On failure, `ok` is false, `exit` is the exit code, `errors` is `[{ "code": "<exit code name>", "message": "…" }]`, and `data` is null, or whatever the command had to report (`auto doctor` still lists its checks).

**Versions.** Each schema is `jsdd.<command>/<n>`. Within one `n`, fields are only added. A rename or a removal is a new `n`. Ignore fields you don't know. JSON output needs jq, and `--json` without jq exits 2. The README's Requirements list which commands need which tools.

### Schemas

| Schema | `data` |
| --- | --- |
| `jsdd.next/1` | `ready[]` (`id`, `type`, `status`, `title`, `tickets[]`, `next`: the command to run), `invalid[]` (`next`: `jsdd validate <ID>`), `parked[]` (`gate`, `reason`), `waiting[]` (`waiting_on[]`), `blocked[]` (`reason`); `invalid[]` holds every spec that fails `jsdd validate` and is not done or dropped, whatever its status, and such a spec is in no other list; an invalid entry's `id` is the number its folder starts with (the first three characters of `dir` in `jsdd.status/1`, whose `id` is the frontmatter key: join the two on `dir`), its `type` and `status` are as written (a tab as a space), or null when missing or empty, its `title` is an empty string when missing, and its `action` is null; every entry has `tickets[]`: the issues the spec lists, empty while ticketing is off, and `action`: `{ skill, spec }` when the entry names a skill to run (`spike`, `baseline`, `specify`, `plan`, `implement`, `verify`), for a client that runs skills its own way, else null |
| `jsdd.status/1` | `mode`, `mode_source`, `mode_warning`, `profile`, `specs[]` (`id`, `type`, `status`, `phase`, `depends_on[]`, `done`, `total`, `open_questions`, `title`, `dir`, `claim` (text), `task_note`, `parked`, `tickets[]`: the issues the spec lists, `#n` or `owner/repo#n`, empty while ticketing is off, `claim_detail`: the spec claim as a claim (see below) or null, `task_claims[]`: its task claims, done ones included, `valid`: false when `jsdd validate` finds a problem in its frontmatter, joined on its folder and not its `id`; `jsdd.validate/1` has the problems), `next` (as `jsdd.next/1`), `assumed_decisions`, `counts` (by status), `coverage`: the summary of `jsdd.coverage/1`, or null without a requirements file |
| `jsdd.coverage/1` | `scope[]` (the IDs and groups given, `--phase` resolved), `filters` (`priority`, `missing`), `requirements[]` (`id`, `priority`: null for an NFR, `text`, `specs[]` (`id`, `status`), `covered`, `done`), `summary[]` (`priority`, `total`, `with_spec`, `done`); `--priority` and `--missing` filter `requirements[]` only, as they filter the text table; no requirements file exits 1 |
| `jsdd.claims/1` | `mode` (`local` or `remote`), `remote` (null in local mode, else `name`, `fetched_at`: null before any fetch, `offline`: the list comes from the cache because the last fetch failed), `claims[]`: every spec and task claim, done ones included, `locks[]`: the claim locks held in local mode (`spec`, `owner`, `since`), normally empty; one that stays is left by an interrupted claim |
| `jsdd.claim/1` | `outcome` (`claimed`, `already_yours`, `held_by_other`, `refused`), `reason` (when refused: `tasks_held_by_others`, `no_task_free`, `all_tasks_done`, `waits_on`, `already_ticked`, `already_done`, `no_such_task`, `no_tasks_md`, `invalid_spec`: the spec's frontmatter has a problem and its status is past `draft`, so exit 1 and `problems[]` lists them; `claim_in_progress`: the spec's claim lock was still held after 10 s, so its holder is likely gone; exit 6, `claim` null, and `jsdd release <ID> --force` clears it), `spec`, `task`, `mode`, `claim` (this session's, or the holder's), `others[]` (the claims in the way), `waits_on[]`, `problems[]` (the spec's frontmatter problems, as in `jsdd.validate/1`, when the reason is `invalid_spec`; else empty); exit 0, 1, 6, or 7, as the text command |
| `jsdd.release/1` | `outcome` (`released`, `no_claim`, `held_by_other`), `spec`, `task`, `mode`, `claim` (the released one, or the holder's), `lock` (the claim lock `--force` cleared, as in `locks[]`, else null; `released` with `claim` null when only a lock was there); exit 0 (`released`, `no_claim`) or 1 (`held_by_other`, or a remote push that failed, with the message in `errors`), as the text command |
| `jsdd.done/1` | `spec`, `item` (`T3` or `AC-2`), `ticked`, `already_ticked` (it only marked the claim done), `check` (`kind`: `command`, `manual`, or `none`; `command`; `note`), `exit_code`, `output` (null when nothing ran, else `tail`: the last 200 lines, cut to their last 64 KB, `bytes` and `lines` of all of it, `truncated`). A manual check, or none, without `--manual` runs nothing and exits 1 with `ticked: false`. A refusal before the check (no claim, no such task, ticked, two checks, a changed frozen check, or `--manual` on a task that has a check command) has `data: null` |
| `jsdd.validate/1` | `valid` (every spec checked is valid), `checked`, `invalid` (how many specs have a problem), `specs[]`: one entry per spec checked (every spec, or the one given), valid ones included: `id` (the number its folder starts with), `file` (from the repository root), `valid`, `problems[]` (`key`: the frontmatter key, or `frontmatter` when the block itself is missing or not closed; `value`: the bad value, null when the key is missing, empty, or a block list; `allowed`: the allowed values or form, in words; `message`: the line the text command prints after the file). Exit 0 when every spec is valid, 1 when one is not (`data` still lists them), 2 for an unknown ID, as the text command. With `--staged` (the commit check): one entry per spec whose `spec.md` the commit in progress adds or changes, checked in its staged version, so `checked` is 0 and `specs[]` is empty when there is none (the text command then prints nothing). Its exit 1 means only that a spec is invalid; every other failure (no git repository, an ID given as well, git failing) is exit 2 |
| `jsdd.context/1` | `spec`, `context` (`session`: the implement skill works on the tasks in its session; `fresh`: it hands each one to a helper in a fresh context), `setting` (`session`, `auto`, or `fresh`) and its `source`, `reason`, `unfinished` (tasks not ticked, nor done on another branch), `fresh_from`, `routine[]` (the unfinished tasks marked `routine: yes`), `light_model` and `light_model_source` (null when none is set), `notes[]` (settings that have no effect); exit 1 when the spec has no `tasks.md` |
| `jsdd.mode/1` | `mode`, `source`, `warning`, `profile`, `tickets` (`github` when `specs/jsdd.yml` turns issue linking on, else null), `config` (`exists`, `valid`, `errors[]`), `allowed_modes[]`; with `--explain`: `gates[]` (`gate`, `policy`, `source`, `decides`), `budgets[]` |
| `jsdd.charter/1` | `charter` (has an autonomous section), `autonomous_allowed`, `preset`, `product`, `types[]`, `phases[]` (null: every phase), `exclude_groups[]`, `budgets`, `gates` |
| `jsdd.version/1` | `version`: the kit release this `bin/jsdd` belongs to, stamped into it at release, so it needs no plugin manifest or project |
| `jsdd.paths/1` | `docs` (the docs folder), `source` (where it came from), `intent`, `requirements`, `decisions`, `capabilities`, `legacy`: each path from the repository root |
| `jsdd.profile/1` | `profile`, `source`, `settings` (`mode`, `claims`, `output`, `owner`, `events`, `doctor`: each `{ value, source }`), `profiles[]` |
| `jsdd.queue/1` | `mode`, `profile`, `take[]` (`id`, `type`, `status`, `next`), `skip[]` (`id`, `type`, `status`, `reason`, `detail`); an entry's `id` is the number the spec's folder starts with, also when its `id` key is missing or wrong (such a spec is skipped as `invalid_spec`), and its `type` is `-` when the key is missing |
| `jsdd.dry-run/1` | the queue, plus `preset`, `product`, `specs_per_run`, `wall_time_hours`, `merge` (`auto` or `pull_request`); each `take[]` adds `would_park[]` and `next_loop` (past `specs_per_run`) |
| `jsdd.doctor/1` | `mode`, `profile`, `unattended`, `ready`, `fix`, `warn`, `checks[]` (`id`, `status`: `ok`, `warn`, or `fix`, `message`, `fix`) |
| `jsdd.run-status/1` | `spec`, `owner`, `mine`, `branch`, `status`, `started`, `parked`, `hours_left`, `wall_time_hours`, `attempts_per_task`, `budget_spent`; for `--loop`: `taken[]`, `specs_per_run`, `hours_left`, `takes_more`, `stops_because`, `next` |
| `jsdd.run-result/1` | the latest run (see below), plus `spec` and `pr` (looked up with `gh` when it works) |
| `jsdd.auto-run/1` | `spec`, `outcome`, `exit`, `branch`, `pushed`, `pr`, `result` (the run), `logs` (`session`, `events`); for `--loop`: `loop` (the loop's result) and `claude` |

**A claim** takes one shape everywhere: `spec`, `task` (null for a spec claim), `owner` (the session ID; null when the claim has no readable owner), `user` and `host` (remote mode, else null), `since` (UTC, as `2026-12-04T11:25:00Z`), `stale` (older than `SDD_STALE_HOURS`), `done` (a finished task claim), and `branch` (the branch a done task claim was done on, else null).

**Skip reasons** (`jsdd.queue/1` and `jsdd.dry-run/1`):

| Reason | Meaning |
| --- | --- |
| `blocked` | blocked, so a person resumes it |
| `parked` | parked at a gate |
| `invalid_spec` | its frontmatter has a problem (`jsdd validate <ID>` lists them) |
| `spec_change_waiting` | a spec change from verify waits for a person |
| `type_out_of_scope` | its type isn't in the charter's `types`; in autopilot, anything but a feature; a fix in every mode |
| `phase_out_of_scope` | its phase isn't in the charter's `phases` |
| `waiting` | a `depends_on` spec isn't done |
| `claimed` | another session claimed it |
| `running` | another session runs it |
| `open_questions` | `[NEEDS CLARIFICATION` markers: in a baseline, or in any spec in autopilot |
| `run_branch_open` | its `autopilot/<ID>-*` or `autonomous/<ID>-*` branch isn't merged here yet |
| `excluded_group` | it refs a group in `exclude_groups` |

**The queue follows the mode.** In autonomous mode it is the charter's scope. In autopilot mode it is what `/jsdd:auto <ID>` accepts:

- feature specs from `draft` to `in-progress`
- no open questions
- not parked or blocked
- valid frontmatter (`jsdd validate`)
- every `depends_on` spec done
- no open run branch, and not claimed

`jsdd auto queue` exits 3 when it has nothing to take.

## Exit codes

The same with text or JSON output, for every command:

| Code | Name | Meaning |
| --- | --- | --- |
| 0 | `ok` | done |
| 1 | `failed` | a check, a push, or a run that ended without a result |
| 2 | `usage` | bad arguments, an invalid `specs/jsdd.yml`, an unknown profile, or a doctor FIX |
| 3 | `nothing_to_do` | the queue is empty, or the loop takes no more specs |
| 4 | `parked` | parked, or a run on a parked spec |
| 5 | `budget_spent` | the wall-time budget is spent |
| 6 | `claim_lost` | another session holds the claim |
| 7 | `remote_unreachable` | the claims remote, or the push or fetch, failed |

## The run result

`run-result.json` sits beside `run-report.md` in the spec folder and is committed on the run branch. It is the record a script reads; the run report stays the record a person reads. jsdd writes it from what is on disk, never the model:

- `/jsdd:auto` runs `jsdd run result <ID> --write` before its last commit
- `jsdd run end <ID>` writes it if it is still missing (`--outcome <outcome>` says how the run ended)
- `jsdd auto run` writes it after a crash, and adds the session's cost

```json
{ "schema": "jsdd.run-result/1", "spec": "004", "runs": [
  { "n": 1, "mode": "autopilot", "profile": "cloud", "session": "6f1c…",
    "outcome": "parked", "gate": "spec.clarify", "reason": "Which currency…",
    "branch": "autopilot/004-export", "base": "origin/main", "status": "planned",
    "tasks": { "ticked": 3, "total": 6 }, "commits": 5, "assumed": ["AS-03"],
    "started": "2026-11-12T02:00:00Z", "ended": "2026-11-12T03:41:00Z",
    "claude": { "cost_usd": 3.41, "turns": 212, "is_error": false, "session_id": "6f1c…" } } ] }
```

- **`outcome`** is one of `done`, `merged`, `parked`, `budget`, `failed`, or `noop` (nothing committed beyond the spec).
- **How `outcome` is decided.** Without `--outcome`: the spec is `done` → `done`, unless it is a feature with no fresh pass of the full suite (`jsdd suite <ID> --check`), which is `failed` with `reason` saying why; it has `parked:` → `parked`; the run's wall time is spent → `budget`; no commits beyond the spec → `noop`; otherwise `failed`.
- **What the other fields hold.** `commits` counts the branch's commits since the main branch. `assumed` lists the Assumed rows in `docs/decisions.md` whose Spec column names the spec.
- **One entry per session.** Writing again from the same session updates its entry and keeps its outcome. A later run on the same spec adds `"n": 2`.
- **No pull request URL in the file.** It is committed before the pull request exists. `jsdd run result <ID> --json` looks the URL up with `gh`.
- **The loop.** `jsdd run result --loop --write` (or `jsdd run end --loop`) writes `specs/runs/<date>-<n>.json` next to the loop report, with the specs the loop took and how each ended.

## Events

With `JSDD_EVENTS=<file>`, every jsdd command that changes state appends one JSON line:

```json
{"ts":"2026-11-12T02:14:07Z","session":"6f1c…","event":"task.done","spec":"004","task":"T3","check":"passed"}
```

| Event | Fields |
| --- | --- |
| `run.start`, `run.end`, `run.result` | `spec`, `mode` or `outcome` |
| `loop.start`, `loop.next`, `loop.end`, `loop.result` | `spec`, `taken`, `file` |
| `claim`, `release` | `spec`, `task` |
| `task.done`, `ac.done` | `spec`, `task` or `ac`, `check` (`passed` or `manual`) |
| `freeze` | `spec`, `tasks` |
| `park`, `unpark` | `spec`, `gate`, `reason` |
| `suite` | `spec`, `result` (`pass` or `fail`), `exit`, `seconds` |
| `session.start`, `session.end`, `pr`, `pr.draft` (from `jsdd auto run`) | `spec`, `prompt`, `exit`, `cost_usd`, `url`, `reason` |

Every transition in a run goes through the jsdd CLI, so the file is a full log of the run. `jsdd auto run` turns events on for its own runs and puts the file in its run folder.

## `jsdd auto run`

```
jsdd auto run [<ID> | --loop] [--worktree] [--json] [-- <claude flags>]
```

1. **Check.** Fetch `origin`'s branches and the claims, then run `jsdd auto doctor --unattended`. Any FIX exits 2 before a session starts. The unattended checks are:
   - Claude Code is installed
   - `CLAUDE_CODE_OAUTH_TOKEN` or `ANTHROPIC_API_KEY` is set
   - `JSDD_SESSION_ID` is set (the runner sets it)
   - jq is installed
   - a git identity is set
   - claims are remote, and a probe can push and delete a ref under `refs/sdd-claims/`
   - `origin` is set and `gh` works, unless `pr.open` parks
   - the permission mode passed after `--` won't prompt
   - a test command is set (`test_command` in `specs/jsdd.yml`, or the constitution's Test command), which this check needs in every session, not only unattended ones
2. **Pick.** Take the given ID, or the first spec in `jsdd auto queue`. With none, exit 3 within seconds. A given ID whose frontmatter is invalid exits 1 before step 1, with its problems in the message (`errors[].message` with `--json`).
3. **Run.** `claude -p "/jsdd:auto <ID>" --session-id <uuid> --output-format stream-json --verbose <your flags>`, with `SDD_MODE`, `SDD_CLAIMS`, `JSDD_SESSION_ID`, `JSDD_EVENTS`, and `JSDD_OUTPUT=text` exported. `SDD_CONTEXT` and `SDD_LIGHT_MODEL` reach it when you set them. The runner also sets `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` to `wall_time_hours`, unless you set it: `claude -p` otherwise stops a helper that works in the background for more than 10 minutes, and its work is lost. Set it yourself when you start `/jsdd:auto` with `claude -p` directly. `JSDD_CLAUDE` names another command to run instead of `claude`; the scenario tests use a stub.
4. **Reconcile.** If the run is still open when the session exits, write its result (`failed` when the session failed and nothing better is on disk), and end it. Then commit the spec folder as `[<ID>] Run result` and push the branch, never with `--force` and never the main branch. If the branch has a pull request ready for review and `jsdd pr <ID> --ready` fails (the spec is not done, is parked, or has no fresh pass of the full suite), turn it back into a draft with `gh pr ready --undo`.
5. **Exit** with the outcome's code: `done`, `merged`, and `noop` 0; `parked` 4; `budget` 5; `failed` 1.

The session's stream and events are kept under `.git/jsdd-runs/<session>/`.

- **`--loop`** runs `/jsdd:auto` with no ID, in autonomous mode, and ends with the loop's result. It exits 1 if any spec failed.
- **`--worktree`** runs in a new worktree from the main branch, so a laptop's cron never touches a checkout in use. The worktree is removed afterwards unless it holds work that isn't pushed.
- **The runner never picks a permission mode** (the kit never changes permission settings). Pass `--permission-mode` after `--`. Use `bypassPermissions` only in a container or VM.

### Examples

A cron line on a machine where the project is checked out:

```bash
0 2 * * * cd ~/src/app && SDD_PROFILE=cloud jsdd auto run --worktree -- --permission-mode acceptEdits >>~/jsdd-cron.log 2>&1
```

A scheduled GitHub Actions job:

```yaml
- run: npm install -g @anthropic-ai/claude-code@2.1.314
- run: claude plugin install jsdd   # or let .claude/settings.json install it
- run: |
    git config user.name "jsdd bot"; git config user.email "jsdd-bot@users.noreply.github.com"
    SDD_PROFILE=cloud jsdd auto run --json -- --permission-mode bypassPermissions > run.json || code=$?
    jq . run.json; [ "${code:-0}" -eq 3 ] && exit 0; exit "${code:-0}"
  env:
    CLAUDE_CODE_OAUTH_TOKEN: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
    GH_TOKEN: ${{ secrets.JSDD_TOKEN }}
```

Pin the Claude Code version you tested. The runner relies on `-p`, `--session-id`, and the `stream-json` result event.

## The core tarball

Each GitHub release has `jsdd-core-vX.Y.Z.tar.gz` attached. It holds the kit's core, the part every client shares, at the top level:

```text
LICENSE
bin/jsdd
skills/
templates/
starters/
```

Tools that bundle the kit, rather than install the Claude Code plugin, pin a release by this file's `sha256` digest (`gh release view vX.Y.Z --json assets`) and use nothing else. The layout is part of the contract, like the JSON schemas: a change to it is a breaking change.

Each `skills/<name>/SKILL.md` in it has frontmatter the [Agent Skills format](https://agentskills.io/specification) accepts: the argument hint the repository keeps at the top level (where Claude Code reads it) is under `metadata` as `argument-hint`, double-quoted. Nothing else in the file differs from the repository. The tarball is built from a commit of its own with that change, so the commit ID `git archive` records in it is not the release commit's.

A copy of these folders works on its own:

- `bin/jsdd version` (or `--json`) reports the release, with no plugin manifest and outside any project. Check it against the versions you support at startup.
- `bin/jsdd template <name>` prints a template from `templates/` (`spec`, `plan`, `tasks`, `verify-report`, …). In a project it points the template's paths at the project's docs folder. An unknown name exits 2 and lists the known ones.
- `bin/jsdd starter <name>` prints a starter from `starters/` as `jsdd init` copies it: `constitution` (`specs/constitution.md`), `readme` (`specs/README.md`), `intent`, `requirements`, `decisions`, `backlog`, `plan`. In a project it points the starter's paths at the project's docs folder. An unknown name exits 2 and lists the known ones.
- Every other command works on the project it runs in, as with the plugin.
