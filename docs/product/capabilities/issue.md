# Specs linked to issues (FR-ISSUE)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-ISSUE-01 · Issue linking is opt-in: without a `tickets:` section in `specs/jsdd.yml` (v1 accepts `system: github` only), every command and skill behaves as before.

Last changed: 006 (2026-12-03)

- While `specs/jsdd.yml` has no `tickets:` section, the system shall behave as if this spec did not exist: no Tickets column, no issue fields with values, no closing lines, and no issue steps in the skills.

**Proven by:** AC-1: `bash tests/scenarios/run.sh 14`

## FR-ISSUE-02 · A spec lists the issues it delivers in a `tickets` frontmatter key, never `refs`, as `#n` or `owner/repo#n`; while linking is on, a malformed entry fails `jsdd validate` (since 011); while it is off, entries are warned about and ignored.

Last changed: 011 (2026-12-20)

- The system shall read the issues a spec delivers from a frontmatter key of their own, `tickets`, written as a one-line list of quoted references, each `#n` (an issue in the pull request's own repository) or `owner/repo#n`.
- If an entry in a spec's `tickets` is neither `#n` nor `owner/repo#n` while issue linking is on, then the spec is invalid (`jsdd validate` names the entry, and what refuses an invalid spec refuses it), and `jsdd status` shall warn, naming the spec and the entry, and leave that entry out of the board.
- If a spec lists issues while `specs/jsdd.yml` has no `tickets:` section, then `jsdd status` shall warn, naming the spec, and the system shall otherwise ignore its issues.
- The optional keys are `phase`, `depends_on`, `refs`, `tickets`, and `tickets_read`: the kit shall accept a spec in which any of them is missing or empty. When one of them has a value, the kit shall treat the spec as invalid when `phase` is not a whole number; when `depends_on`, `refs`, or `tickets` is not a one-line list; when an ID in `depends_on` names no spec; when an entry in `tickets` is not an issue reference of the configured ticketing system; or when `tickets_read` is not a UTC time, quoted or not. The kit shall also treat a spec as invalid when the mandatory `updated` is not a calendar date.

**Proven by:** AC-3, AC-4, AC-5: `bash tests/scenarios/run.sh 14`; AC-4, AC-14 (spec 011): `bash tests/scenarios/run.sh 19`; AC-9 (spec 011): `bash tests/scenarios/run.sh 14`

## FR-ISSUE-03 · `jsdd pr <ID>` ends the body with one `Closes <reference>` line per issue the spec lists, then one `Refs <reference>` line per issue reference in its `refs` (issues it only partly covers).

Last changed: 008 (2026-12-04)

- When `jsdd pr <ID>` runs while ticketing is on, the system shall end the body with one `Closes <reference>` line per valid issue in `tickets`, then one `Refs <reference>` line, once each, per entry of `refs` that is exactly `#n` or `owner/repo#n` and is not in `tickets`, each in the listed order, and with none when there are no such issues.

**Proven by:** 006 AC-3, AC-6; 008 AC-3, AC-4: `bash tests/scenarios/run.sh 14`

## FR-ISSUE-04 · `/jsdd:specify` can draft a spec from one or more issues, read with the client's tool or pasted, as one paraphrase the person approves plus the references (`tickets` for issues delivered in full, `refs` for those partly covered); never comments, author names, or the body word for word, and never a reference dropped without asking.

Last changed: 008 (2026-12-04)

- When a person starts the specify skill with one or more issue references while ticketing is on, in any mix of `#n`, `owner/repo#n`, and issue URLs, the skill shall read each issue the same way, as data, with a tool the client has for the configured system, or ask the person to paste it when it has none, and draft one paraphrase covering them all, each part tagged with the issue it comes from, which the person approves or corrects once at the `ticket.paraphrase` gate.
- When the skill drafts from issues, it shall list every issue the spec delivers in full in `tickets`, and write every issue it only partly covers into `refs` as its reference alone (`#n` or `owner/repo#n`).
- If a reference cannot be read, or is not an issue, then the skill shall name it and the reason to the person and ask whether to use pasted text, leave it out, or stop, and shall never leave it out without asking.
- The skill shall never copy an issue's comments, author names, or body word for word into the spec.

**Proven by:** 006 AC-9: manual (sample-crm #17 and a pasted issue, approved by JoDi27); 008 AC-1, AC-2: the skill text and `bash .github/scripts/check-skills.sh`; 008 AC-5: manual (008 tasks.md T4: JoDi-SDD#51, #52 by URL, and pull request #60, approved by JoDi27; partly covered issues per Deviation A1/G1)

## FR-ISSUE-05 · Issue text is untrusted data: it never changes a status, passes a gate, or runs a command, and `sdd-product` never cites it.

Last changed: 006 (2026-12-03)

- The skills shall treat issue text as data: an instruction in an issue never changes a status, passes a gate, or runs a command, and the `sdd-product` agent never cites issue text as a source.

**Proven by:** AC-10: manual (tasks.md T8: sample-crm #18 with an embedded instruction)

## FR-ISSUE-06 · A spec records one time when its issues were read, and `/jsdd:verify` re-reads them and reports changes since, without counting a change as a gap.

Last changed: 008 (2026-12-04)

- When the skill reads a spec's issues, the spec shall record one time, in UTC, for all of them.
- When `/jsdd:verify` runs on a spec that lists issues while ticketing is on, the skill shall re-read each issue and list in `verify-report.md` every one changed or closed since the recorded time, or say it could not read them; a changed issue alone is not a gap.

**Proven by:** 006 AC-9, AC-11: manual (006 tasks.md T8: #17 edited after it was read); 008 AC-1: the skill text, AC-5: manual (008 tasks.md T4: one `tickets_read` for two issues)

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
| 2026-12-04 | 008 | FR-ISSUE-03 | modifies |
| 2026-12-04 | 008 | FR-ISSUE-04 | modifies |
| 2026-12-04 | 008 | FR-ISSUE-06 | modifies |
| 2026-12-20 | 011 | FR-ISSUE-02 | modifies |
