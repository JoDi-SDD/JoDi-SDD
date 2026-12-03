# Backlog

Open questions, spikes, and work after the next milestone. The plan is in [PLAN.md](PLAN.md); decisions already made live in [docs/product/decisions.md](docs/product/decisions.md). The full idea list, with each idea's gap and shape, stays in [ROADMAP.md](ROADMAP.md) (DEC-11).

## Next milestone: open decisions

One line per open decision: its `ND-nn`, a one-line summary, and a suggested default. The full row (options, leaning, source) lives in `docs/product/decisions.md` "Still open". When a spike or spec settles it, the row moves to "Decided" there as `DEC-nn`, and the item here is ticked with a link to the spike or spec.

- [ ] **ND-01 Name of the light-track spec type.** Suggested: `fix` only, adding `chore` if asked.
- [ ] **ND-02 Review on a fix spec.** Suggested: checks plus the suite, with a reviewer when the diff touches a Must row.
- [ ] **ND-03 Unit of work for a fresh context.** Suggested: one per task.
- [ ] **ND-04 Client-neutral wording for a fresh context.** Suggested: "fresh context where available, else continue in this session".

## Spikes

None yet. Run one with `/jsdd:spike <topic>` when a question needs research before a decision.

## Next: after the milestone

- **Make skill text client-neutral (P3).** `skills/{init,specify,auto,baseline,spike}/SKILL.md` name the client tool `AskUserQuestion`; reword them to ask with a multiple-choice question in client-neutral terms.
- **CONTRIBUTING.md "Layout" is out of date.** It lists 3 agents (`sdd-product` is missing) and leaves out the `protect-run-files`, `pre-ask-park`, and `stop-autopilot` hooks.
- **The rest of the roadmap.** Ideas 4 to 8, 10, 11, and the open parts of 12 and 13: see [ROADMAP.md](ROADMAP.md) and its "Suggested order".
