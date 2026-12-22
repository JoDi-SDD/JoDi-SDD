# Constitution

The non-negotiable rules every spec and plan is checked against. Each plan has a "Constitution check" that names the articles it touches.

`docs/product/intent.md` stays the source of product intent; the product articles distill the parts of it that constrain day-to-day design. To change an article, record the decision in the amendments log at the bottom, and update the intent doc if the product intent changed too.

## Product articles

- **P1 The agent can't tick its own boxes.** A task, acceptance criterion, plan, or spec moves forward only on a passing machine check, a fresh-context reviewer's verdict, or a person's approval. No flow lets the agent mark its own work done on its word alone.
- **P2 Plain Markdown and one script.** Project state lives in Markdown files (and `specs/jsdd.yml`) in the project. Every rule runs in `bin/jsdd`. Nothing needs a build step, a service, or a runtime beyond bash, POSIX awk, and the usual Unix tools; jq is needed only for JSON output.
- **P3 The core never names a channel.** Text in `skills/`, `templates/`, `starters/`, and `bin/jsdd` stays client-neutral: it names no client's tools, and no channel (the plugin's `hooks/`, `agents/`, `.claude-plugin/`, or the MCP server), except as the alternative to a neutral phrasing in the same sentence, such as "the plan skill (`/jsdd:plan`)". Rules have one implementation, in `bin/jsdd`; channels call it and never reimplement it.
- **P4 The machine contract is stable.** What `docs/machine-output.md` documents (the `--json` output, exit codes, events, and the core tarball's layout) changes only in a backward-compatible way, unless the release is minor or major and the CHANGELOG says what breaks.

## Engineering articles

1. **Happy path first.** Build the simplest version that moves the current roadmap item forward. Anything else goes to the backlog, not into the current spec.
2. **Tests prove acceptance criteria.** Every acceptance criterion maps to an automated test or a recorded manual check. A task is done only when its check passes.
3. **Small, traceable increments.** One spec is one reviewable slice (a few days at most; split it otherwise). One task is about one commit, and commit messages start with the spec and task ID, for example `[003] T2 Add invite table`.
4. **Specs are living.** When implementation shows the spec or plan is wrong, update them first, then the code. Code never silently diverges from its spec.
5. **Decisions are written down.** Every choice between real alternatives gets a row in the plan's Decisions table (or a spike's Recommendation). A choice that settles an open decision moves its row in `docs/product/decisions.md` from Still open to Decided, and ticks the backlog item.
6. **Verify current docs.** Before using a library, SDK, or tool API, check its current documentation rather than relying on memory, and note the version in the plan.

## Project specifics

What the kit's skills and the reviewer need to know about this project.

- **Test command:** `bash tests/scenarios/run.sh` (21 numbered scenarios, about six minutes on macOS, most of it the claim races of 17; CI also runs it on Linux and Windows Git Bash).
- **Lint:** `shellcheck -S warning bin/jsdd hooks/*.sh .github/scripts/*.sh tests/scenarios/*.sh`, as CI does.
- **Smoke test for the hooks:** `/bin/bash .github/scripts/smoke.sh`, as CI does.
- **Commits outside a spec** (releases, CI, docs-only fixes) start with `[meta]`. See CONTRIBUTING.md "Conventions" and "Releasing".

### Architecture checklist

- **Rules live only in `bin/jsdd`.** Skills tick checkboxes and take or release claims only through `jsdd` subcommands, never by hand. A skill sets a spec's `status:` in its frontmatter at the step that says so; `bin/jsdd` checks the frontmatter (`jsdd validate`), with every rule in one place (`spec_problems`), and refuses to move an invalid spec forward.
- **`bin/jsdd` is bash 3.2 and POSIX awk.** No Python in `bin/jsdd`; jq only behind `need_jq`, for JSON output.
- **Skill shape.** Each skill has frontmatter, numbered steps, and its decision points as named gates (`(gate \`x.y\`)`), each listed in the `GATES` table in `bin/jsdd`.
- **One scenario per workflow.** A change to a workflow comes with steps in `tests/scenarios/NN-name.sh`, run in a throwaway repository through `tests/scenarios/lib.sh`, each step named in plain words.

## Amendments

| Date | Article | Change | Why |
| --- | --- | --- | --- |
| 2026-12-03 | P3 The core never names a channel | A client's feature may appear in core text only as the alternative to a neutral phrasing in the same sentence | Skills must still work unchanged in the plugin, which launches its agents and skills by name (DEC-19, spec 007 plan review) |
| 2026-12-03 | Architecture checklist: Rules live only in `bin/jsdd` | Narrowed to checkboxes and claims; skills set `status:` themselves | No `jsdd` command sets status and the skills have always edited it by hand (spec 001 finding) |
| 2026-12-19 | Architecture checklist: Rules live only in `bin/jsdd` | `bin/jsdd` checks a spec's whole frontmatter (`jsdd validate`), no longer only that the status is known; skills still set `status:` | The spec schema check blocks an invalid spec from the release that ships it (spec 011, DEC-21 to DEC-23) |
