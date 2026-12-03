# Session guardrails (FR-HOOK)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-HOOK-01 · The plugin shall register `session-start.sh` on SessionStart; `pre-commit-message.sh` on PreToolUse for Bash, `protect-run-files.sh` for Edit and Write, and `pre-ask-park.sh` for AskUserQuestion; `post-edit-status.sh` on PostToolUse for Edit and Write; and `stop-autopilot.sh` and `stop-claims.sh` on Stop.

Last changed: 004 (2026-12-03)

- The plugin shall register `session-start.sh` on SessionStart; `pre-commit-message.sh` on PreToolUse for Bash, `protect-run-files.sh` for Edit and Write, and `pre-ask-park.sh` for AskUserQuestion; `post-edit-status.sh` on PostToolUse for Edit and Write; and `stop-autopilot.sh` and `stop-claims.sh` on Stop. (`hooks/hooks.json`)

**Proven by:** AC-1: manual check, recorded in spec 004 Evidence

## FR-HOOK-02 · When the checkout a hook works in (the edited file's for the board refresh, else the input `cwd`'s or `$CLAUDE_PROJECT_DIR`) has no `specs/constitution.md`, every hook shall exit 0 and print nothing.

Last changed: 004 (2026-12-03)

- When the checkout a hook works in (the edited file's for the board refresh, else the input `cwd`'s or `$CLAUDE_PROJECT_DIR`) has no `specs/constitution.md`, every hook shall exit 0 and print nothing. (`hooks/*.sh constitution guard`)

**Proven by:** AC-2: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-03 · At session start in a set-up project, the hook shall print "Spec board (jsdd status):" with the board, then "Claims (jsdd claims):" with the claims, and exit 0.

Last changed: 004 (2026-12-03)

- At session start in a set-up project, the hook shall print "Spec board (jsdd status):" with the board, then "Claims (jsdd claims):" with the claims, and exit 0. (`hooks/session-start.sh`)

**Proven by:** AC-3: `/bin/bash .github/scripts/smoke.sh` and `bash tests/scenarios/run.sh 12`

## FR-HOOK-04 · When the docs folder is not `docs`, session start shall also print "Docs folder: <dir>/" and tell skills and agents to read `docs/<file>` as `<dir>/<file>`.

Last changed: 004 (2026-12-03)

- When the docs folder is not `docs`, session start shall also print "Docs folder: <dir>/" and tell skills and agents to read `docs/<file>` as `<dir>/<file>`. (`hooks/session-start.sh; bin/jsdd cmd_paths`)

**Proven by:** AC-4: `bash tests/scenarios/run.sh 12`

## FR-HOOK-05 · When `jsdd notices` prints anything, session start shall print a header asking Claude to tell the user each notice once, then the notices; `jsdd notices` prints the text of each notice (as `- <text>`) whose `notice_<id>` prints text and this clone has not seen, and records its id as seen in the git common dir when printed (nothing outside git).

Last changed: 004 (2026-12-03)

- When `jsdd notices` prints anything, session start shall print a header asking Claude to tell the user each notice once, then the notices; `jsdd notices` prints the text of each notice (as `- <text>`) whose `notice_<id>` prints text and this clone has not seen, and records its id as seen in the git common dir when printed (nothing outside git). (`hooks/session-start.sh; bin/jsdd NOTICES, cmd_notices`)

**Proven by:** AC-5: `bash tests/scenarios/run.sh 12`

## FR-HOOK-06 · When jq or a working Python 3 is missing, session start shall print a line naming the missing tools and saying the commit-message check and STATUS.md regeneration are off.

Last changed: 004 (2026-12-03)

- When jq or a working Python 3 is missing, session start shall print a line naming the missing tools and saying the commit-message check and STATUS.md regeneration are off. (`hooks/session-start.sh; hooks/_lib.sh find_python`)

**Proven by:** AC-6: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-07 · After an Edit or Write to `specs/NNN-*/spec.md` or `specs/NNN-*/tasks.md`, the hook shall run `jsdd status --write` in that file's checkout, discard its output, print "jsdd status --write failed" to stderr on failure, and exit 0.

Last changed: 004 (2026-12-03)

- After an Edit or Write to `specs/NNN-*/spec.md` or `specs/NNN-*/tasks.md`, the hook shall run `jsdd status --write` in that file's checkout, discard its output, print "jsdd status --write failed" to stderr on failure, and exit 0. (`hooks/post-edit-status.sh`)

**Proven by:** AC-7: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-08 · After an Edit or Write to `PLAN.md` or `<docs dir>/requirements.md` at its checkout's root, the hook shall regenerate the board in the same way, and ignore other files, such as `docs/intent.md` or another `requirements.md`.

Last changed: 004 (2026-12-03)

- After an Edit or Write to `PLAN.md` or `<docs dir>/requirements.md` at its checkout's root, the hook shall regenerate the board in the same way, and ignore other files, such as `docs/intent.md` or another `requirements.md`. (`hooks/post-edit-status.sh`)

**Proven by:** AC-8: `/bin/bash .github/scripts/smoke.sh` and `bash tests/scenarios/run.sh 12`

## FR-HOOK-09 · The commit-message check shall inspect a Bash command only when it runs `git` (with optional global options such as `-C`, `-c`, or `--git-dir`) then `commit`, at a line start or after a semicolon, ampersand, pipe, or opening parenthesis; it allows the command (exit 0) when the project is not set up, when the commit has `--no-edit`, when no Python 3 is found, or when no message is found.

