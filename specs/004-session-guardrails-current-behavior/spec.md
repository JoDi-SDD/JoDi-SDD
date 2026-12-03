---
id: 004
title: "Session guardrails: current behavior"
type: baseline
status: done
phase: 0
depends_on: []
refs: ["PLAN.md: Baseline: Session guardrails", "FR-HOOK-01", "FR-HOOK-02", "FR-HOOK-03", "FR-HOOK-04", "FR-HOOK-05", "FR-HOOK-06", "FR-HOOK-07", "FR-HOOK-08", "FR-HOOK-09", "FR-HOOK-10", "FR-HOOK-11", "FR-HOOK-12", "FR-HOOK-13", "FR-HOOK-14"]
updated: 2026-12-03
---

# 004 · Session guardrails: current behavior

<!--
A baseline records what an area of an existing product already does, so the requirements it covers count as done
without being built again. It is written by /jsdd:baseline from a survey of the code, confirmed by the user, and
closed by /jsdd:verify once every acceptance criterion's check passes. It describes the code as it is today: a bug
found along the way is a finding (a BACKLOG item or a new spec), never a requirement here.
Progress counts the checkboxes in Acceptance criteria. Each is ticked only by `jsdd done 004 AC-n`, which runs its check.
-->

## Area

Session guardrails: the plugin's hooks that shape a Claude Code session. The session-start context (board, claims, notices, docs folder), the board refresh after an edit, the commit-message check, protection of run files, the AskUserQuestion block during a run, and the shared hook library.

Code: `hooks/{session-start,post-edit-status,pre-commit-message,protect-run-files,pre-ask-park}.sh`, `hooks/_lib.sh`, and `hooks/hooks.json`. The Stop hooks are already baselined: `stop-claims.sh` in FR-CLAIM-10 and `stop-autopilot.sh` in FR-AUTO-11; `pre-ask-park.sh` appears in FR-AUTO-17.

Prompted by PLAN.md Phase 0 "Baseline: Session guardrails", ahead of Phase 1: the commit-message check must accept commits for fix specs (FR-SPEC-20 to 23), and per-task subagents (FR-SPEC-24, 25) meet the hooks that match on the session ID.

## Current behavior

