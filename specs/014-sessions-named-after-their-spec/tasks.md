# 014 · Tasks: Sessions named after their spec

Every task that changes `bin/jsdd`, a hook, or a script also passes `shellcheck -S warning` on it, as CI runs it. Text in `bin/jsdd` names no client, hook, or plugin (P3).

## Tasks

- [x] **T1** See whether the desktop app takes a hook's title over its automatic name → AC-6, AC-9
  - files: `specs/014-sessions-named-after-their-spec/tasks.md` (Evidence)
  - refs: "The hook", "What the probes showed (2026-12-25)", "Risks and unknowns", D3, D5
  - check: manual: the owner opened normal desktop sessions with a test hook, and Evidence records what the session list showed in each of the three cases, with the versions
  - Ask the owner before touching the installed plugin. Then add a test hook to its `hooks/hooks.json` that acts only in this repository's worktrees, keep a copy of the file, and restore it right after; compare checksums.
  - The three cases, in sessions the owner opens from the app and does not name: the hook's title on the first prompt; on a later prompt, over the automatic name; and on a prompt after the owner renamed the session, whose name must stay. Also record `CLAUDE_CODE_ENTRYPOINT`, and what Claude Code's own record holds after the rename. Compare the environment and input of a `claude` started from a shell inside an app session.
  - If the app keeps its automatic name in the second case, or the owner's name is lost in the third, stop here: release the spec and take the result to the specify skill.
  - checked: the owner opened the desktop sessions and saw all three cases as expected; Claude compared the hook's log and the app's records (2026-12-25) (2026-12-25)

- [x] **T2** Add `jsdd session-title` and the `session_names` setting → AC-2, AC-3, AC-7, AC-12
  - files: `bin/jsdd` (`cmd_session_title`, the claims loop shared with `cmd_claims`, `config_errors`, `usage`, `main`), `tests/scenarios/22-session-names.sh` (new), `tests/scenarios/lib.sh` (unset `SDD_SESSION_NAMES`)
  - refs: "`jsdd session-title [<ID>]`", "The `session_names` setting", "Test strategy", D1, D4
  - check: `bash tests/scenarios/run.sh 22`
  - Test first. Also run scenarios 05 and 17, which cover the settings check and `claims --mine`.

- [x] **T3** Add the hook that names the session → AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-11
  - files: `hooks/name-session.sh` (new), `hooks/hooks.json`, `tests/scenarios/22-session-names.sh`, `.github/scripts/smoke.sh`
  - refs: "The hook", "What the probes showed (2026-12-25)", "Test strategy", D1, D2, D3, D5
  - check: `bash tests/scenarios/run.sh 22`
  - Test first, with hook input shaped like the probes'. Unset `CLAUDE_CODE_ENTRYPOINT` in the scenario: a session in the desktop app has it set.
  - Also run `/bin/bash .github/scripts/smoke.sh` and `claude plugin validate .`, as CI does.

- [x] **T4** Describe session names in the documentation → AC-10
  - files: `starters/specs/README.md`, `specs/README.md`, `docs/machine-output.md`, `CONTRIBUTING.md`, `CHANGELOG.md`, `specs/constitution.md` (the scenario count), `tests/scenarios/22-session-names.sh`
  - refs: "Documentation", "`jsdd session-title [<ID>]`", "The `session_names` setting", "The hook", "Risks and unknowns"
  - check: `bash tests/scenarios/run.sh 22`
  - Test first: the scenario looks for each point R10 lists in the guide. Leave the versions and apps for T5 to confirm, and write what T1 saw.

