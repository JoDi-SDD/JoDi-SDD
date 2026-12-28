# 014 · Verify report: Sessions named after their spec

**Round:** 2 · **Date:** 2026-12-28 · **Git range:** origin/main..94a61c6 (4 commits; round 1 looked at 434c67b)
**Outcome:** converged
**Decision:** none needed
**Planned as:** A1 in plan.md (round 1)

Full suite: pass, 22 of 22 scenarios on 94a61c6 (`suite-result.txt`), on macOS; Linux and Windows run in CI. G1 and G2 of round 1 are closed (amendment A1).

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

None. Closed from round 1:

- **G1** (chosen: a) R2 and AC-4 say that only a three-digit ID counts, and the test uses an ID that would match (T6).
- **G2** `jq` removes the blocks before the command (T7). The reviewer compared the old and the new reading on 700 prompts and found no difference, so the manual checks for AC-6 and AC-9, made with the old one, stand. Checked with jq 1.7.1; the functions used are in jq 1.6, which was not run.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-28 | gaps found: G1, G2 | approved (JoDi27, in the session, 2026-12-28) |
| 2 | 2026-12-28 | converged | none needed |
