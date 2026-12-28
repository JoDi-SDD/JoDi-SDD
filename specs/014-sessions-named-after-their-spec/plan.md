# 014 · Plan: Sessions named after their spec

## Approach

A new command, `jsdd session-title [<ID>]`, prints the title for the session's spec, or nothing. It holds the rules any client could use: which spec the session is on, what its title looks like, and whether naming is on. A new plugin hook, `hooks/name-session.sh` on UserPromptSubmit, reads the spec ID from the prompt, decides whether this session may still be named, and hands the printed title to Claude Code. How the desktop app treats a hook's title is only partly known, so T1 checks it live before anything is built.

## What the probes showed (2026-12-25)

| Probe | Result |
| --- | --- |
| Claude Code 2.1.332, `-p`, a prompt hook returning `hookSpecificOutput.sessionTitle` | The title is stored as a custom title, and the next prompt's hook input has it in `session_title`. A blocked prompt sets none. |
| The `prompt` field | The text as typed (`/hk:go 014`), before the command is expanded. In the desktop app it can start with one or more `<system-reminder>…</system-reminder>` blocks. |
| Hook environment | `CLAUDE_CODE_ENTRYPOINT` is `claude-desktop` in the app. It is also inherited by a `claude` started from a shell inside an app session. |
| 14 recent desktop sessions | Each has a custom title written by the app during the first turn. |
| The plugin's hook in the desktop app (2.1.358), in a session whose name a tool had set | The hook ran and its title was stored, but the app kept its own name in the list. |
| The app's code, read and not run | A title from the engine is ignored when the app's name was set by the person or a tool, and taken when that name is automatic. |

Claude Code documentation (hooks reference) and changelog, read 2026-12-25: `sessionTitle` on UserPromptSubmit since 2.1.94; `session_title` is in the input only when the session has a custom title, and a title Claude Code generated itself is not one. `CLAUDE_CODE_ENTRYPOINT` was not found in the changelog and is treated as undocumented.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P2 Plain Markdown and one script | The rules are in `bin/jsdd`: bash 3.2 and awk, no jq. The hook needs jq, as every hook does (DEC-02). |
| P3 The core never names a channel | `jsdd session-title` and the `session_names` setting speak of "the session", and name no client, hook, or plugin. The skills do not change. The starter guide's new section describes the feature under "In Claude Code", as its Automation section does. The hook calls the command and reimplements none of its rules. |
| P4 The machine contract is stable | Only additions: a command that prints text, and a setting. No `--json` and no schema. |
| 1 Happy path first | No title at session start, no step or progress in it, no renaming (spec, Out). |
| 2 Tests prove acceptance criteria | Scenario 22 covers the command and the hook. What only a real client can show (AC-9, part of AC-6) is a recorded manual check. |
| 5 Decisions are written down | DEC-27 for the setting and the split. |
| 6 Verify current docs | See "What the probes showed". |

## Design

### `jsdd session-title [<ID>]`

Prints one line, `<ID> <title>`, such as `014 Sessions named after their spec`, or nothing. It exits 0 in both cases, and 2 on wrong usage (more than one argument).

1. **Naming off:** print nothing. The value is the first valid one (`on` or `off`) of `$SDD_SESSION_NAMES`, `git config jsdd.sessionNames`, and `session_names` in `specs/jsdd.yml`; otherwise `on`. This is the order of DEC-06. A value that is neither is skipped: `jsdd mode --check` reports the one in `specs/jsdd.yml`.
2. **The spec:** the given ID when `specs/<ID>-*/spec.md` exists. Otherwise the lowest spec ID among the claims this session holds, on a spec or on one of its tasks. A claim marked done does not count. A claim whose spec has no folder in this checkout is skipped. It is the loop `claims --mine` uses, moved into a helper both call.
3. **The title:** `id` and `title` read with `fm`. An empty title prints nothing.

It makes no network call. `main` runs no `claims_sync` for it, unlike for `claims`, because it runs on every prompt; the session's own claims are in the local cache as soon as it makes them.

### The `session_names` setting

A top-level key of `specs/jsdd.yml`, `session_names: on` or `off`. `config_errors` accepts it, reports any other value as `session_names: '<v>' is not one of on, off`, and lists it among the top-level keys. An older kit reports the key as unknown, and then every gate asks, so the documentation says to upgrade everyone before committing it. That matters only to a project that sets it.

### The hook

`hooks/name-session.sh`, registered in `hooks/hooks.json` under `UserPromptSubmit` with no matcher (the event has none). It follows the shape of `hooks/stop-claims.sh`: input through `_lib.sh`, the checkout from `cwd`, and a quiet exit when there is no `specs/constitution.md`. It always exits 0, sends jsdd's stderr to `/dev/null`, and prints nothing but the JSON.

In order, cheapest first:

1. No `session_id`: exit.
2. **Named already:** the marker file for this session exists: exit (R6).
3. **Titled already:** `session_title` is not empty and the client is not the desktop app: exit (R7).
4. **The ID in the prompt** (changed in A1: `jq` removes the blocks and hands over the first 200 characters that are left): remove leading blank space and leading `<system-reminder>…</system-reminder>` blocks, then match `/jsdd:` and one of specify, plan, implement, verify, spike, baseline, auto, blank space, and three digits not followed by a letter or a digit. A shortened ID (`/jsdd:implement 14`) gives none; the claim the skill then makes names the session on the next prompt. Anything else gives no ID, so prose and `/jsdd:status 003` do not count (R2).
5. Run `CLAUDE_CODE_SESSION_ID=<session_id> jsdd session-title [<ID>]`. Nothing printed: exit.
6. Write the marker, then print `{"hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "sessionTitle": "<title>"}}`, built with `jq -n --arg`.

**The marker** is an empty file, `<git common dir>/jsdd-session-names/<session_id>`, so every worktree of the clone sees it and it is never committed. Outside git it goes in `specs/.claims/session-names/`, beside the local claims. Markers are never deleted: they are empty, and in the desktop app they are all that keeps a resumed session from being named again (R6). A `session_id` with anything but letters, digits, `-`, and `_` is not used as a file name: exit. If the marker cannot be written, the hook exits without naming the session.

**The desktop app** is recognised by `CLAUDE_CODE_ENTRYPOINT=claude-desktop` (D3).

### Documentation

- `starters/specs/README.md`, a section "Session names" next to "Automation", with all that R10 lists, and "seven hooks" becomes "eight hooks"; the same in this repository's `specs/README.md`. The `jsdd` command list gains `session-title`.
- `docs/machine-output.md`: a row for the setting in the Profiles table (`jsdd profile` does not print it, as it does not print the context and light-model rows), and `session-title` among the commands that print text.
- `CONTRIBUTING.md` "Layout": the hook. `CHANGELOG.md` "Unreleased": the feature, how to turn it off, and the upgrade note for `session_names`. `specs/constitution.md`: its count of scenarios becomes 22.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | "The hook": the registration |
| R2 | "The hook", step 4; "`jsdd session-title`", step 2 |
| R3 | "`jsdd session-title`", step 2 |
| R4 | "`jsdd session-title`", step 3; "The hook", step 6 |
| R5 | "The hook", step 5 |
| R6 | "The hook", steps 2 and 6; "The marker" |
| R7 | "The hook", step 3; in the desktop app, the app itself (T1 and T5 check it) |
| R8 | "`jsdd session-title`", step 1; "The `session_names` setting" |
| R9 | "The hook": always exit 0, quiet |
| R10 | "Documentation" |
| R11 | "The hook", step 3 and "The desktop app" |
| R12 | "The `session_names` setting" |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | The spec, the title, and the setting come from a `jsdd` command; reading the prompt and what the session is already called stay in the hook (DEC-27) | All of it in the hook | Rules have one implementation (P3). The prompt's form and the session's title belong to the client. |
| D2 | A marker file per session records that the plugin named it | Compare `session_title` with spec titles; read the client's own title files | A spec can be retitled, and in the desktop app an automatic name could look like anything. The client's files do record who set a title, but their format is internal. |
| D3 | The desktop app is told by `CLAUDE_CODE_ENTRYPOINT` | Treat every client alike and replace any title once | Replacing any title would overwrite a `/rename` or `--name` in a terminal, where nothing protects it (R7). |
| D4 | `session_names` is a top-level key with `on` and `off` | A section with one key; `true` and `false` | One value, like `claims`. |
| D5 | One attempt per session, even if the client does not take the title | Retry until `session_title` matches | A retry could fight with a name the person set in the desktop app. If T1 shows that a title on a first prompt is lost, then in the desktop app the hook waits, writing no marker, while `session_title` is empty, and names the session on a later prompt. A retry until `session_title` matches would not help: Claude Code stores the hook's title even when the app keeps its own. |

## Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-1 | Scenario 22: `hooks.json` has the new event, and every earlier event, matcher, and script is unchanged |
| AC-2 | Scenario 22: the command and the hook, with a quoted title and one with characters JSON escapes, and with a `<system-reminder>` block before the command |
| AC-3 | Scenario 22: a spec claim, a task claim, two claims, and a claim with another ID in the prompt |
| AC-4 | Scenario 22: prose, `/jsdd:status 003`, and a kit command later in the text |
| AC-5 | Scenario 22: a second prompt for another spec, and one after the release, both with the marker there |
| AC-6 | Scenario 22 for the terminal; a manual check in the desktop app (T1, T5) |
| AC-7 | Scenario 22: the default, each source, and their order |
| AC-8 | Scenario 22, with jq hidden from `PATH`; a project that is not set up; `smoke.sh` runs every hook in one too |
| AC-9 | Manual, in a terminal and in the desktop app (T5), recorded in Evidence with the versions |
| AC-10 | Scenario 22 looks for each point of R10 in the guide |
| AC-11 | Scenario 22 with `CLAUDE_CODE_ENTRYPOINT=claude-desktop` and a `session_title` |
| AC-12 | Scenario 22: `mode --check` on a wrong value |

`smoke.sh` gets one step with a native `cwd`, so the hook also runs on Windows with `C:\` paths.

## Risks and unknowns

- **The desktop app may not take the title.** What is known comes from reading its code. T1 checks it first, on a session the app named itself. If the app keeps its automatic name, stop after T1 and take the result back to the specify skill: R11 and AC-9 would be wrong.
- **The app may overwrite the person's name.** The desktop half of R7 rests on the app. If a name the owner typed is lost in T1, stop in the same way: the design would destroy people's names.
- **The first prompt may be too early.** The app could write its automatic name just after the hook's title. T1 looks at this case on its own. If only the first prompt loses, use the fallback in D5. AC-9 then no longer holds for a first prompt, so the owner confirms that change to the spec before T3.
- **The app's behavior is not documented** and can change. When it does, the plugin's title is ignored or an automatic name stays; prompts are never affected (R9).
- **A `claude` started from a shell inside an app session** looks like the desktop app, so a name given with `--name` there could be replaced once. The spec's Scope says so, and so does the guide. T1 compares the hook's environment and input in both; if a documented signal tells them apart, use it and drop the exception.
- **After a rename in the desktop app**, Claude Code's own record can hold the plugin's title while the app shows the person's, so the session picker in a terminal may show the other one. T1 records whether it does.
- **Cost per prompt:** one more hook, about as long as the Stop hook. Steps 1 to 3 end before `jsdd` starts once a session is named.

## Deviations

## Amendments

### A1 · Verify round 1 (2026-12-28)

Source: verify-report.md round 1, approved by JoDi27 in the session, 2026-12-28.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Change the spec: R2 and AC-4 say that only a three-digit ID counts; test it with an ID that would match | spec.md R2 and AC-4 reworded; T6 |
| G2 | Fix the code: read a prompt with a very large block before the command quickly | T7 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: the spec says what the code does (option a) | Accept one to three digits in the hook (option b) | The owner asked to fix the finding, which was that the spec is silent and the test proves nothing; the approved plan and the guide already say three digits, and the claim names the session on the next prompt |
| A1-2 | G2: the filter that reads the prompt splits it at the closing tags and drops the leading blocks | A regular expression in `jq`; a limit on the size of the prompt read | bash 3.2 takes quadratic time to cut a prefix with a pattern. A split is linear, while a regular expression over the block can hit its engine's limits, and a size limit would miss the command after a large block |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P2 Plain Markdown and one script | `bin/jsdd` does not change; the hook already needs `jq` (DEC-02). |
| 2 Tests prove acceptance criteria | Each task's test is seen failing: T6 against a looser hook, T7 against the old code. |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-4 | Scenario 22: `/jsdd:implement 3`, with spec 003 there |
| AC-2 | Scenario 22: the block cases it has, and a 400 KB block that must be read within 20 seconds |

#### Risks

- The time limit is wide, so a slow CI runner does not fail it. bash 5 may have been fast enough before, so only macOS is sure to catch a return of the old code.
