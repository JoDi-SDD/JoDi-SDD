---
id: 014
title: "Sessions named after their spec"
type: feature
status: done
phase: 2
depends_on: []
refs: ["FR-AUTO-02", "FR-HOOK-01", "FR-HOOK-15", "FR-HOOK-16"]
updated: 2026-12-28
---

# 014 · Sessions named after their spec

## Problem

People who use the kit often have several sessions open at once, one per spec. Claude Code names a session from its conversation, so the session list does not say which spec each one is on. To find the session for a spec, a person opens them one by one or renames each by hand.

The kit already knows the answer: the person names the spec when they start a skill, and the session claims it. Claude Code lets a plugin's hook set the session's title when a prompt is sent. This spec has the plugin use that, so the session list reads like the board. It adds FR-HOOK-15 and FR-HOOK-16, and changes FR-HOOK-01, which lists the plugin's hooks. It is not part of the PLAN.md Phase 1 milestone; the owner asked for it on 2026-12-25.

## Scope

**In:**

- Setting the title of a Claude Code session from the spec it works on, when the person sends a prompt.
- Finding that spec from the kit command in the prompt, else from the session's claims.
- Naming a session once: a title set by the person or by the plugin stays.
- Replacing, once, the automatic name the desktop app gives a session during its first turn.
- A setting that turns naming off, for a project or for one person.
- A recorded check of where the title shows: the terminal and the desktop app.
- Describing the behavior in the kit's documentation.

**Out:**

- Renaming a session that moves on to another spec. It keeps the name of the first one (decided by the owner, 2026-12-25); the person can rename it.
- Changing the title in the middle of a turn. Claude Code takes a title only at session start and when a prompt is sent, so a spec created or claimed during a turn shows from the next prompt.
- Setting the title at session start. A new session has no spec yet, and a resumed one keeps its title.
- Other clients. This is a feature of the Claude Code channel; the core and the skills do not mention it (P3).
- Telling a `claude` that someone starts from a shell inside a desktop app session from the app itself. There, a name given with `--name` or `/rename` can be replaced once.
- Naming git branches, worktrees, or terminal tabs.
- Showing progress, such as `3/7` or the task in hand. The board shows it, and a title would lag behind it.

## User scenarios

### S1 · Start work on a spec

A developer opens a session and sends `/jsdd:implement 014`.

1. The session's title becomes "014 Sessions named after their spec".
2. In the session list, they can tell it from the sessions on other specs.

### S2 · Create a new spec

The developer sends `/jsdd:specify` with an idea. The spec does not exist yet, so the title does not change.

1. During the turn, the skill creates spec 015 and claims it.
2. When the developer sends the next prompt while the session holds the claim, the title becomes the ID and title of spec 015.

### S3 · A name of their own

The developer renames the session "Release prep", then works on a spec in it.

1. The session list keeps showing "Release prep", whichever spec the session works on.

### S4 · On to the next spec

The developer finishes spec 014 in a session named after it, and sends `/jsdd:plan 015` in the same session.

1. The title still names 014, so they find the session under the name they know.
2. They rename it themselves, or open a new session for 015, which gets its name.

### S5 · Work that is not on a spec

The developer asks a question, or mentions a spec in passing ("what did 003 change?").

1. The title does not change.

## Requirements

- **R1** (FR-HOOK-01) The plugin shall register a hook that runs when the person sends a prompt, next to the hooks it registers today, which stay as they are.
- **R2** (FR-HOOK-15) When a prompt starts a kit skill that works on a spec (specify, plan, implement, verify, spike, baseline, or auto) and gives the ID of a spec in the project, as its three digits, the session's spec shall be that one.
- **R3** (FR-HOOK-15) When a prompt names no spec as in R2 and the session holds a claim on a spec or on its tasks, the session's spec shall be the claimed one, and the one with the lowest ID if it holds claims on several.
- **R4** (FR-HOOK-15) When a prompt is sent, the session has a spec by R2 or R3, and it has no custom title, the plugin shall set the session's title to the spec's ID, a space, and the spec's title, for example "014 Sessions named after their spec".
- **R5** (FR-HOOK-15) When a prompt is sent and the session has no spec by R2 or R3, the plugin shall leave the title as it is.
- **R6** (FR-HOOK-16) The plugin shall set a session's title at most once, also when the session moves on to another spec or its claim is released.
- **R7** (FR-HOOK-16) If the person set the session's title, then the session list shall keep showing it. In a terminal, the plugin shall set no title while the session has a custom one (for the one exception, see Scope, Out). In the desktop app, where a hook cannot tell an automatic name from the person's, the app keeps the person's name over the plugin's.
- **R11** (FR-HOOK-15) When a prompt is sent in the desktop app, the session has a spec by R2 or R3, and the plugin has not set its title yet, the plugin shall set the title as R4 says even when the session already has one, so that the spec's title replaces the app's automatic name.
- **R8** (FR-HOOK-15) The plugin shall name sessions unless a setting turns it off, for the project or for one person; the person's setting wins over the project's. While it is off, the plugin shall set no title.
- **R12** (FR-AUTO-02) If the project's setting has a value the kit does not know, then the kit shall report it as it reports any other mistake in `specs/jsdd.yml`, naming the line and the allowed values.
- **R9** (FR-HOOK-15) If the title cannot be worked out or set (a missing tool, an unreadable spec, an ID no spec has), then the hook shall let the prompt through unchanged, print nothing to the session, and leave the title as it is.
- **R10** (FR-HOOK-15) The kit's documentation shall say how sessions are named, that the title changes only when a prompt is sent, that the plugin names a session once and keeps the person's own name, how to turn naming off, and which Claude Code version and apps it was checked with.

