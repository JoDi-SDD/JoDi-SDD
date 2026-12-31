---
id: {{ID}}
title: "{{TITLE}}"
type: fix
status: draft
phase:
depends_on: []
refs: []
updated: {{DATE}}
---

# {{ID}} · {{TITLE}}

<!--
A fix is a small change: one behavior, no choice between real alternatives, no new dependency, at most three tasks.
Its tasks are in tasks.md, written with this spec. The person approves both at once by running /jsdd:implement.
Write anything unknown as a NEEDS CLARIFICATION marker in square brackets, and never guess: /jsdd:implement refuses to
start while one remains. Its answer goes into the text, and as one line into the Changelog.
Delete these comments once the section is filled in.
-->

## Problem

<!-- What is wrong or missing today, who notices, and what should happen instead. A few sentences. -->

## Requirements

<!-- The behavior once the fix is done, in EARS form, each tagged with the docs/requirements.md row it refines. Usually one or two. -->

- **R1** (FR-XXX-NN) When ..., the system shall ...

## Acceptance criteria

<!-- Observable and testable. Every requirement is covered by at least one. -->

- **AC-1** Given ..., when ..., then ... (R1)

## Capability changes

<!--
Leave the table empty when the fix makes the code do what the row's entry in docs/capabilities/ already says.
Otherwise one line per row whose behavior changes: | FR-XXX-NN | adds, modifies, or removes | R1 |
A line here means that a reviewer checks the fix at verification.
-->

| Row | Change | Requirements |
| --- | --- | --- |

## Changelog

- {{DATE}} Created.
