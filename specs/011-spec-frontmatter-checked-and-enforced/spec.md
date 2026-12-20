---
id: 011
title: "Spec frontmatter checked and enforced"
type: feature
status: draft
phase: 1
depends_on: []
refs: ["FR-SPEC-03", "FR-SPEC-16", "FR-AUTO-08", "FR-ISSUE-02", "FR-SPEC-28", "FR-SPEC-29", "FR-SPEC-30", "FR-SPEC-31", "FR-SPEC-32"]
updated: 2026-12-19
---

# 011 · Spec frontmatter checked and enforced

## Problem

`jsdd` reads each spec's frontmatter but never rejects it. A spec with `type: widget` and `status: banana` shows on the board like any other, with a warning for the status and nothing for the type, and the plan and implement skills go on with it. A `depends_on` that names a missing spec waits forever, and a `refs` list written as a YAML block list is ignored without a word, so coverage hides its rows (both found by spec 001, in BACKLOG.md "Next"). Today only the `sdd-reviewer` helper might notice a malformed spec, and it is a model, not a check (constitution P1).

Every setting planned after this one, such as a project tier, adds frontmatter keys, and a key nothing enforces is only text. This spec is the first slice of PLAN.md Phase 1 "An enforced spec schema": a check of the frontmatter, and a block on moving a spec forward when it fails. It adds FR-SPEC-28 to FR-SPEC-32, and modifies FR-SPEC-03, FR-SPEC-16 (a validity field in `status --json`), FR-AUTO-08 (a new queue skip), and FR-ISSUE-02 (a malformed `tickets` entry now fails instead of being ignored). Per DEC-21, the check blocks from the release that ships it, so the check and the block are one spec. Per DEC-22, the plan and implement skills and `jsdd claim`, `jsdd pr`, and `jsdd auto run` refuse an invalid spec.

## Scope

**In:**

- A `jsdd validate` command that checks the frontmatter of one spec or of every spec, with text and `--json` output.
- Refusing an invalid spec in the plan and implement skills and in `jsdd claim`, `jsdd pr`, and `jsdd auto run`.
- Marking an invalid spec on the board, in `status --json`, and from the post-edit hook.
- An upgrade notice and an `### Upgrading` note for existing projects.
- `docs/machine-output.md` gains the `jsdd.validate/1` schema and the new board field.

**Out:**

- An optional git hook and a CI example (FR-SPEC-33): a later spec under the same PLAN.md item.
- Checks on a spec's body: sections, required content, and traceability (FR-SPEC-34 to FR-SPEC-36): a later spec under the same PLAN.md item.
- Provenance keys (FR-SPEC-37): a later spec under the same PLAN.md item.
- Checks on `plan.md` and `tasks.md`. Their task blocks are already parsed by `jsdd`; checking them belongs with the body checks.
- Keys added by later work, such as a tier or a flavor. Each brings its own check; unknown keys pass here (R6).
- Fixing specs in the dependent repositories. They get the upgrade notice like any other project.

## User scenarios

### S1 · Check the specs by hand

A developer wants to know whether their specs are well formed before planning, so that nothing stops them later.

1. They run `jsdd validate`.
2. It lists every problem in every spec: the file, the key, the bad value, and what is allowed.
3. They fix the frontmatter and run it again; it reports nothing and exits 0.

### S2 · The plan skill meets an invalid spec

A developer runs the plan skill on a spec whose status was mistyped.

1. The skill runs `jsdd validate` on the spec before anything else.
2. It stops, shows the problems, and says to fix the frontmatter (by hand or with the specify skill) and run it again.
3. Nothing is planned and no status changes.

### S3 · A run outside the skills

A script or an unattended run calls `jsdd claim`, `jsdd pr`, or `jsdd auto run` on an invalid spec.

1. The command refuses with a non-zero exit, names the problems, and points to `jsdd validate`.
2. In `--json`, the refusal carries the same problems, so a client can show them.

### S4 · An existing project upgrades

A team upgrades to the release that ships the check.

1. The session-start hook shows the upgrade notice once: specs with invalid frontmatter now block, run `jsdd validate`.
2. The board marks any invalid spec, so they see which ones to fix.
3. The changelog's `### Upgrading` note says what changed and how to fix the common problems, such as a block list in `refs`.