Last changed: 004 (2026-12-03)

- The commit-message check shall inspect a Bash command only when it runs `git` (with optional global options such as `-C`, `-c`, or `--git-dir`) then `commit`, at a line start or after a semicolon, ampersand, pipe, or opening parenthesis; it allows the command (exit 0) when the project is not set up, when the commit has `--no-edit`, when no Python 3 is found, or when no message is found. (`hooks/pre-commit-message.sh`)

**Proven by:** AC-9: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-10 · For a commit command, the commit-message check shall take the message from the first non-blank line of the commit's heredoc body, else from the first line of the argument of its `--message`, `-m` (or letters ending in `m`, like `-am`), or `--message=...` option, splitting the command with shlex; a shlex error means no message.

Last changed: 004 (2026-12-03)

- For a commit command, the commit-message check shall take the message from the first non-blank line of the commit's heredoc body, else from the first line of the argument of its `--message`, `-m` (or letters ending in `m`, like `-am`), or `--message=...` option, splitting the command with shlex; a shlex error means no message. (`hooks/pre-commit-message.sh`)

**Proven by:** AC-10: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-11 · The commit-message check shall accept a message that starts with `[meta]`, `[NNN]`, or `[NNN] Tn` (NNN exactly three digits) followed by a space or the end of the line, whatever the spec's type and whether or not it exists, and block any other with exit 2 and a stderr message giving examples and the message it got.

Last changed: 004 (2026-12-03)

- The commit-message check shall accept a message that starts with `[meta]`, `[NNN]`, or `[NNN] Tn` (NNN exactly three digits) followed by a space or the end of the line, whatever the spec's type and whether or not it exists, and block any other with exit 2 and a stderr message giving examples and the message it got. (`hooks/pre-commit-message.sh`)

**Proven by:** AC-11: `/bin/bash .github/scripts/smoke.sh`

## FR-HOOK-12 · While `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), `protect-run-files.sh` shall block (exit 2, telling Claude to park) an Edit or Write to `specs/constitution.md`, `<docs dir>/intent.md`, `specs/jsdd.yml`, `specs/*/checks.lock`, or `specs/*/suite-result.txt`, with the path taken relative to the repository of the input `cwd`; it allows every other edit.

Last changed: 004 (2026-12-03)

- While `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), `protect-run-files.sh` shall block (exit 2, telling Claude to park) an Edit or Write to `specs/constitution.md`, `<docs dir>/intent.md`, `specs/jsdd.yml`, `specs/*/checks.lock`, or `specs/*/suite-result.txt`, with the path taken relative to the repository of the input `cwd`; it allows every other edit. (`hooks/protect-run-files.sh; bin/jsdd cmd_run active`)

**Proven by:** AC-12: `bash tests/scenarios/run.sh 06 08 11 12`

## FR-HOOK-13 · `pre-ask-park.sh` shall block AskUserQuestion (exit 2, naming the session's runs and pointing to `jsdd park`) when the input has a `session_id`, the project is set up, and `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), in any mode, and allow it otherwise.

Last changed: 004 (2026-12-03)

- `pre-ask-park.sh` shall block AskUserQuestion (exit 2, naming the session's runs and pointing to `jsdd park`) when the input has a `session_id`, the project is set up, and `jsdd run active` lists a run or loop for this session (`$JSDD_SESSION_ID` when set, else the input's `session_id`), in any mode, and allow it otherwise. (`hooks/pre-ask-park.sh`)

**Proven by:** AC-13: `bash tests/scenarios/run.sh 09`

## FR-HOOK-14 · Every hook shall read its JSON input once from stdin and parse each field with `jq` (errors hidden, CRs removed; `file_path` has backslashes turned into slashes), and when jq is missing or the input is malformed, the fields shall be empty and the hook shall exit 0 and block nothing.

Last changed: 004 (2026-12-03)

- Every hook shall read its JSON input once from stdin and parse each field with `jq` (errors hidden, CRs removed; `file_path` has backslashes turned into slashes), and when jq is missing or the input is malformed, the fields shall be empty and the hook shall exit 0 and block nothing. (`hooks/_lib.sh`)

**Proven by:** AC-14: `/bin/bash .github/scripts/smoke.sh`

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 004 | FR-HOOK-01 | adds |
| 2026-12-03 | 004 | FR-HOOK-02 | adds |
| 2026-12-03 | 004 | FR-HOOK-03 | adds |
| 2026-12-03 | 004 | FR-HOOK-04 | adds |
| 2026-12-03 | 004 | FR-HOOK-05 | adds |
| 2026-12-03 | 004 | FR-HOOK-06 | adds |
| 2026-12-03 | 004 | FR-HOOK-07 | adds |
| 2026-12-03 | 004 | FR-HOOK-08 | adds |
| 2026-12-03 | 004 | FR-HOOK-09 | adds |
| 2026-12-03 | 004 | FR-HOOK-10 | adds |
| 2026-12-03 | 004 | FR-HOOK-11 | adds |
| 2026-12-03 | 004 | FR-HOOK-12 | adds |
| 2026-12-03 | 004 | FR-HOOK-13 | adds |
| 2026-12-03 | 004 | FR-HOOK-14 | adds |
