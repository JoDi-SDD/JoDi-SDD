# Requirements

> The product-level list of what the product must do. Specs in `specs/` make these rows testable and link back by ID; progress comes from `jsdd coverage`, never from a status column here.

**Format.** `jsdd coverage` reads every table row whose first cell is an ID like `FR-AUTH-01` or `NFR-SEC-01`. Functional rows have four cells (ID, requirement, source, priority); the priority is `M` Must, `S` Should, `C` Could, or `W` Won't. NFR rows may leave out source and priority. IDs never change once a spec cites them: reword a row in place, or add a new one (`FR-AUTH-01b`) for a split.

**Brownfield.** The kit existed before these documents. Only the next milestone's new behavior is listed here. What an area does today is recorded by its baseline (`/jsdd:baseline <area>`, listed in PLAN.md Phase 0), which adds rows numbered from 01. New rows start at 20 so the two never collide.

## 1. Functional requirements

### 1.1 Spec lifecycle and board (FR-SPEC)

`skills/{specify,plan,implement,verify,status}/`, `agents/sdd-reviewer.md`, `templates/`, and the lifecycle commands in `bin/jsdd`. Baseline pending.

| ID | Requirement | Source | Pri |
|---|---|---|---|
| FR-SPEC-20 | `jsdd new fix <title>` creates a short spec for a small change, with no separate `plan.md` (type name per ND-01). | ROADMAP idea 2 | M |
| FR-SPEC-21 | Each task of a fix spec carries a check, and `jsdd done` ticks it only when that check passes. | ROADMAP idea 2 | M |
| FR-SPEC-22 | `/jsdd:verify` on a fix spec runs its checks and the full suite without a full reviewer pass (review depth per ND-02). | ROADMAP idea 2 | M |
| FR-SPEC-23 | A fix spec cites requirements, and counts in `jsdd coverage` and on the board like any other spec. | ROADMAP idea 2 | M |
| FR-SPEC-24 | `/jsdd:implement` hands each task to a fresh context, given the spec, the task's plan excerpt, and its acceptance criteria (unit per ND-03, wording per ND-04). | ROADMAP idea 3 | M |
| FR-SPEC-25 | During `/jsdd:implement`, the coordinating session claims tasks, hands them out, and runs `jsdd done`; it does not edit code itself. | ROADMAP idea 3 | M |

### 1.2 Parallel sessions and claims (FR-CLAIM)

`bin/jsdd` claim commands, `hooks/stop-claims.sh`. Touched by FR-SPEC-25 (who owns a claim taken for a subagent). Baseline pending; no new rows yet.

### 1.3 Modes and unattended work (FR-AUTO)

`skills/auto/`, `agents/sdd-product.md`, modes, gates, charter, and runs in `bin/jsdd`. Touched because autopilot and autonomous runs drive `/jsdd:implement` and will meet fix specs. Baseline pending; no new rows yet.

### 1.4 Session guardrails (FR-HOOK)

`hooks/{session-start,post-edit-status,pre-commit-message}.sh`. Touched because the commit-message check must accept commits for fix specs. Baseline pending; no new rows yet.

### Areas the milestone does not touch

Project setup and docs folder (FR-INIT), existing code and research (FR-BASE), and the machine and cloud interface (FR-MACH) have no rows. Each gets a baseline when work first touches it.

## 2. Non-functional requirements

None recorded yet. Product-wide qualities are the product articles in `specs/constitution.md`.

## 3. Open questions

See `docs/product/decisions.md` "Still open" (ND-01 to ND-04).
