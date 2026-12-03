# Backlog

Open questions, spikes, and work after the next milestone. The plan is in [PLAN.md](PLAN.md); decisions already made live in [docs/product/decisions.md](docs/product/decisions.md). The full idea list, with each idea's gap and shape, stays in [ROADMAP.md](ROADMAP.md) (DEC-11).

## Next milestone: open decisions

One line per open decision: its `ND-nn`, a one-line summary, and a suggested default. The full row (options, leaning, source) lives in `docs/product/decisions.md` "Still open". When a spike or spec settles it, the row moves to "Decided" there as `DEC-nn`, and the item here is ticked with a link to the spike or spec.

- [ ] **ND-01 Name of the light-track spec type.** Suggested: `fix` only, adding `chore` if asked. Its plan must also handle code that assumes today's types: the type list in `cmd_new` and next's hints, `done Tn` needing tasks.md, and `done AC-n` working only on baselines (spec 001 finding).
- [ ] **ND-02 Review on a fix spec.** Suggested: checks plus the suite, with a reviewer when the diff touches a Must row. Today only `type = feature` needs a full-suite pass (`pr_ready`, `cmd_pr`, the run result), and `freeze --accept` reads Deviations only from plan.md (spec 001 finding).
- [ ] **ND-03 Unit of work for a fresh context.** Suggested: one per task. Its plan also decides whether `claim` and `done` refuse a spec that is not planned or in-progress (spec 001 finding), and who owns a claim taken for a subagent: nothing tells a subagent from its parent, so the suggestion is that the coordinator owns every claim, claims extra tasks by ID (`claim next` returns the task it holds), which works only within one run of `[P]` tasks, since a task that waits on a held one is refused, runs `done` and `release` itself, and is warned by the Stop hook, which does not run on `SubagentStop` (spec 002 finding).
- [ ] **ND-04 Client-neutral wording for a fresh context.** Suggested: "fresh context where available, else continue in this session".

## Spikes

None yet. Run one with `/jsdd:spike <topic>` when a question needs research before a decision.

## Next: after the milestone

- **Make skill text client-neutral (P3).** `skills/{init,specify,auto,baseline,spike}/SKILL.md` name the client tool `AskUserQuestion`; reword them to ask with a multiple-choice question in client-neutral terms.
- **CONTRIBUTING.md "Layout" is out of date.** It lists 3 agents (`sdd-product` is missing) and leaves out the `protect-run-files`, `pre-ask-park`, and `stop-autopilot` hooks.
- **`/jsdd:baseline` review happens only in chat.** Step 3 shows the candidate rows as a table in the conversation; write them into the draft spec (and the owner questions as `[NEEDS CLARIFICATION]` markers) first, and ask the owner to review the file. Found by spec 001.
- **Progress should count only tasks.** `spec_facts` counts every checkbox in tasks.md, sub-bullets included, so the board can show `1/2 ready to verify` when all `**Tn**` tasks are ticked. Count only `**Tn**` (and `**AC-n**` in a baseline). Found by spec 001.
- **Warn on YAML block lists in `refs` and `depends_on`.** `fm` reads only one-line lists, so a block list is ignored silently and coverage hides the rows. Found by spec 001.
- **Warn on an unknown `depends_on`.** A spec that depends on a missing ID waits forever. Found by spec 001.
- **Scenario steps for untested lifecycle behavior.** Unknown `new` type, unknown-status warning, `coverage --phase/--priority/--missing`, title escaping, `done` on a task with no check, `done AC-n` on a non-baseline, next's spike/baseline/open-questions hints, a title containing `check:`; a spike and the `draft` status from `new`; the board's Status column per status; coverage, Next up, and claims in STATUS.md; next's order and parked specs; the exact JSON schema names; `done` without the claim or on a ticked task; coverage with several or dropped specs; `pr --ready` on a spec not done or parked. Found by spec 001.
- **Lifecycle edge cases.** `done --manual` ticks a task with no check; a `depends_on` on a dropped spec waits forever; `[P]` anywhere in a title counts; "ready to verify" counts claim-done tasks and shows for an empty tasks.md; a ticked task whose claim is not done exits 0. Decide which are bugs. Found by spec 001.
- **Consistent claim exit codes.** Another owner's claim exits 6, but a spec claim refused for others' task claims and a refused release exit 1. Use 6 for every "held by another". Found by spec 002.
- **Claim edge cases.** The Stop hook reports `JSDD_SESSION_ID`'s claims when that is set, not the hook input's session; `done` fails offline before ticking, and its recovery path is untested; releasing a done claim before its tick is merged frees the task for worktrees without the tick; a spec only on another branch cannot be claimed here; abandoned open claims never expire. Decide which are bugs. Found by spec 002.
- **Scenario steps for untested claim behavior.** The `JSDD_SESSION_ID` and `user@host` identities; spec and task claims blocking each other; one session holding several task claims; local refusal of another's release and `release --force`; the Stop hook's warning; the no-git `specs/.claims` path; prune dropping an open claim on a done spec; stale claims; exit codes; the "already claimed by you" reply; `--mine` leaving out ID reservations; offline release, done, new, and prune; the branch note in local mode and on explicit claims; distinct owner prefixes so `done by` names the owner. Found by spec 002.
- **The rest of the roadmap.** Ideas 4 to 8, 10, 11, and the open parts of 12 and 13: see [ROADMAP.md](ROADMAP.md) and its "Suggested order".
