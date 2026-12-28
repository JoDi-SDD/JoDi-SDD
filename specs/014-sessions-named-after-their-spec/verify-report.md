# 014 · Verify report: Sessions named after their spec

**Round:** 1 · **Date:** 2026-12-28 · **Git range:** origin/main..434c67b (1 commit)
**Outcome:** gaps found
**Decision:** approved (JoDi27, in the session, 2026-12-28)
**Planned as:** A1 in plan.md

Full suite: not finished on 434c67b. Scenarios 01 to 16 passed; it was stopped during 17 once the fixes were approved, because they change the code. Round 2 runs it.

## Acceptance criteria

AC-1 to AC-12 pass. The evidence is in `tasks.md`; the reviewer reached the same verdicts.

## Requirements

R1 to R12 are delivered: `hooks/hooks.json` (R1), `hooks/name-session.sh` (R2, R4 to R7, R9, R11), `bin/jsdd` `claims_held`, `session_names_on`, `cmd_session_title`, `config_errors` (R2, R3, R4, R8, R12), and "Session names" in both guides (R10).

## Unrequested behavior

None.

## Plan drift

None.

## Tickets

## Proposed actions

- **G1** Only a three-digit ID counts, as the plan and the guide say, but the spec does not say it, and the test (`/jsdd:implement 14`) would pass either way, as its project has no spec 014. Options: (a) say it in the spec and test it with an ID that would match; (b) accept one to three digits. Chosen: a (JoDi27 asked to fix the finding as it was described)
- **G2** fix the code: a `<system-reminder>` block before the command is removed in quadratic time in bash 3.2 (0.6 s for 40 KB, 3.8 s for 100 KB; the largest of 97 recent desktop prompts was under 5 KB) · `hooks/name-session.sh` · check: `bash tests/scenarios/run.sh 22` → AC-2 (R2)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-28 | gaps found: G1, G2 | approved (JoDi27, in the session, 2026-12-28) |