### S5 · A spec is edited

An agent writes a spec file with a bad value.

1. The post-edit hook runs the check on that spec and reports its problems in the session, as it reports a refreshed board today.

## Requirements

- **R1** (FR-SPEC-28) When `jsdd validate` is run with a spec ID, the kit shall check that spec's frontmatter; without an ID, it shall check every spec in `specs/`.
- **R2** (FR-SPEC-28) The kit shall treat a spec as invalid when any of `id`, `title`, `type`, `status`, or `updated` is missing or empty.
- **R3** (FR-SPEC-28, FR-SPEC-03) The kit shall treat a spec as invalid when its `type` is not one of the kit's spec types or its `status` is not one of the kit's statuses.
- **R4** (FR-SPEC-28) The kit shall treat a spec as invalid when its `id` differs from the ID its folder name starts with.
- **R5** (FR-SPEC-28, FR-ISSUE-02) The kit shall treat a spec as invalid when `updated` is not a calendar date; when `phase` is set and is not a whole number; when `depends_on`, `refs`, or `tickets` is not a one-line list; when an ID in `depends_on` names no spec; when an entry in `tickets` is not an issue reference of the configured ticketing system; or when `tickets_read` is set and is not a UTC time, quoted or not.
- **R6** (FR-SPEC-28) The kit shall accept frontmatter keys it does not know.
- **R7** (FR-SPEC-28) When `jsdd validate` finds problems, it shall list every one, each naming the file, the key, the bad value, and the allowed values or form, and exit non-zero; when it finds none, it shall exit 0.
- **R8** (FR-SPEC-29) When `jsdd validate` is run with `--json`, the kit shall print a `jsdd.validate/1` document with one entry per spec checked, its problems, and an overall result, with the same exit codes as the text output.
- **R9** (FR-SPEC-30) When the plan or implement skill starts on a spec, it shall run `jsdd validate` on that spec first and, if it fails, stop with its problems and change nothing.
- **R10** (FR-SPEC-30, FR-AUTO-08) If a spec is invalid, then, except as R11 allows, `jsdd claim`, `jsdd pr`, and `jsdd auto run` on it shall refuse with a non-zero exit, name its problems, and point to `jsdd validate`; for those that have JSON output (`jsdd claim`, `jsdd auto run`), the refusal in `--json` shall carry the problems. An unattended loop shall not take an invalid spec.
- **R11** (FR-SPEC-30) While an invalid spec's status is `draft`, or is not one of the kit's statuses, `jsdd claim` on it shall still succeed, so the specify skill can claim and fix it; R10's refusal of `jsdd claim` applies once the status is past draft.
- **R12** (FR-SPEC-31, FR-SPEC-16) While a spec is invalid, `jsdd status` shall mark it as invalid on its row and count invalid specs, and `status --json` shall say whether each spec is valid, as an added field.
- **R13** (FR-SPEC-31) When a spec file is written in a session, the post-edit hook shall check that spec and report its problems, if any.
- **R14** (FR-SPEC-32) The release that ships R9 and R10 shall add an upgrade notice telling existing projects to run `jsdd validate`, and an `### Upgrading` note naming what now blocks and how to fix the common problems.

## Acceptance criteria

