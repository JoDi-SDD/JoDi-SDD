# {{ID}} · Tasks: {{TITLE}}

<!--
Rules:
- At most three tasks, in order. A task starts once every task before it is ticked.
- Each task leaves the build and tests green, and can be done from its own text and the spec.
- Each has exactly one check: a short command in backticks after "check:", which `jsdd done <ID> <Tn>` runs from the
  repository root, or "check: manual: <what a person checks>" when no command can prove it. A check that needs pipes,
  $(...), or several commands goes in a script in the project.
- Prefer test first: start with the failing test that shows the problem.
- Repairs that a verification found go after the last task, under "### Repairs from verify round <n>", and name the
  gap they serve: → AC-1 (G1). They do not count towards the three.
- Tick a task only with `jsdd done`.
-->

## Tasks

- [ ] **T1** <imperative title> → AC-1
  - files: `path/or/module`
  - refs: none
  - check: `<command>`

## Deviations

<!-- What was done differently from what this file or the spec said, and why. Name the task. -->

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | | |
