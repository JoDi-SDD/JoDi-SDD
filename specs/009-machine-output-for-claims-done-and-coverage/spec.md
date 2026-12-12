---
id: 009
title: "Machine output for claims, done, and coverage"
type: feature
status: done
phase: 2
depends_on: []
refs: ["FR-SPEC-16", "FR-SPEC-26", "FR-SPEC-27", "FR-CLAIM-20"]
tickets: ["#44", "#45", "#46", "#47"]
tickets_read: "2026-12-04T11:25:00Z"
updated: 2026-12-12
---

# 009 · Machine output for claims, done, and coverage

## Problem

The kit's MCP server (jsdd-mcp) offers its clients tools for coverage, claims, ticking tasks, and the board. It bundles a pinned kit release and may get the kit's rules only from `bin/jsdd --json`. Several of the commands behind those tools print text only, so the server would have to parse tables and messages, which would be a second copy of the rules. It filed four kit requests:

- **Coverage (#44).** The server's coverage tool needs `jsdd coverage` as JSON: one entry per requirement (its ID, priority, the specs that cover it, done or not) and the summary counts, with the same filters as the text output and a versioned schema.
- **Claims (#45).** The server's claim tools tell the client who holds what. `jsdd claim`, `jsdd release`, and `jsdd claims` need JSON that says what happened (claimed, already held by this session, held by another, released), who holds the claim, since when, whether it is stale, and whether claims are local or remote, with exit codes as they are today, in both claim modes.
- **Ticking a task (#46).** The server's tick tool hands the check's result back to the agent. `jsdd done` needs JSON that says whether the task was ticked, which check ran, its exit code, and the end of its output with the total size, because a full log can be huge. A manual check must be reported as manual without running anything, so the server can tell the client that a person has to check it.
- **Board and next step (#47).** The server's status tool shows the board and the next step to any client, so it can't assume `/jsdd:` slash commands, and it shouldn't join several commands' output itself. `status --json` and `next --json` need each spec's claim and task claims as structured data, a coverage summary, and a next step that names the skill and the spec, not only `/jsdd:<skill>` text. These are additions: existing fields and the schema numbers stay as they are.

It modifies FR-SPEC-16 and adds FR-SPEC-26, FR-SPEC-27, and FR-CLAIM-20. Constitution P4 applies: the machine contract only grows.

## Scope

**In:**

- `--json` on `jsdd coverage`, with its filters (#44).
- `--json` on `jsdd claim` (a spec, a task, or `next`), `jsdd release`, and `jsdd claims` (#45).
- `--json` on `jsdd done` for a task and for a baseline's acceptance criterion (#46).
- New fields in `status --json` and `next --json`: structured claims, task claims, a coverage summary, and a client-neutral next step (#47).
- `docs/machine-output.md`: the new schemas, the new fields, and which commands follow `JSDD_OUTPUT`.

**Out:**

- Making spec and task claims safe against a race (#48). That changes how claims behave, not how they are reported, so it gets its own spec.
- `--json` on `claims --mine` and `claims --prune`. The Stop hook reads `--mine` as text (the contract keeps it text), and nobody has asked for `--prune`. Both keep refusing `--json` with exit 2. Not needed now.
- Keeping the full output of a check that `done --json` ran. The issue asks only for the tail and the size. Not needed now.
- Changing the text output of any command.

## User scenarios

### S1 · Coverage for a client (#44)

The MCP server wants to show which Must requirements of Phase 1 have no spec.

1. It runs `jsdd coverage --phase 1 --priority M --missing --json`.
2. It gets one entry per requirement the text table would list, and the same summary counts as the text output.

### S2 · Claim a task, or find who holds it (#45)

The server claims the next task of spec 012 for its client.

1. It runs `jsdd claim 012 next --json` and gets the task it now holds, its owner, and the claim mode.
2. Another client runs the same command for a task that is held. It gets the holder and since when, and the same exit code as the text command.
3. The server runs `jsdd claims --json` to show every claim, with stale ones marked, and `jsdd release 012 T3 --json` to give one back.

### S3 · Tick a task and report the check (#46)

1. The server runs `jsdd done 012 T3 --json`. The check fails. It gets `ticked` false, the check that ran, its exit code, the end of its output, and the output's total size, and passes them to the agent.
2. For a task with a `manual:` check, it gets a report that the check is manual, and nothing runs. The server tells the client that a person has to check it.

### S4 · Board and next step without slash commands (#47)

1. The server runs `jsdd status --json` once and gets the board with each spec's claim and task claims, the coverage summary, and the next steps.
2. For each next step that names a skill, it reads the skill name and the spec ID, and tells its client to run that skill in its own way.

## Requirements

**Coverage**

- **R1** (FR-SPEC-26) When `jsdd coverage --json` runs, the system shall print one `jsdd.coverage/1` document with one entry per requirement row in scope (its ID, priority, text, the specs that cover it with their status, and whether it is done) and the summary counts per priority, as the text output shows them.
- **R2** (FR-SPEC-26) When `jsdd coverage --json` runs with `--phase`, `--priority`, `--missing`, or requirement IDs or groups, the system shall list the same requirements and the same counts as the text output for the same arguments.
- **R3** (FR-SPEC-26) If no requirement is in scope, then `jsdd coverage --json` shall print a document with no entries and exit 0; if the project has no requirements file, it shall report that as an error and exit 1. Both match the text command.

**Claims**

- **R4** (FR-CLAIM-20) When `jsdd claim <ID> [<Tn> | next] --json` runs, the system shall report the outcome (claimed, or already held by this session), the claim (spec, task if any, owner, since when, stale or not), and the claim mode (local or remote), with the same exit code as the text command.
- **R5** (FR-CLAIM-20) If the claim is refused, the system shall report why: held by another session (with that holder, since when, and stale or not), no task of the spec can start now, every task is ticked or done, or the task waits on others, with the same exit code as the text command.
- **R6** (FR-CLAIM-20) When `jsdd release <ID> [<Tn>] --json` runs, the system shall report whether the claim was released, there was no claim to release, or the release was refused because another session holds it and `--force` was not given, with the same exit code as the text command.
- **R7** (FR-CLAIM-20) When `jsdd claims --json` runs, the system shall list every claim the text listing shows (spec, task, owner, since when, stale or not, done or not, and the branch of a done task claim), the claim mode, and whether the list comes from the last fetch because the remote is unreachable.
- **R8** (FR-CLAIM-20) The claim commands shall behave the same with `--json` in local and in remote mode: the same claims are taken, refused, or released, and only the output differs.

**Ticking**

- **R9** (FR-SPEC-27) When `jsdd done <ID> <Tn> --json` or `jsdd done <ID> AC-n --json` runs a check, the system shall report whether it ticked, the check that ran, its exit code, the end of its output, and the output's total size, with the same exit code as the text command, and shall print nothing else on stdout.
- **R10** (FR-SPEC-27) The end of a check's output in `done --json` shall be its last 200 lines, cut to their last 64 KB when those lines are longer, and the total size shall count all of the output.
- **R11** (FR-SPEC-27) If the task's check is `manual:`, then `done --json` without `--manual` shall report the check as manual, run nothing, and not tick; with `--manual "<note>"` it shall tick as today and report the check as manual with the note.
- **R12** (FR-SPEC-27) If `done --json` refuses before running a check (no claim, already ticked, more than one check, a frozen check that changed, an unknown task), then the system shall run nothing and report the refusal, with the same exit code as the text command.

**Board and next step**

- **R13** (FR-SPEC-16) When `jsdd status --json` runs, each spec entry shall also carry its claim as structured data (owner, since when, stale or not; none when unclaimed) and its task claims (task, owner, since when, stale or not, done or not).
- **R14** (FR-SPEC-16) When `jsdd status --json` runs in a project with a requirements file, the document shall also carry the coverage summary per priority (requirements, with a spec, done), the same counts as `jsdd coverage` with no filters; without a requirements file it shall carry none.
- **R15** (FR-SPEC-16) When an entry of `jsdd next --json`, or of the next steps inside `jsdd status --json`, names a skill to run, it shall also carry an action with the skill's name and the spec's ID; an entry that names no skill shall carry no action.
- **R16** (FR-SPEC-16) The `status --json` and `next --json` documents shall keep every existing field with its name, type, and meaning, and keep the schema numbers `jsdd.status/1` and `jsdd.next/1`.

**Contract**

- **R17** (FR-SPEC-26, FR-SPEC-27, FR-CLAIM-20) The text output of `coverage`, `claim`, `release`, `claims`, and `done` shall not change.
- **R18** (FR-SPEC-26, FR-SPEC-27, FR-CLAIM-20) `coverage`, `claims`, `claim`, `release`, and `done` shall print JSON only when `--json` is given; `JSDD_OUTPUT=json` shall leave their text unchanged, because skills and hooks read it.
- **R19** (FR-SPEC-16, FR-SPEC-26, FR-SPEC-27, FR-CLAIM-20) `docs/machine-output.md` shall document every new schema and field, and list the new JSON commands and how each follows `JSDD_OUTPUT`.

## Acceptance criteria

- **AC-1** (R1, R3) Given a project with requirement rows and specs that cover some, when `jsdd coverage --json` runs, then `jq` parses it as one `jsdd.coverage/1` document with an entry per requirement row and the per-priority counts; with a scope that matches no requirement, the document has no entries and the exit code is 0; and with no requirements file, `ok` is false, the error names the missing file, and the exit code is 1.
- **AC-2** (R2, R17) Given the same project, for each of `--phase`, `--priority M`, `--missing`, and a requirement group, the IDs and counts in `--json` match the text output for the same arguments, and the text output is byte-identical to before this spec.
- **AC-3** (R4, R8) Given a spec with tasks, when a session runs `jsdd claim <ID> --json`, `jsdd claim <ID> next --json`, and the same `claim` again, then the outcomes are claimed, claimed (with the task), and already held by this session, each with the owner, since when, stale, and mode, and exit 0; in local and in remote mode.
- **AC-4** (R5, R8) Given a task another session holds, when this session claims it with `--json`, then the document names the holder and since when, and the exit code is 6, as the text command's; given a spec whose next task waits on a held one, the reason is reported and the exit code is 1; in local and in remote mode.
- **AC-5** (R6) Given a claim this session holds, another session's claim, and no claim, when `jsdd release --json` runs on each (the other's without `--force`), then the outcomes are released, refused (naming the holder), and no claim, with the text command's exit codes.
- **AC-6** (R7) Given a spec claim, an open task claim, a done task claim, and a claim older than `SDD_STALE_HOURS`, when `jsdd claims --json` runs, then each is listed with owner, since when, stale, done, and the done claim's branch, and the document names the claim mode; with an unreachable remote it says the list comes from the last fetch.
- **AC-7** (R9, R10) Given a task whose check fails after printing more than the cap, when `jsdd done <ID> <Tn> --json` runs, then the document has ticked false, the check, its non-zero exit code, an output tail no longer than the cap, and the full size; stdout holds only the document; the exit code is the text command's. Given a passing check, ticked is true and the exit code is 0. Given a baseline's `AC-n`, the same fields are reported.
- **AC-8** (R11) Given a task with a `manual:` check, when `jsdd done --json` runs without `--manual`, then the document reports a manual check and ticked false, the task stays unticked, and nothing runs; with `--manual "<note>"`, the task is ticked and the report says manual, with the note.
- **AC-9** (R12) Given a task this session has not claimed, and a ticked task, when `jsdd done --json` runs on each, then nothing runs, the refusal is in `errors`, and the exit codes match the text command's.
- **AC-10** (R13, R14, R16) Given a project with a claimed spec, a spec with two task claims (one done), and a requirements file, when `jsdd status --json` runs, then every field documented before this spec is still present with the same type, the schema is `jsdd.status/1`, each spec carries its structured claim and task claims, and the coverage summary matches `jsdd coverage`; without a requirements file it carries no summary.
- **AC-11** (R15, R16) Given ready, parked, waiting, and verify-declined specs, when `jsdd next --json` runs, then each entry whose `next` or reason names a skill carries an action with that skill's name and the spec ID, the others carry none, and the schema is `jsdd.next/1`; the same holds for the next steps inside `status --json`.
- **AC-12** (R18) Given `JSDD_OUTPUT=json`, when each new JSON command runs without `--json`, then each prints its text, unchanged.
- **AC-13** (R19) `docs/machine-output.md` lists `jsdd.coverage/1`, the claim, release, claims, and done schemas, the new `status` and `next` fields, and each new command's `JSDD_OUTPUT` behavior; the reviewer checks it against the output.

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SPEC-16 | modifies | R13, R14, R15, R16, R19 |
| FR-SPEC-26 | adds | R1, R2, R3, R17, R18, R19 |
| FR-SPEC-27 | adds | R9, R10, R11, R12, R17, R18, R19 |
| FR-CLAIM-20 | adds | R4, R5, R6, R7, R8, R17, R18, R19 |

## Open questions

- Q: Is the paraphrase of #44 to #47 right, and does the spec deliver all four in full? A: Yes, approved as written; all four go in `tickets` (person, 2026-12-04).
- Q: R10, how far is a check's output tail in `done --json` capped? A: The last 200 lines, cut to their last 64 KB when longer (person, 2026-12-04).
- Q: R18, which new JSON commands follow `JSDD_OUTPUT=json`? A: None; all five need `--json`, because skills and the session-start hook read their text. (First answered "`coverage` and `claims` only" on the premise that no skill reads their text; the plan review found that premise wrong, and the person changed the answer.) (person, 2026-12-04)

## Changelog

- 2026-12-04 Created.
- 2026-12-04 Drafted from #44, #45, #46, and #47 (all four delivered in full); added FR-SPEC-26, FR-SPEC-27, and FR-CLAIM-20, and reworded FR-SPEC-16.
- 2026-12-04 Clarified: paraphrase approved, the tail cap (R10), and `JSDD_OUTPUT` for the new commands (R18).
- 2026-12-04 Approved (by JoDi27, by running /jsdd:plan).
- 2026-12-04 Planning: R3 and AC-1 corrected; without a requirements file the text command exits 1, so the JSON one does too.
- 2026-12-04 Plan review: R18's answer rested on a wrong premise (skills and the session-start hook read `coverage` and `claims` text); reopened for the person.
- 2026-12-04 Clarified R18 again: none of the new JSON commands follows `JSDD_OUTPUT`.
- 2026-12-04 Planned: 9 tasks; plan reviewed by sdd-reviewer (round 1), findings applied.
- 2026-12-11 Implementing (plan approved by JoDi27, by running /jsdd:implement).
- 2026-12-12 Verification round 1 found gaps; fixes approved, see verify-report.md.
- 2026-12-12 Amendment A1 planned for verification round 1: G1 and G2 as Deviations, G3 and G4 in BACKLOG.md, G5 as T10; reviewed by sdd-reviewer.
- 2026-12-12 Implementing amendment A1 (approved by JoDi27, by running /jsdd:implement).
- 2026-12-12 Verification round 2 converged; capability changes merged into spec.md and claim.md. Done.
