# Plan

Phased plan toward the next milestone described in [docs/product/intent.md](docs/product/intent.md): an enforced spec schema, a lighter track for small changes, and a fresh context for each task. Open questions and spikes live in [BACKLOG.md](BACKLOG.md); settled choices live in [docs/product/decisions.md](docs/product/decisions.md). The longer idea list stays in [ROADMAP.md](ROADMAP.md).

Each checklist item is delivered through one or more specs in `specs/` (see [specs/README.md](specs/README.md)); `specs/STATUS.md` shows progress. A spec's `refs` quote the item it delivers and the requirement IDs from [docs/product/requirements.md](docs/product/requirements.md) it covers.

Items end with the requirements they cover after a `·`: a group such as `FR-AUTH` means every requirement in it, and a full ID means only that one. `jsdd coverage --phase 1 --priority M --missing` lists the Phase 1 Musts that still need a spec.

| Phase | Goal | Status |
| --- | --- | --- |
| 0. Baseline, spikes, and foundations | Record what the touched areas do today, and settle the milestone's open decisions | Baselines done (specs 001 to 004); ND-01 to ND-04 open |
| 1. Next milestone | An enforced spec schema, then a light track for small changes, then a fresh context for each task | Not started |
| 2+. Later | Work through `BACKLOG.md` "Next", in priority order | Not started |

## Phase 0: Baseline, spikes, and foundations

### Baselines

Each is a baseline spec run with `/jsdd:baseline <area>`: it records the area's current behavior as requirement rows, checked by the existing tests.

- [x] **Baseline: Spec lifecycle and board** · FR-SPEC-01, FR-SPEC-02, FR-SPEC-03, FR-SPEC-04, FR-SPEC-05, FR-SPEC-06, FR-SPEC-07, FR-SPEC-08, FR-SPEC-09, FR-SPEC-10, FR-SPEC-11, FR-SPEC-12, FR-SPEC-13, FR-SPEC-14, FR-SPEC-15, FR-SPEC-16, FR-SPEC-17, FR-SPEC-18
- [x] **Baseline: Parallel sessions and claims** · FR-CLAIM-01, FR-CLAIM-02, FR-CLAIM-03, FR-CLAIM-04, FR-CLAIM-05, FR-CLAIM-06, FR-CLAIM-07, FR-CLAIM-08, FR-CLAIM-09, FR-CLAIM-10, FR-CLAIM-11, FR-CLAIM-12, FR-CLAIM-13, FR-CLAIM-14, FR-CLAIM-15
- [x] **Baseline: Modes and unattended work** · FR-AUTO-01, FR-AUTO-02, FR-AUTO-03, FR-AUTO-04, FR-AUTO-05, FR-AUTO-06, FR-AUTO-07, FR-AUTO-08, FR-AUTO-09, FR-AUTO-10, FR-AUTO-11, FR-AUTO-12, FR-AUTO-13, FR-AUTO-14, FR-AUTO-15, FR-AUTO-16, FR-AUTO-17
- [x] **Baseline: Session guardrails** · FR-HOOK-01, FR-HOOK-02, FR-HOOK-03, FR-HOOK-04, FR-HOOK-05, FR-HOOK-06, FR-HOOK-07, FR-HOOK-08, FR-HOOK-09, FR-HOOK-10, FR-HOOK-11, FR-HOOK-12, FR-HOOK-13, FR-HOOK-14

### Spikes

None. Open decisions ND-01 to ND-04 are settled in the plans of the Phase 1 specs, or by a spike if one turns out to need research.

### Foundations

None: the repository, CI, and test command already exist.

### Exit criteria

- The four baselines are done, and their acceptance tests pass in `bash tests/scenarios/run.sh`.
- ND-01 to ND-04 are decided (DEC rows in `docs/product/decisions.md`).

## Phase 1: Next milestone

- [x] **An enforced spec schema.** `jsdd validate`, blocking from the release that ships it (DEC-21); the frontmatter check and the block land in one release. Its Musts (FR-SPEC-28, FR-SPEC-30, FR-SPEC-32) and FR-SPEC-29 and FR-SPEC-31 are done by spec [011](specs/011-spec-frontmatter-checked-and-enforced/spec.md); FR-SPEC-33 (a git hook and a CI example, for specs edited outside an agent) is done by spec [012](specs/012-specs-checked-on-commit-and-in-ci/spec.md); FR-SPEC-34 to FR-SPEC-37 (Should and Could) still need their specs. · FR-SPEC-28, FR-SPEC-29, FR-SPEC-30, FR-SPEC-31, FR-SPEC-32, FR-SPEC-33, FR-SPEC-34, FR-SPEC-35, FR-SPEC-36, FR-SPEC-37
- [ ] **A light track for small changes** (ROADMAP idea 2). · FR-SPEC-20, FR-SPEC-21, FR-SPEC-22, FR-SPEC-23
- [x] **A fresh context for each task** (ROADMAP idea 3). Done by spec [013](specs/013-a-fresh-context-for-each-task/spec.md), off by default. · FR-SPEC-24, FR-SPEC-25, FR-SPEC-38, FR-SPEC-39