- **R1** (FR-HOOK-01) The plugin shall register `session-start.sh` on SessionStart; `pre-commit-message.sh` on PreToolUse for Bash, `protect-run-files.sh` for Edit and Write, and `pre-ask-park.sh` for AskUserQuestion; `post-edit-status.sh` on PostToolUse for Edit and Write; and `stop-autopilot.sh` and `stop-claims.sh` on Stop. (`hooks/hooks.json`)
- **R2** (FR-HOOK-02) When the checkout a hook works in (the edited file's for the board refresh, else the input `cwd`'s or `$CLAUDE_PROJECT_DIR`) has no `specs/constitution.md`, every hook shall exit 0 and print nothing. (`hooks/*.sh constitution guard`)
- **R3** (FR-HOOK-03) At session start in a set-up project, the hook shall print "Spec board (jsdd status):" with the board, then "Claims (jsdd claims):" with the claims, and exit 0. (`hooks/session-start.sh`)
- **R4** (FR-HOOK-04) When the docs folder is not `docs`, session start shall also print "Docs folder: <dir>/" and tell skills and agents to read `docs/<file>` as `<dir>/<file>`. (`hooks/session-start.sh; bin/jsdd cmd_paths`)
- **R5** (FR-HOOK-05) When `jsdd notices` prints anything, session start shall print a header asking Claude to tell the user each notice once, then the notices; `jsdd notices` prints the text of each notice (as `- <text>`) whose `notice_<id>` prints text and this clone has not seen, and records its id as seen in the git common dir when printed (nothing outside git). (`hooks/session-start.sh; bin/jsdd NOTICES, cmd_notices`)
- **R6** (FR-HOOK-06) When jq or a working Python 3 is missing, session start shall print a line naming the missing tools and saying the commit-message check and STATUS.md regeneration are off. (`hooks/session-start.sh; hooks/_lib.sh find_python`)
- **R7** (FR-HOOK-07) After an Edit or Write to `specs/NNN-*/spec.md` or `specs/NNN-*/tasks.md`, the hook shall run `jsdd status --write` in that file's checkout, discard its output, print "jsdd status --write failed" to stderr on failure, and exit 0. (`hooks/post-edit-status.sh`)
- **R8** (FR-HOOK-08) After an Edit or Write to `PLAN.md` or `<docs dir>/requirements.md` at its checkout's root, the hook shall regenerate the board in the same way, and ignore other files, such as `docs/intent.md` or another `requirements.md`. (`hooks/post-edit-status.sh`)
- **R9** (FR-HOOK-09) The commit-message check shall inspect a Bash command only when it runs `git` (with optional global options such as `-C`, `-c`, or `--git-dir`) then `commit`, at a line start or after a semicolon, ampersand, pipe, or opening parenthesis; it allows the command (exit 0) when the project is not set up, when the commit has `--no-edit`, when no Python 3 is found, or when no message is found. (`hooks/pre-commit-message.sh`)
- **R10** (FR-HOOK-10) For a commit command, the commit-message check shall take the message from the first non-blank line of the commit's heredoc body, else from the first line of the argument of its `--message`, `-m` (or letters ending in `m`, like `-am`), or `--message=...` option, splitting the command with shlex; a shlex error means no message. (`hooks/pre-commit-message.sh`)
- **R11** (FR-HOOK-11) The commit-message check shall accept a message that starts with `[meta]`, `[NNN]`, or `[NNN] Tn` (NNN exactly three digits) followed by a space or the end of the line, whatever the spec's type and whether or not it exists, and block any other with exit 2 and a stderr message giving examples and the message it got. (`hooks/pre-commit-message.sh`)
- **R12** (FR-HOOK-12) While `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), `protect-run-files.sh` shall block (exit 2, telling Claude to park) an Edit or Write to `specs/constitution.md`, `<docs dir>/intent.md`, `specs/jsdd.yml`, `specs/*/checks.lock`, or `specs/*/suite-result.txt`, with the path taken relative to the repository of the input `cwd`; it allows every other edit. (`hooks/protect-run-files.sh; bin/jsdd cmd_run active`)
- **R13** (FR-HOOK-13) `pre-ask-park.sh` shall block AskUserQuestion (exit 2, naming the session's runs and pointing to `jsdd park`) when the input has a `session_id`, the project is set up, and `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), in any mode, and allow it otherwise. (`hooks/pre-ask-park.sh`)
- **R14** (FR-HOOK-14) Every hook shall read its JSON input once from stdin and parse each field with `jq` (errors hidden, CRs removed; `file_path` has backslashes turned into slashes), and when jq is missing or the input is malformed, the fields shall be empty and the hook shall exit 0 and block nothing. (`hooks/_lib.sh`)

## Acceptance criteria

