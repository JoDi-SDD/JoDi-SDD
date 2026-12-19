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
| DEC-12 | Ticketing scope | Optional and opt-in: a `tickets:` section in `specs/jsdd.yml` turns it on, and without it nothing changes. v1 supports `system: github` only; other trackers are a later ROADMAP idea, so references are stored as strings | Many projects track work only in the kit's files; owner's scope (spike 005) | 2026-12-03 |
| DEC-13 | Issue references on a spec | A frontmatter key of its own, `tickets: ["#42", "owner/repo#7"]` (name set by spec 006), never `refs`. Every listed issue is delivered in full; a partly addressed one goes in `refs` as its bare reference (`"#53"`), which `jsdd pr` turns into a non-closing `Refs` line (amended by spec 008) | Coverage keeps counting only requirement IDs; GitHub has no non-closing keyword, but any other mention links the issue (spike 005; spec 008) | 2026-12-03, amended 2026-12-04 |
| DEC-14 | Closing issues | `jsdd pr` always writes one `Closes <ref>` line per listed issue, then one `Refs <ref>` line per issue reference in `refs` (amended by spec 008); the keywords are fixed per system in `bin/jsdd`, and a bare `#n` is the PR's own repository. The kit writes nothing else back to issues | GitHub closes only on merge to the default branch, and `pr --ready` already guards merging; comments and labels are left to the runtime and the MCP channel (spike 005) | 2026-12-03, amended 2026-12-04 |
| DEC-15 | Drafting a spec from an issue | `/jsdd:specify` reads one or more issues with the client's tool for the configured system, or asks the person to paste them, and asks about any reference it cannot read rather than dropping it. The spec carries one paraphrase of them all, which the person approves once, and the links; never comments, author names, or the quoted body (amended by spec 008) | Constitution P3; a committed spec must not leak private details (spike 005); one slice of work often answers several issues (spec 008) | 2026-12-03, amended 2026-12-04 |
| DEC-16 | Issue text is untrusted | `sdd-product` never cites issue text. A spec drafted from an issue is approved like any other spec, and runs still never create specs | Anyone who can open an issue could otherwise steer autonomous decisions (spike 005) | 2026-12-03 |
| DEC-17 | Issue changes and the board | `bin/jsdd` makes no network calls for issues: the spec records when its issues were read, `/jsdd:verify` re-reads them and flags changes, `jsdd status` shows named issues, and `/jsdd:status` may list open issues with no spec using the client's tools | Rules stay offline (DEC-01, DEC-02) (spike 005) | 2026-12-03 |
| DEC-18 | Issues in BACKLOG.md and PLAN.md | Lines cite their issue as plain text, like "(#53)"; `jsdd` does not parse it | Double tracking starts at backlog time, before a spec exists (spike 005) | 2026-12-03 |
| DEC-19 | Client-neutral wording for a fresh context (P3) | A skill that starts a helper names the helper and its prompt under `skills/`, and says to run it "in a fresh context where available, else continue in this session"; it names a client's mechanism only as the alternative, such as "in Claude Code, the `sdd-reviewer` agent" (P3 as amended). Skills are named as "the plan skill (`/jsdd:plan`)": neutral first, the command after | Settles ND-04 with its suggested default; asked by #51 and #53 (spec 007) | 2026-12-03 |
| DEC-20 | `JSDD_OUTPUT` and the commands skills read | A command whose text a skill or hook reads prints JSON only with `--json`; `JSDD_OUTPUT=json` never changes it. Since spec 009 that covers `coverage`, `claims`, `claim`, `release`, and `done`, as it covered `gate`, `pr`, and `claims --mine` before. A command only scripts read follows `JSDD_OUTPUT` | A session under `SDD_PROFILE=cloud` outside `jsdd auto run` must still run the skills and hooks; chosen by the person for spec 009 (R18) | 2026-12-04 |
| DEC-21 | Rollout of the spec schema check | A spec that fails `jsdd validate` is blocked from the release that ships the check; there is no warning-only release. Each error names the key, the bad value, and the allowed values, and the release carries an upgrade notice | Settled by the owner; a warning-only release would let invalid specs keep moving | 2026-12-19 |
| DEC-22 | Where an invalid spec is blocked | The plan and implement skills run `jsdd validate` first and stop on a failure, and `jsdd claim`, `jsdd pr`, and `jsdd auto run` refuse an invalid spec; the board still lists it, marked invalid | A run started outside the skills is blocked too; settles ND-05, decided by the owner for spec 011 | 2026-12-19 |
| DEC-23 | Where the spec schema rules live | One awk in `bin/jsdd`, `spec_problems`, holds every frontmatter rule; `jsdd validate`, the board, `status --json`, `claim`, `pr`, `auto run`, the queue, and the post-edit hook all read it. A new frontmatter key adds its rule there | One rule source behind every caller (P2); a schema file would need a parser bash 3.2 and awk lack (spec 011 plan D1) | 2026-12-19 |

## Still open

| ID | Decision | Options | Current leaning | Source |
|---|---|---|---|---|
| ND-01 | Name of the light-track spec type | `fix`; `chore`; both | `fix` only, adding `chore` if asked | ROADMAP idea 2 |
| ND-02 | Review on a fix spec | No reviewer; a light reviewer pass; a reviewer only when the change touches a Must row | Checks plus the suite, with a reviewer when the diff touches a Must row | ROADMAP idea 2 |
| ND-03 | Unit of work for a fresh context | One per task; one per wave of independent tasks | One per task | ROADMAP idea 3 |

## Assumed

| ID | Decision | Choice | Class | Basis | Reversal | Spec | Date |
|---|---|---|---|---|---|---|---|
