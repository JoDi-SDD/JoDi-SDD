# Plan

What is being built now, toward the milestone in [docs/product/intent.md](docs/product/intent.md): an enforced spec schema, a lighter track for small changes, and a fresh context for each task.

Smaller follow-ups and open questions are in [BACKLOG.md](BACKLOG.md), longer-term ideas in [ROADMAP.md](ROADMAP.md), and settled choices in [decisions.md](docs/product/decisions.md).

| Phase | Goal | Status |
| --- | --- | --- |
| 0. Baselines | Record what the touched areas do today | Done |
| 1. Next milestone | Spec schema, light track, fresh contexts | **In progress:** the deeper spec checks are left |
| 2+. Later | Work through `BACKLOG.md` "Next" | Not started |

**How to read an item.** Each one is delivered by one or more specs in `specs/` ([specs/README.md](specs/README.md)), and `specs/STATUS.md` shows their progress. After the `·` come the requirements it covers, from [requirements.md](docs/product/requirements.md): a full ID means that one, and a group such as `FR-AUTH` means all of it. `jsdd coverage --phase 1 --missing` lists the Phase 1 requirements that still need a spec.

## Phase 1: Next milestone

### To do

- [ ] **Deeper spec checks.** The rest of the spec schema, all Should or Could: `jsdd validate --depth` for a spec's sections, content, and traceability, and optional provenance keys. · FR-SPEC-34, FR-SPEC-35, FR-SPEC-36, FR-SPEC-37

### Done

- [x] **An enforced spec schema.** `jsdd validate`, and invalid specs blocked: spec [011](specs/011-spec-frontmatter-checked-and-enforced/spec.md). Checks on commit and in CI: spec [012](specs/012-specs-checked-on-commit-and-in-ci/spec.md). · FR-SPEC-28, FR-SPEC-29, FR-SPEC-30, FR-SPEC-31, FR-SPEC-32, FR-SPEC-33
- [x] **A fresh context for each task** (ROADMAP idea 3), off by default: spec [013](specs/013-a-fresh-context-for-each-task/spec.md). · FR-SPEC-24, FR-SPEC-25, FR-SPEC-38, FR-SPEC-39
- [x] **A light track for small changes** (ROADMAP idea 2). Spec [015](specs/015-a-light-track-for-small-changes/spec.md); its plan settled ND-01 (DEC-28) and ND-02 (DEC-29). · FR-SPEC-20, FR-SPEC-21, FR-SPEC-22, FR-SPEC-23

## Phase 0: Baselines

Done. Each baseline spec (001 to 004) records an area's behavior as requirement rows, checked by the existing tests.

- [x] **Baseline: Spec lifecycle and board** · FR-SPEC-01, FR-SPEC-02, FR-SPEC-03, FR-SPEC-04, FR-SPEC-05, FR-SPEC-06, FR-SPEC-07, FR-SPEC-08, FR-SPEC-09, FR-SPEC-10, FR-SPEC-11, FR-SPEC-12, FR-SPEC-13, FR-SPEC-14, FR-SPEC-15, FR-SPEC-16, FR-SPEC-17, FR-SPEC-18
- [x] **Baseline: Parallel sessions and claims** · FR-CLAIM-01, FR-CLAIM-02, FR-CLAIM-03, FR-CLAIM-04, FR-CLAIM-05, FR-CLAIM-06, FR-CLAIM-07, FR-CLAIM-08, FR-CLAIM-09, FR-CLAIM-10, FR-CLAIM-11, FR-CLAIM-12, FR-CLAIM-13, FR-CLAIM-14, FR-CLAIM-15
- [x] **Baseline: Modes and unattended work** · FR-AUTO-01, FR-AUTO-02, FR-AUTO-03, FR-AUTO-04, FR-AUTO-05, FR-AUTO-06, FR-AUTO-07, FR-AUTO-08, FR-AUTO-09, FR-AUTO-10, FR-AUTO-11, FR-AUTO-12, FR-AUTO-13, FR-AUTO-14, FR-AUTO-15, FR-AUTO-16, FR-AUTO-17
- [x] **Baseline: Session guardrails** · FR-HOOK-01, FR-HOOK-02, FR-HOOK-03, FR-HOOK-04, FR-HOOK-05, FR-HOOK-06, FR-HOOK-07, FR-HOOK-08, FR-HOOK-09, FR-HOOK-10, FR-HOOK-11, FR-HOOK-12, FR-HOOK-13, FR-HOOK-14