- [x] **T5** See the finished hook name sessions in a terminal and in the desktop app → AC-6, AC-9
  - files: `specs/014-sessions-named-after-their-spec/tasks.md` (Evidence), `starters/specs/README.md` and `specs/README.md` (the versions checked)
  - refs: "The hook", "Documentation", "Test strategy", "Risks and unknowns"
  - check: manual: with the finished hook, the session list showed the spec's ID and title in a terminal and in the desktop app, a name the owner set stayed in both, and Evidence records each with the versions
  - In a terminal, load this checkout with `--plugin-dir` (done for the `claude -p` checks; the owner's terminal check used the installed plugin, which held the same hook and `bin/jsdd`). In the desktop app, ask the owner before putting this checkout's hook and `bin/jsdd` into the installed plugin, and restore both after, as in T1.
  - checked: JoDi27 saw the names in the terminal and desktop session lists on 2026-12-28; Claude compared them with the title records (2026-12-28)

### A1 · Follow-up from verify round 1

- [x] **T6** Test that a shortened ID names nothing → AC-4 (A1/G1)
  - files: `tests/scenarios/22-session-names.sh`
  - refs: "The hook", "A1 · Verify round 1 (2026-12-28)"
  - check: `bash tests/scenarios/run.sh 22`
  - Use `/jsdd:implement 3`, since spec 003 exists there. See the test fail with a hook that accepts one to three digits, then put the hook back. (Seen failing that way, 2026-12-28.)

- [x] **T7** Read the prompt in time that does not grow with the square of its length → AC-2 (A1/G2)
  - files: `hooks/name-session.sh`, `tests/scenarios/22-session-names.sh`
  - refs: "The hook", "A1 · Verify round 1 (2026-12-28)", A1-2
  - check: `bash tests/scenarios/run.sh 22`
  - Use only functions that jq 1.6 has: `json` hides jq's errors, so a missing one would lose the ID without a message.
  - Test first: a 400 KB block before the command, written to the hook's stdin and never passed as an argument (Linux and Windows limit those).

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 22`: "hooks.json registers the prompt hook, and every other hook as before" compares the exact list of event, matcher, and script |
| AC-2 | pass | `bash tests/scenarios/run.sh 22`: "a kit command with a spec ID names the session": all seven skills, a title with quotes and a backslash, and `<system-reminder>` blocks before the command. "a very large block before the command does not hold the prompt up" (T7): 400 KB, 47 s with the old code, under a second in round 2 |
| AC-3 | pass | `bash tests/scenarios/run.sh 22`: "with no ID, it is the spec the session holds a claim on" and "a claim names the session on its next prompt, and the ID in a command wins" |
| AC-4 | pass | `bash tests/scenarios/run.sh 22`: "prose, other commands, and an ID no spec has do not", with `/jsdd:implement 3` while spec 003 exists (T6: seen failing with a hook that accepts short IDs) |
| AC-5 | pass | `bash tests/scenarios/run.sh 22`: "a session is named once": another spec, the same spec, and any prompt after the claim is released |
| AC-6 | pass | `bash tests/scenarios/run.sh 22`: "in a terminal, a title the person set stays". Manual, seen by the owner: 2026-12-25, test hook in the installed plugin, Claude Code 2.1.358, app 20.3155.1: the owner renamed a session "My own name" and sent another prompt; the hook gave its title again ("014 hook title 3"), and the owner saw "My own name" stay in the session list. The app's record says `titleSource: user`. Claude Code's own record holds the hook's title, so its session picker in a terminal may show that one. **T5**, 2026-12-28, the finished hook and this branch's `bin/jsdd` in the installed plugin (originals restored after, checksums matched). Terminal, Claude Code 2.1.358: the owner renamed the session "My Terminal name", then sent `/jsdd:implement 012`; the owner saw the name stay, and the record says `by: user`. Desktop app 20.3155.1, Claude Code 2.1.358: the owner renamed a session "My app name", then sent `/jsdd:implement 013`; the name stayed (`titleSource: user`, and Claude Code's own record holds it too). In both, the hook had already named the session. The case where it had not: `claude -p --name "Release prep"` (2.1.332, `--plugin-dir`), then `/jsdd:verify 003`: only "Release prep" in the transcript. |
| AC-7 | pass | `bash tests/scenarios/run.sh 22`: "a setting turns naming off: the variable, then git config, then specs/jsdd.yml" and "turned off, it names nothing, and works again when turned on" |
| AC-8 | pass | `bash tests/scenarios/run.sh 22`: "anything it cannot work with leaves the prompt and the title alone": not set up, no jq, malformed input, and also an unwritable marker; `/jsdd:implement 999` in the AC-4 step. Each exits 0 and prints nothing |
| AC-9 | pass | Manual, seen by the owner: 2026-12-25, same setup, sessions the owner opened and did not name: on the first prompt the list showed "014 hook title 1" (the app's own "Title probe" is in its previous titles); on a second prompt, "014 hook title 2" replaced the automatic "Reply only OK". Hook input: `CLAUDE_CODE_ENTRYPOINT=claude-desktop`, `session_title` empty on the first prompt and the automatic name on the second. The first prompt began with a `<system-reminder>` block. A `claude` started from a shell inside an app session has the same entrypoint and input fields; only `CLAUDE_CODE_EXECPATH` and `CLAUDE_EFFORT` were extra in its environment, no documented signal, so the exception in the spec's Scope stays. **T5**, 2026-12-28, same setup as AC-6's T5, the owner looked at the session lists. Terminal, Claude Code 2.1.332: `/jsdd:implement 013` gave "013 A fresh context for each task" in `claude --resume`. Desktop app 20.3155.1, Claude Code 2.1.358: `/jsdd:implement 013` as the first message gave "013 A fresh context for each task" (over the app's "Implement 013"); `reply only ok`, then `/jsdd:implement 012`, gave "012 Specs checked on commit and in CI" (over "Reply only"). The app's records agree. |
| AC-10 | pass | `bash tests/scenarios/run.sh 22`: "the workflow guide says how sessions are named", and both guides read by the reviewer against R10 |
| AC-11 | pass | `bash tests/scenarios/run.sh 22`: "in the desktop app, its automatic name is replaced, once" |
| AC-12 | pass | `bash tests/scenarios/run.sh 22`: "a wrong value in specs/jsdd.yml is named with its line": exit 2, with the line, the value, and the allowed values |
