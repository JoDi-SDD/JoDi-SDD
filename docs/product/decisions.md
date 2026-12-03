# Decisions

The register of decisions. Settled choices get a `DEC-nn` row; open ones keep their `ND-nn` row under "Still open", with a one-line item in [BACKLOG.md](../../BACKLOG.md). A spike's Recommendation, or a plan's cross-cutting Decisions row, settles an ND into a DEC here with the same reasoning, and the BACKLOG item is ticked in the same change. Plans cite the `DEC-nn` they rely on. In autonomous mode, the `sdd-product` agent's decisions go under "Assumed" as `AS-nn` rows until the owner confirms one (it becomes a `DEC-nn` row) or rejects it (it is removed, with a BACKLOG item or a spec to undo it).

## Decided

| ID | Decision | Choice | Why | Date |
|---|---|---|---|---|
| DEC-01 | Implementation | One bash script, `bin/jsdd`, with no build step and no service | Chosen before the kit; README "How it works", CONTRIBUTING "Conventions" | 2026-12-03 |
| DEC-02 | Required tools | bash 3.2 and POSIX awk for every command; jq only for JSON output, the headless runner, and the plugin's hooks; Python only in the plugin's commit-message check, which is also the only place the commit-message rule lives: a known exception to "rules live in `bin/jsdd`" (spec 004) | Chosen before the kit; README "Requirements" | 2026-12-03 |
| DEC-03 | Distribution | A Claude Code plugin from the repository's own marketplace, plus a core tarball (`jsdd-core-vX.Y.Z.tar.gz`) per release for other channels | Chosen before the kit; `.claude-plugin/marketplace.json`, `docs/machine-output.md` | 2026-12-03 |
| DEC-04 | Where state lives | Markdown in the project (`specs/`, `PLAN.md`, generated `specs/STATUS.md`), with settings in `specs/jsdd.yml` | Chosen before the kit; CONTRIBUTING "Adding a flow" | 2026-12-03 |
| DEC-05 | Claim storage | Local claims in `$GIT_COMMON/sdd-claims` (shared across worktrees), `specs/.claims` without git; remote claims as refs under `refs/sdd-claims/` | Chosen before the kit; `bin/jsdd` | 2026-12-03 |
| DEC-06 | Settings precedence | Environment, then personal git config or `$SDD_PROFILE`, then `specs/jsdd.yml`, then the built-in default | Chosen before the kit; `bin/jsdd`, ROADMAP idea 13 "Profiles" | 2026-12-03 |
| DEC-07 | Modes and gates | Modes manual, autopilot, autonomous (the last two need consent); each gate's policy is ask, auto, or park, from tables in `bin/jsdd` | Chosen before the kit; ROADMAP idea 12 | 2026-12-03 |
| DEC-08 | Releases | Every merge to `main` releases, patch by default, minor or major by label; the version is stamped into `plugin.json` and `JSDD_VERSION` | Chosen before the kit; CONTRIBUTING "Releasing" | 2026-12-03 |
| DEC-09 | Upgrade notices | An id in `NOTICES` plus a `notice_<id>` function, shown once per clone by the session-start hook | Chosen before the kit; CONTRIBUTING | 2026-12-03 |
| DEC-10 | CI platforms | Linux, macOS (bash 3.2), and Windows Git Bash, with Windows split across three jobs | Chosen before the kit; `.github/workflows/ci.yml` | 2026-12-03 |
| DEC-11 | Roadmap home | `ROADMAP.md` stays the public idea list; `BACKLOG.md` links to it rather than copying it, and `PLAN.md` holds only the next milestone | Decided at kit init | 2026-12-03 |

## Still open

| ID | Decision | Options | Current leaning | Source |
|---|---|---|---|---|
| ND-01 | Name of the light-track spec type | `fix`; `chore`; both | `fix` only, adding `chore` if asked | ROADMAP idea 2 |
| ND-02 | Review on a fix spec | No reviewer; a light reviewer pass; a reviewer only when the change touches a Must row | Checks plus the suite, with a reviewer when the diff touches a Must row | ROADMAP idea 2 |
| ND-03 | Unit of work for a fresh context | One per task; one per wave of independent tasks | One per task | ROADMAP idea 3 |
| ND-04 | Client-neutral wording for a fresh context (P3) | Name no mechanism; "fresh context where available, else continue in this session"; a capability flag the channel sets | "Fresh context where available, else continue in this session" | ROADMAP idea 3, P3 |

## Assumed

| ID | Decision | Choice | Class | Basis | Reversal | Spec | Date |
|---|---|---|---|---|---|---|---|