- [x] **AC-1** Given the plugin, when `hooks/hooks.json` is read, then each event, matcher, and script is as R1 says · check: manual: read `hooks/hooks.json` and confirm each event, matcher, and script → R1 · checked: Claude read hooks/hooks.json: SessionStart runs session-start.sh; PreToolUse matcher Bash runs pre-commit-message.sh, Edit|Write runs protect-run-files.sh, AskUserQuestion runs pre-ask-park.sh; PostToolUse Edit|Write runs post-edit-status.sh; Stop runs stop-autopilot.sh and stop-claims.sh; no MultiEdit, NotebookEdit, or Bash matcher for the edit hooks (2026-12-03)
- [x] **AC-2** The assertions at smoke.sh:39-44 pass (the `$CLAUDE_PROJECT_DIR` fallback and the board refresh's own guard untested) · check: `/bin/bash .github/scripts/smoke.sh` → R2
- [x] **AC-3** The assertions at smoke.sh:167-168; 12:182-183 (the claims section is untested) pass · check: `/bin/bash .github/scripts/smoke.sh` and `bash tests/scenarios/run.sh 12` → R3
- [x] **AC-4** The assertions at 12:184 pass · check: `bash tests/scenarios/run.sh 12` → R4
- [x] **AC-5** The assertions at 12:89-94, 141, 185 (the hook printing the header is untested) pass · check: `bash tests/scenarios/run.sh 12` → R5
- [x] **AC-6** The assertions at smoke.sh:169 (only that the line is absent when both are present) pass · check: `/bin/bash .github/scripts/smoke.sh` → R6
- [x] **AC-7** The assertions at smoke.sh:159-161 (spec.md untested) pass · check: `/bin/bash .github/scripts/smoke.sh` → R7
- [x] **AC-8** The assertions at smoke.sh:162-164; 12:168-174 (PLAN.md untested) pass · check: `/bin/bash .github/scripts/smoke.sh` and `bash tests/scenarios/run.sh 12` → R8
- [x] **AC-9** The assertions at smoke.sh:151-152 (a plain `git commit -m` is checked) and smoke.sh:39-44 (allowed when not set up) pass (global options, the separators, `--no-edit`, and no Python untested) · check: `/bin/bash .github/scripts/smoke.sh` → R9
- [x] **AC-10** The assertions at smoke.sh:151-152 (`-m` is read) pass (the heredoc, `--message`, `-am`, `--message=`, and the shlex error untested) · check: `/bin/bash .github/scripts/smoke.sh` → R10
- [x] **AC-11** The assertions at smoke.sh:151-153 (blocked with exit 2; `[003] T1` accepted) pass (`[meta]`, the stderr text, and `[NNN]` alone untested) · check: `/bin/bash .github/scripts/smoke.sh` → R11
- [x] **AC-12** The assertions at 06:67-70; 08:131, 135, 143; 11:109; 12:179-180 (only a non-zero exit is asserted) pass · check: `bash tests/scenarios/run.sh 06 08 11 12` → R12
- [x] **AC-13** The assertions at 09:84, 86-87 (exit 2 and the run list untested) pass · check: `bash tests/scenarios/run.sh 09` → R13
- [x] **AC-14** The assertions at smoke.sh:149-164 pass (malformed input, missing jq, and CR and backslash handling outside Windows CI untested) · check: `/bin/bash .github/scripts/smoke.sh` → R14

## Findings

### Questions for the owner (current behavior)

- **Q1 The `-m` scan reads the whole command (R10).** The check looks for `-m` in every token, not only after `commit`, so `python3 -m pytest && git commit -m "[003] T1 x"` reads "pytest" as the message and blocks a valid commit; and the first heredoc anywhere is taken as the message, even one that is not the commit's. Owner: a bug; the check should read only the arguments after the matched `commit` (and its heredoc). R10 records the commit's own message; the whole-command scan went to BACKLOG.md "Next".
- **Q2 `--no-edit` anywhere skips the check (R9).** `git merge --no-edit x && git commit -m "bad"` is allowed. Owner: a bug; only `--no-edit` among the commit's own arguments (meant for `--amend`) should skip it. R9 records the commit's own `--no-edit`; the whole-command skip went to BACKLOG.md "Next".
- **Q3 Free text after `[NNN] ` is accepted (R11).** `[003] AC-2` and `[003] Tfoo` pass. Owner: intended, since `[003] Close spike` and the baseline commits rely on free text after the ID. Recorded in R11.
- **Q4 Edits outside Edit and Write are not guarded (R1, R12).** A run can change protected files with MultiEdit, NotebookEdit, or Bash (`sed -i`, `>`), and those edits do not refresh the board. Owner: add MultiEdit and NotebookEdit to the matchers; Bash writes stay covered by review. Went to: BACKLOG.md "Next".
- **Q5 The commit-message rule lives only in the hook.** The constitution says rules have one implementation, in `bin/jsdd`, but the commit format is implemented only in `pre-commit-message.sh` (Python, allowed by DEC-02), so the MCP channel cannot reuse it. Owner: a known exception for now. Went to: `docs/product/decisions.md` DEC-02, and BACKLOG.md "Next" (a `jsdd` command if the MCP channel needs the rule).

### For the Phase 1 plans

The owner accepted each suggestion; they went to the BACKLOG ND lines named.

- **P1 Fix specs and commit messages (ND-01).** The check accepts any three-digit ID of any type, so fix specs committing as `[NNN] ...` need no hook change unless they get a different ID form. Suggested: keep one ID space.
- **P2 Subagents and the run hooks (ND-03).** `protect-run-files.sh` and `pre-ask-park.sh` match on the input `session_id`. Suggested: a subagent's edits and questions should be blocked like the coordinator's; confirm that Claude Code passes the parent's `session_id` to hooks fired in a subagent (under `jsdd auto run`, `JSDD_SESSION_ID` already makes this hold).

### Other findings

- **Commands the check misses.** `env X=1 git commit`, `GIT_AUTHOR_DATE=... git commit`, and `/usr/bin/git commit` are not detected, and a message from `-F <file>` or the editor is never checked. Went to: BACKLOG.md "Next".
- **Protected files in another checkout.** `protect-run-files.sh` takes the path relative to the repository of `cwd`, not the file's own checkout, so a protected file in another worktree, or under a path that resolves differently (on macOS, `/var` and `/private/var`), is not protected. Went to: BACKLOG.md "Next".
- **The missing-tools line overstates.** With only Python missing, it still says STATUS.md regeneration is off, which needs only jq. Went to: BACKLOG.md "Next".
- **Notices are marked seen when printed,** whether or not Claude passes them on (`jsdd notices --all` shows them again). Went to: BACKLOG.md "Next".
- **The board refresh matches nested spec folders** (for example under test fixtures), and the requirements path ignores `SDD_REQUIREMENTS`, which `bin/jsdd` honors; outside git, the refresh runs in `$CLAUDE_PROJECT_DIR` whatever the file's location. Went to: BACKLOG.md "Next".
- **`JSDD_SESSION_ID` wins over the hook input.** The run hooks match `$JSDD_SESSION_ID` when it is set (as under `jsdd auto run`), not the input's `session_id`. Recorded in R12 and R13; ND-03 relies on it. Went to: BACKLOG.md ND-03.
- **Untested:** the claims section at session start; the missing-tools line; the notice header in the hook; `--no-edit`; running without Python or jq; PLAN.md and spec.md edits; `--message`, `-am`, `--message=`; the blocked commit's stderr text; exit 2 from the run hooks; the Windows path handling outside Windows CI; global options and separators in commit detection; heredoc messages and `[meta]` acceptance (smoke.sh:154-156 passes whether or not the message is read); malformed hook input. Went to: BACKLOG.md "Next".

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | Manual, Claude: `hooks/hooks.json` registers each hook as R1 says; no MultiEdit, NotebookEdit, or Bash matcher for the edit hooks |
| AC-2 | pass | `smoke.sh`: pass |
| AC-3 | pass | `smoke.sh`: pass; `run.sh 12`: 1 ok |
| AC-4 | pass | `run.sh 12`: 1 ok |
| AC-5 | pass | `run.sh 12`: 1 ok |
| AC-6 | pass | `smoke.sh`: pass |
| AC-7 | pass | `smoke.sh`: pass |
| AC-8 | pass | `smoke.sh`: pass; `run.sh 12`: 1 ok |
| AC-9 | pass | `smoke.sh`: pass |
| AC-10 | pass | `smoke.sh`: pass |
| AC-11 | pass | `smoke.sh`: pass |
| AC-12 | pass | `run.sh 06 08 11 12`: 4 ok |
| AC-13 | pass | `run.sh 09`: 1 ok |
| AC-14 | pass | `smoke.sh`: pass |

## Changelog

- 2026-12-03 Created.
- 2026-12-03 Current behavior confirmed by the owner (14 rows, FR-HOOK-01 to 14); Q1 to Q5 and P1, P2 answered as suggested. Ready for `/jsdd:verify 004`.
- 2026-12-03 Verify review: R1, R2, R5, R12, R13, R14 reworded to match the code (rows FR-HOOK-01, 02, 05, 12, 13, 14); AC-2, AC-9, AC-10, AC-11, AC-14 cite the lines that assert them; DEC-02 corrected (the hooks need jq); test gaps added to BACKLOG. All 14 criteria pass.
- 2026-12-03 Closed: verified, rows FR-HOOK-01 to 14 merged into `docs/product/capabilities/hook.md`.
