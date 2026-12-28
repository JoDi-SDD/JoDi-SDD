# {{ID}} · Verify report: {{TITLE}}

<!--
Written by /jsdd:verify, one round per run. The latest round replaces the sections below; History keeps one line per round.
/jsdd:verify never applies Proposed actions. If the user approves them, the spec goes back to `approved` and
/jsdd:plan {{ID}} plans them as an amendment in plan.md. If a kept action changes the spec, it goes back to `draft`
instead: /jsdd:specify {{ID}} makes the spec changes, then /jsdd:plan {{ID}} plans the rest. If the user declines, the spec is `blocked` and this report is
all that changes; /jsdd:plan {{ID}} resumes it.
A fix has no plan: for one, /jsdd:implement {{ID}} takes the place of /jsdd:plan. It turns the approved gaps into tasks, and
Deviations go in tasks.md.
-->

**Round:** 1 · **Date:** {{DATE}} · **Git range:** <main..HEAD, or the commits>
**Outcome:** converged | gaps found
**Decision:** none needed | pending | approved (<by whom, date>) | declined (<by whom, date>)
**Planned as:** <amendment A-n in plan.md, once /jsdd:plan has planned it; for a fix, the task IDs>

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | | | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | | | |

## Unrequested behavior

## Plan drift

## Tickets

<!-- Only when the spec lists tickets and `jsdd mode` shows `tickets: github`: each issue changed or closed after the spec's tickets_read time, with what changed, or that the issues could not be read. A changed issue is for the person to judge, not a gap. Leave empty otherwise. -->

## Proposed actions

<!--
One numbered line per gap, each something the user can approve, change, or drop:
- **G1** fix the code: <what> · `path` · check: `<command>` → AC-n (Rn)
- **G2** change the spec to match the code: <which R or AC, and how>
- **G3** record a Deviation in plan.md: <what and why>
- **G4** <the gap>. Options: (a) fix the code: <what>; (b) move to BACKLOG.md: <item>. Chosen: <a or b> (<by whom>)
When the user answers, record it on the gap: "Chosen: <option> (<by whom>)" where it has options, or "(dropped by <who>)".
/jsdd:plan plans only the gaps the user kept, with the option they chose, and never picks one itself.
-->

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | {{DATE}} | | |
