---
id: 006
title: "Specs linked to GitHub issues"
type: feature
status: draft
phase: 2
depends_on: []
refs: ["BACKLOG.md Next: Specs linked to GitHub issues"]
updated: 2026-12-03
---

# 006 · Specs linked to GitHub issues

<!--
spec.md says WHAT and WHY. No technology, schemas, class names, or code: those go in plan.md.
Write anything unknown as a NEEDS CLARIFICATION marker, for example:
  - [NEEDS CLARIFICATION: can a run have more than one owner?]
and never guess. /jsdd:plan refuses to start while markers remain.
Delete these comments once the section is filled in.
-->

## Problem

<!-- Why this matters now, who it is for, and which PLAN.md item and docs/product/requirements.md rows it delivers. -->

Work often starts as a GitHub issue, while the kit tracks accepted work only in its files. Nothing links the two, so work gets tracked twice, the board cannot show which issue a spec delivers, and a person has to add `Closes #n` to each pull request by hand. Spike [005](../005-specs-from-a-ticketing-system/spec.md) settled the design: DEC-12 to DEC-18 in `docs/product/decisions.md`. This spec delivers it for projects that opt in; requirement rows are still to be written ([NEEDS CLARIFICATION: new FR group, or rows under FR-SPEC?]).

## Scope

**In:**

- Opt-in through a `tickets:` section in `specs/jsdd.yml` with `system: github`; without it, nothing changes (DEC-12), including an upgrade notice for older kits that reject the key.
- A frontmatter key of its own for the issues a spec delivers, never `refs` (DEC-13).
- `jsdd pr` writes one `Closes <ref>` line per listed issue (DEC-14).
- `/jsdd:specify` drafts a spec from an issue: a paraphrase the person approves plus the link, read with the client's tool or pasted (DEC-15); issue text is untrusted and `sdd-product` never cites it (DEC-16).
- The spec records when its issues were read; `/jsdd:verify` re-reads them and flags changes; `jsdd status` and `status --json` show named issues offline; `/jsdd:status` may list open issues with no spec (DEC-17).
- The "(#n)" convention for BACKLOG.md and PLAN.md lines, documented in CONTRIBUTING.md and the starters (DEC-18).
- What the MCP channel needs from it, so no separate Kit request: the issues field in `status --json` (and `next --json`) documented in `docs/machine-output.md`, and the `tickets:` key accepted by `jsdd mode --check` (decided by the owner, 2026-12-03).

**Out:**

- Other trackers (Jira, Linear, GitLab, Azure Boards): a ROADMAP.md idea.
- Writing back to issues beyond the closing line (DEC-14): left to the runtime and the MCP channel.
<!-- Each "out" item says where it goes instead: BACKLOG.md "Next", or another spec. -->

## User scenarios

<!-- The main flows, from the actor's point of view. Number them so requirements can refer to them. -->

### S1 · <name>

<actor> wants to <goal>, so that <outcome>.

1. ...

## Requirements

<!--
Tag each with the docs/product/requirements.md IDs it refines: **R1** (FR-AUTH-05) When ...
Every requirement ID in refs is tagged on at least one R.
Numbered, one behavior each, in EARS form:
  Ubiquitous:   The <system> shall <response>.
  Event:        When <trigger>, the <system> shall <response>.
  State:        While <state>, the <system> shall <response>.
  Unwanted:     If <condition>, then the <system> shall <response>.
-->

- **R1** (FR-XXX-NN) The <system> shall ...

## Acceptance criteria

<!-- Observable and testable. Every requirement is covered by at least one. /jsdd:verify checks each one and records evidence in tasks.md. -->

- **AC-1** Given ..., when ..., then ...

## Capability changes

<!--
What this spec does to the capability documents in docs/product/capabilities/ (one per requirement group, for example
docs/product/capabilities/auth.md for FR-AUTH). One line per row of docs/product/requirements.md that an R is tagged with:
  adds      the row has no entry in its capability document yet
  modifies  the row has an entry, and this spec changes the behavior it describes
  removes   the behavior goes away; say why under Scope, and set the row's priority to W in docs/product/requirements.md
/jsdd:verify merges these lines into the capability documents when it closes the spec.
-->

| Row | Change | Requirements |
| --- | --- | --- |
| FR-XXX-NN | adds | R1 |

## Open questions

<!-- Resolved questions stay here with their answer: "Q: ... A: ... (decided by, date)". -->

- [NEEDS CLARIFICATION: when a spec lists issues in a project with no `tickets:` section, does `jsdd` warn (like an unknown `depends_on`) and ignore them? Assumed yes in spike 005.]
- [NEEDS CLARIFICATION: name of the frontmatter key (`issues`?).]
- For the plan, from spike 005 "Things to try": feed `fm` and `config_lines` the candidate shapes (`["#42", "owner/repo#7"]`, values with ` #`); draft a spec from an issue with embedded instructions and check the skill ignores them.

## Changelog

- 2026-12-03 Created from spike 005's follow-ups; to be specified with /jsdd:specify 006.
