# 008 · Tasks: Specs from several issues

## Tasks

- [x] **T1** Print a `Refs` line per issue reference in `refs` from `jsdd pr`, test first → AC-3, AC-4
  - files: `tests/scenarios/14-tickets.sh`, `bin/jsdd` (`cmd_pr`, the `ticket.paraphrase` description in `GATES`)
  - check: `bash tests/scenarios/run.sh 14`
  - Steps: with `tickets: ["#42", "o/r#7"]` and `refs: ["FR-ISSUE-03", "#9", "o/r#10", "#42", "BACKLOG.md item, #3"]` the body ends with `Closes #42`, `Closes o/r#7`, `Refs #9`, `Refs o/r#10`; a spec with only `refs: ["#9"]` ends with `Refs #9`; ticketing off gives no `Refs` line.

- [x] **T2** Rewrite the specify skill's step 2a for one or more issue references → AC-1, AC-2
  - files: `skills/specify/SKILL.md` (step 2a, `argument-hint`)
  - check: `bash .github/scripts/check-skills.sh skills/specify`

- [x] **T3** Document several issues and `Refs` lines, and amend DEC-13 to DEC-15 → AC-3
  - files: `docs/linking-issues.md` (steps 2, 3, 7, and "What it doesn't do", which says only `Closes` is written), `starters/specs/README.md` ("Linking GitHub issues"), `docs/product/decisions.md` (DEC-13, DEC-14, DEC-15), `CHANGELOG.md` (Unreleased)
  - check: manual: the walkthrough and the workflow guide describe drafting from several references and the `Refs` lines, the walkthrough's `refs` example is a bare reference, DEC-13 to DEC-15 say what 008 changed, and the changelog entry says what changed.
  - checked: Claude: walkthrough steps 2, 3, 7 and 'What it doesn't do', the workflow guide (starters and specs/README.md, identical), DEC-13 to DEC-15 (amended by 008) and the Unreleased entry describe several issues and Refs lines; walkthrough refs example is a bare reference (2026-12-04) (2026-12-04)

- [x] **T4** Run the specify skill on several references → AC-5
  - files: none (a throwaway project)
  - check: manual: following step 2a in a throwaway project with ticketing on, on `JoDi-SDD/JoDi-SDD#51`, the URL of issue 52 (`https://github.com/JoDi-SDD/JoDi-SDD/issues/52`), and pull request `JoDi-SDD/JoDi-SDD#60`, gives one tagged paraphrase approved once, a question about the pull request instead of dropping it, and `tickets`, `refs`, and one `tickets_read` time as the step says.
  - checked: Claude ran step 2a in a throwaway project on JoDi-SDD/JoDi-SDD#51, the URL of issue 52, and JoDi-SDD/JoDi-SDD#60: both issues read with gh; #60 found to be a pull request and asked about (JoDi27: leave it out), not dropped; one tagged paraphrase approved once by JoDi27 (both in full); spec got tickets [JoDi-SDD/JoDi-SDD#51, JoDi-SDD/JoDi-SDD#52] and one tickets_read 2026-12-04T10:06:27Z; board and jsdd pr show both (2026-12-04) (2026-12-04)

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | Step 2a of `skills/specify/SKILL.md` read at verify (reviewer and Claude); `check-skills.sh` passes |
| AC-2 | pass | Step 2a bad-reference bullet read at verify (reviewer and Claude) |
| AC-3 | pass | `bash tests/scenarios/run.sh 14`: step "jsdd pr adds a Refs line per issue reference in refs, once each, after the Closes lines" |
| AC-4 | pass | `bash tests/scenarios/run.sh 14`: step "no Refs line while ticketing is off" |
| AC-5 | pass (partly) | T4 manual run (JoDi27 approved the paraphrase); no partly covered issue was run: verify-report G1 |
