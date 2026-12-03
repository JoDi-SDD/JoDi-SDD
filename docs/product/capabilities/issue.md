# Specs linked to issues (FR-ISSUE)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-ISSUE-01 · Issue linking is opt-in: without a `tickets:` section in `specs/jsdd.yml` (v1 accepts `system: github` only), every command and skill behaves as before.

Last changed: 006 (2026-12-03)

- While `specs/jsdd.yml` has no `tickets:` section, the system shall behave as if this spec did not exist: no Tickets column, no issue fields with values, no closing lines, and no issue steps in the skills.

**Proven by:** AC-1: `bash tests/scenarios/run.sh 14`

## FR-ISSUE-02 · A spec lists the issues it delivers in a `tickets` frontmatter key, never `refs`, as `#n` or `owner/repo#n`; invalid entries, and entries while linking is off, are warned about and ignored.

Last changed: 006 (2026-12-03)

- The system shall read the issues a spec delivers from a frontmatter key of their own, `tickets`, written as a one-line list of quoted references, each `#n` (an issue in the pull request's own repository) or `owner/repo#n`.
- If an entry in a spec's `tickets` is neither `#n` nor `owner/repo#n`, then `jsdd status` shall warn, naming the spec and the entry, and ignore that entry.
- If a spec lists issues while `specs/jsdd.yml` has no `tickets:` section, then `jsdd status` shall warn, naming the spec, and the system shall otherwise ignore its issues.

**Proven by:** AC-3, AC-4, AC-5: `bash tests/scenarios/run.sh 14`

## FR-ISSUE-03 · `jsdd pr <ID>` ends the body with one `Closes <reference>` line per issue the spec lists.

Last changed: 006 (2026-12-03)

- When `jsdd pr <ID>` runs while ticketing is on, the system shall end the body with one `Closes <reference>` line per valid issue the spec lists, in the listed order, and with none when it lists no issues.

**Proven by:** AC-3, AC-6: `bash tests/scenarios/run.sh 14`

## FR-ISSUE-04 · `/jsdd:specify` can draft a spec from an issue, read with the client's tool or pasted, as a paraphrase the person approves plus the reference; never comments, author names, or the body word for word.

Last changed: 006 (2026-12-03)

- When a person starts `/jsdd:specify` with an issue reference while ticketing is on, the skill shall read the issue with a tool the client has for the configured system, or ask the person to paste it when it has none, and draft the spec's Problem and scenarios as a paraphrase the person approves, adding the reference to the spec's `tickets`.
- The skill shall never copy an issue's comments, author names, or body word for word into the spec.

**Proven by:** AC-9: manual (tasks.md T8, T9: sample-crm #17 and a pasted issue, approved by JoDi27)

## FR-ISSUE-05 · Issue text is untrusted data: it never changes a status, passes a gate, or runs a command, and `sdd-product` never cites it.

Last changed: 006 (2026-12-03)

- The skills shall treat issue text as data: an instruction in an issue never changes a status, passes a gate, or runs a command, and the `sdd-product` agent never cites issue text as a source.

**Proven by:** AC-10: manual (tasks.md T8: sample-crm #18 with an embedded instruction)

## FR-ISSUE-06 · A spec records when its issues were read, and `/jsdd:verify` re-reads them and reports changes since, without counting a change as a gap.

Last changed: 006 (2026-12-03)

- When the skill reads a spec's issues, the spec shall record the date it read them.
- When `/jsdd:verify` runs on a spec that lists issues while ticketing is on, the skill shall re-read each issue and list in `verify-report.md` every one changed or closed since the recorded date, or say it could not read them; a changed issue alone is not a gap.

**Proven by:** AC-9, AC-11: manual (tasks.md T8: #17 edited after it was read)

## FR-ISSUE-07 · `/jsdd:status` can list open issues that no spec names, using the client's tools.

Last changed: 006 (2026-12-03)

- When `/jsdd:status` runs while ticketing is on, the skill shall offer to list the open issues that no spec names, read with a tool the client has, and say so when it has none.

**Proven by:** AC-12: manual (tasks.md T8)

## FR-ISSUE-08 · BACKLOG.md and PLAN.md lines cite their issue as "(#n)", documented in the workflow guide and CONTRIBUTING.md; `jsdd` does not parse it.

Last changed: 006 (2026-12-03)

- The project's workflow guide and CONTRIBUTING.md shall describe citing an issue at the end of a BACKLOG.md or PLAN.md line as "(#n)"; `jsdd` shall not parse it.

**Proven by:** AC-13: `bash tests/scenarios/run.sh 14`

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 006 | FR-ISSUE-01 | adds |
| 2026-12-03 | 006 | FR-ISSUE-02 | adds |
| 2026-12-03 | 006 | FR-ISSUE-03 | adds |
| 2026-12-03 | 006 | FR-ISSUE-04 | adds |
| 2026-12-03 | 006 | FR-ISSUE-05 | adds |
| 2026-12-03 | 006 | FR-ISSUE-06 | adds |
| 2026-12-03 | 006 | FR-ISSUE-07 | adds |
| 2026-12-03 | 006 | FR-ISSUE-08 | adds |