## Acceptance criteria

- **AC-1** Given the plugin, when its hook registrations are read, then a prompt hook is registered and every hook FR-HOOK-01 lists is still registered as before. (R1)
- **AC-2** Given a project with spec 003 titled "Invite flow", when the prompt `/jsdd:implement 003` is sent in a session with no custom title, then the hook sets the title "003 Invite flow". (R2, R4)
- **AC-3** Given a session with no custom title that holds a claim on spec 003 or on one of its tasks, when a prompt that names no spec is sent, then the title is set from spec 003; given claims on 003 and 004, then it is set from 003; and given a claim on 003 and the prompt `/jsdd:plan 004`, then it is set from 004. (R2, R3, R4)
- **AC-4** Given a session with no claims and no custom title, when "what did 003 change?" or `/jsdd:status 003` is sent, or a shortened ID (`/jsdd:implement 3`), then the hook sets no title. (R2, R5)
- **AC-5** Given a session the plugin named after 003, when `/jsdd:plan 004` is sent, or any prompt after the claim on 003 is released, then the hook sets no title. (R6)
- **AC-6** Given a session in a terminal that the person renamed, before or after the plugin first named it, when `/jsdd:implement 003` is sent, then the hook sets no title; and given a session the person renamed in the desktop app, then the app's session list still shows the person's name after that prompt. (R7)
- **AC-7** Given no setting, when `/jsdd:implement 003` is sent, then the title is set; given naming turned off for the project, or by the person, then it is not; and given it off for the project and on for the person, then it is set. (R8)
- **AC-8** Given a project that is not set up, a missing jq, malformed hook input, or `/jsdd:implement 999` with no such spec, when the prompt is sent, then the hook exits 0, prints nothing, and sets no title. (R9)
- **AC-9** Given the plugin loaded in Claude Code in a terminal and in the desktop app, when `/jsdd:implement <ID>` is sent in each, as the first prompt and in a session the desktop app has already named, then each session list shows the spec's ID and title, and what was seen is recorded with the versions. (R4, R10, R11)
- **AC-10** Given the kit's documentation, when its section on session names is read, then it says everything R10 lists. (R10)
- **AC-11** Given hook input as the desktop app sends it, with a title the plugin did not set, when `/jsdd:implement 003` is sent, then the hook sets the title of spec 003; and when `/jsdd:implement 003` or `/jsdd:plan 004` is sent again, then it sets none. (R6, R11)
- **AC-12** Given a project whose setting has an unknown value, when `jsdd mode --check` runs, then it exits non-zero and names the line, the value, and the allowed values. (R12)

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-AUTO-02 | modifies | R12 |
| FR-HOOK-01 | modifies | R1 |
| FR-HOOK-15 | adds | R2, R3, R4, R5, R8, R9, R10, R11 |
| FR-HOOK-16 | adds | R6, R7 |

## Open questions

- Q: What does the title show? A: The spec's ID and title (decided by the owner, 2026-12-25).
- Q: Does the title follow a session to another spec? A: No. It keeps the first spec it was named after (decided by the owner, 2026-12-25).
- Q: Is naming on by default? A: Yes, with a setting that turns it off (decided by the owner, 2026-12-25).
- Q: The desktop app stores its automatic name just like a name the person typed. May the plugin replace it? A: Yes, once (decided by the owner, 2026-12-25).

## Changelog

- 2026-12-25 Created at the owner's request, from a question about naming sessions after their spec. Added FR-HOOK-15 and FR-HOOK-16 and reworded FR-HOOK-01 in docs/product/requirements.md. Three markers open: the title's form (R4), changing specs (R6), and the default (R8).
- 2026-12-25 Clarified with the owner: the title is the ID and title (R4); a session keeps its first name (R3, R6, S4, AC-3 to AC-5, and FR-HOOK-16 reworded); on by default with a setting to turn it off (R8, AC-7). No markers left.
- 2026-12-25 Approved (by JoDi27, in the session, by asking for the plan).
- 2026-12-25 Planning: probes showed that the desktop app gives each session an automatic name during its first turn, which a hook sees as a custom title. R6, R7, and AC-6 reworded, R11 and AC-11 added, AC-9 now expects the title in the desktop app, and FR-HOOK-15 and FR-HOOK-16 reworded in docs/product/requirements.md (approved by JoDi27, in the session).
- 2026-12-25 Planning (sdd-reviewer plan round 1), for the owner to confirm with the plan: R12 and AC-12 added, since a wrong value of the new setting makes `specs/jsdd.yml` invalid (FR-AUTO-02); the exception to R7 for a `claude` started inside a desktop app session written into Scope.
- 2026-12-25 Planned: plan.md and tasks.md (5 tasks), after one sdd-reviewer plan round with no blocking finding; DEC-27 recorded.
- 2026-12-25 Implementing (plan approved by JoDi27, by asking to start T1; R12, AC-12, and the exception in Scope confirmed with it).
- 2026-12-28 Verification round 1 found gaps; spec changes approved (G1), see verify-report.md.
- 2026-12-28 Verify round 1/G1: R2 and AC-4 say that the ID counts only as its three digits, as the plan, the code, and the guide already did.
- 2026-12-28 Approved again, and amendment A1 planned (T6, T7) and started (by JoDi27, in the session: "Fix both findings, then close 014").
- 2026-12-28 Verified and closed: round 2 converged, every AC passes, and the full suite passes on 94a61c6.