- **AC-1** Given a spec with `type: widget` and `status: banana`, when `jsdd validate` runs, then it reports both keys with their bad values and allowed values and exits non-zero. (R1, R3, R7)
- **AC-2** Given a spec missing `title` and one with an empty `status`, when `jsdd validate` runs with no ID, then both specs are reported, each naming the key. (R1, R2, R7)
- **AC-3** Given a spec with `id: 012` in folder `011-x`, when `jsdd validate 011` runs, then it reports the mismatch. (R4)
- **AC-4** Given specs with `updated: soon`, `phase: one`, a block list in `refs`, `depends_on: ["099"]` where no spec 099 exists, `tickets: ["issue 4"]`, and `tickets_read: "yesterday"`, when `jsdd validate` runs, then each problem is reported. (R5)
- **AC-5** Given a spec with an extra key `owner: sam` and otherwise valid frontmatter, when `jsdd validate` runs, then it reports nothing and exits 0. (R6, R7)
- **AC-6** Given every spec in this repository at the time of the change, when `jsdd validate` runs, then it exits 0. (R1, R7)
- **AC-7** Given the specs of AC-1, when `jsdd validate --json` runs, then it prints a `jsdd.validate/1` document listing the same problems, with the same exit code, and `docs/machine-output.md` lists the schema. (R8)
- **AC-8** Given an invalid spec, when the plan skill or the implement skill is run on it, then the skill reports the problems and stops before changing any file. (R9)
- **AC-9** Given an invalid spec with status `planned`, when `jsdd claim`, `jsdd pr`, or `jsdd auto run` is run on it, then each exits non-zero naming the problems and `jsdd validate`; with `--json`, the refusals of `jsdd claim` and `jsdd auto run` carry the problems; and `jsdd auto queue` skips the spec. (R10)
- **AC-10** Given an invalid spec with status `draft`, and another with `status: banana`, when `jsdd claim` runs on each, then both claims succeed; given an invalid spec with status `planned`, when `jsdd claim` runs on it, then it is refused. (R10, R11)
- **AC-11** Given one invalid spec among valid ones, when `jsdd status` runs, then its row is marked invalid and the count of invalid specs is shown, and `status --json` marks only that spec as not valid, with the existing fields unchanged. (R12)
- **AC-12** Given a session where a spec file is written with `status: banana`, when the post-edit hook runs, then it reports the problem. (R13)
- **AC-13** Given the release, when a clone first starts a session on it while a spec is invalid, then the upgrade notice is shown once (and not at all while every spec is valid), and the changelog entry has an `### Upgrading` note. (R14)

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SPEC-03 | modifies | R3 |
| FR-SPEC-16 | modifies | R12 |
| FR-AUTO-08 | modifies | R10 |
| FR-ISSUE-02 | modifies | R5 |
| FR-SPEC-28 | adds | R1, R2, R3, R4, R5, R6, R7 |
| FR-SPEC-29 | adds | R8 |
| FR-SPEC-30 | adds | R9, R10, R11 |
| FR-SPEC-31 | adds | R12, R13 |
| FR-SPEC-32 | adds | R14 |

## Open questions

- Q: Which commands refuse an invalid spec? A: The plan and implement skills, and `jsdd claim`, `jsdd pr`, and `jsdd auto run` (DEC-22, decided by the owner, 2026-12-19).
- Q: Does an unknown frontmatter key fail the check? A: No, unknown keys pass, so later keys and other tools' keys don't break older kits (decided by the owner, 2026-12-19).
- Q: Is the spec split from the rest of the schema item? A: Yes: this spec takes FR-SPEC-28 to FR-SPEC-32, which ship together (DEC-21); FR-SPEC-33 to FR-SPEC-37 get later specs (decided by the owner, 2026-12-19).
- Q: Which claims still work on an invalid spec, so the specify skill can fix it? A: Every claim, while its status is `draft` or not one of the kit's statuses; past draft, claims are refused (decided by the owner, 2026-12-19).

## Changelog

- 2026-12-19 Created. Split from the schema item (FR-SPEC-28 to FR-SPEC-32 here); blocking points per DEC-22; unknown keys pass; FR-SPEC-03 reworded.
- 2026-12-19 Clarified: claims on an invalid spec still work while its status is draft or unknown (R11, AC-9, AC-10).
- 2026-12-19 Approved (by Jose Carpinteiro, in the session, then planned with /jsdd:plan).
- 2026-12-19 Planning (sdd-reviewer plan round 1): R10's JSON clause narrowed to the commands that have JSON output (`jsdd pr` has none, DEC-20), and an unattended loop skips an invalid spec; R5 tagged FR-ISSUE-02 and `tickets_read` accepted quoted or not; R12 tagged FR-SPEC-16; AC-13 shows the notice only while a spec is invalid; FR-SPEC-16, FR-AUTO-08, and FR-ISSUE-02 added as modifies.
- 2026-12-19 Planned: plan.md and tasks.md (8 tasks), after one sdd-reviewer plan round.
- 2026-12-19 Implementing (plan approved by running /jsdd:implement).
- 2026-12-20 Verification round 1 found gaps; spec changes approved (G2, G4), see verify-report.md.
