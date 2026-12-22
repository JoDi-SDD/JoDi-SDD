# Roadmap

Feature ideas for JoDi-SDD that are open for discussion. Nothing here is committed to: open an issue before starting one, as described in [CONTRIBUTING.md](CONTRIBUTING.md). What is being built now is in [PLAN.md](PLAN.md), and smaller follow-ups are in [BACKLOG.md](BACKLOG.md).

Many of the ideas come from other spec-driven development frameworks: [Spec Kit](https://github.com/github/spec-kit), Kiro (and cc-sdd), OpenSpec, BMAD, Taskmaster, Tessl, and GSD.

## Open ideas

| # | Idea | Value | State |
| --- | --- | --- | --- |
| [2](#2-a-lighter-track-for-small-changes) | A lighter track for small changes | High | **Next**, in PLAN.md Phase 1 |
| [4](#4-drift-detection-after-done) | Drift detection after `done` | High | Not started |
| [5](#5-path-scoped-standards) | Path-scoped standards | Medium | Not started |
| [6](#6-a-spec-quality-review-before-planning) | A spec-quality review before planning | Medium | Built for autonomous runs only |
| [7](#7-checking-nfrs-and-risks) | Checking NFRs and risks | Medium | Not started |
| [8](#8-exporting-tasks-to-issues) | Exporting tasks to issues | Medium | PR bodies built, issues not |
| [10](#10-codex-and-copilot-support) | Codex and Copilot support | Medium | Groundwork built |
| [11](#11-a-dependency-graph-of-specs-and-tasks) | A dependency graph of specs and tasks | Medium | Not started |
| [12](#12-autonomous-mode-what-is-left) | Autonomous mode: what is left | Medium | Mode built, small parts open |
| [13](#13-cloud-native-runs-what-is-left) | Cloud-native runs: what is left | Medium | Runner built, small parts open |
| [15](#15-specs-from-other-ticketing-systems) | Specs from other ticketing systems | Medium | GitHub built, others not |

Idea numbers never change, because specs and decisions cite them. A missing number is under [Shipped](#shipped).

**Suggested order:** idea 2 first, because it gets the kit used for everyday work. Then idea 6, whose reviewer already exists. Before extending autonomous mode, try it on a real project (idea 12).

### 2. A lighter track for small changes

*From OpenSpec and BMAD's quick flow.*

**Gap:** a one-line bug fix goes through specify, plan, implement, and verify like any feature. That ceremony is the most common complaint about SDD tools, and it pushes small work outside the kit.

**Shape:** a `fix` spec type with:

- a short spec and no separate plan
- one or more tasks, each with a check, so "done means the check passed" still holds
- a verify that runs the checks without a full reviewer pass

It still cites requirements and shows in `jsdd coverage`. The type's name (ND-01) and how much review it gets (ND-02) are open in [decisions.md](docs/product/decisions.md#still-open).

### 4. Drift detection after `done`

*From Kiro and Tessl.*

**Gap:** nothing notices when a later commit changes code that a closed spec described. Traceability runs from requirements to commits, but not back.

**Shape:** `jsdd drift` maps the files each spec's tasks touched, using the commits that cite them, and flags later commits that change those files while citing a different spec. `/jsdd:status` then shows which requirements may be stale. Autonomous runs that merge their own work would run it after each merge.

### 5. Path-scoped standards

*From Kiro's steering files and Agent OS standards.*

**Gap:** `specs/constitution.md` is one global file. Conventions for one area (API style, UI patterns, migrations) either crowd it or go unwritten.

**Shape:** keep each area's standards in files that load only when the agent edits that area, such as Claude Code's path-scoped rules or nested `CLAUDE.md` files. `/jsdd:baseline` drafts them from the conventions it finds.

### 6. A spec-quality review before planning

*From Spec Kit's `/speckit.clarify` and `/speckit.checklist`.*

**Built:** the reviewer's `spec` mode checks that requirements are testable, that each has an acceptance criterion, and that the error, empty, and permission cases are covered. It approves specs in autonomous mode.

**Gap:** when a person drives the kit, nothing reviews the spec before `/jsdd:plan`. A weak spec is found only at verify, where it costs the most to fix.

**Shape:** offer the same review at the start of an interactive `/jsdd:plan`. Optional checklists (security, accessibility, data retention) can add more checks.

### 7. Checking NFRs and risks

*From BMAD's QA gate.*

**Gap:** an NFR that applies to the whole product has no check you can run. The plan's "Risks and unknowns" section isn't tied to the test strategy.

**Shape:** an NFR gets a check like any task: a benchmark command, a bundle-size limit, an audit scan. The plan names which risks the test strategy must cover, and the reviewer enforces that.

### 8. Exporting tasks to issues

*From Spec Kit's `/speckit.taskstoissues`.*

**Built:** `jsdd pr <ID>` prints a pull request body from the spec, its acceptance criteria, and the evidence.

**Gap:** a team that assigns work through GitHub issues has to copy each task by hand.

**Shape:** an optional export of a spec's tasks as GitHub issues.

### 10. Codex and Copilot support

*From Agent Plugins (agent-plugins.org), the plugin format that Codex, Copilot CLI, and VS Code share.*

**Built:** the parts that don't depend on an agent. Skill text is client-neutral (spec [007](specs/007-skills-any-client-can-run/spec.md)), `jsdd template` finds templates without `${CLAUDE_PLUGIN_ROOT}`, and `$JSDD_SESSION_ID` can name the owner of claims and runs.

**Gap:** the plugin's guardrails still assume Claude Code. Worst first:

- **Claim owners split.** Neither agent documents a session ID in the model's shell, so `jsdd` falls back to `user@host` there while the hooks use the real ID. The hooks then don't recognize the session's own run, and turn off silently.
- **Edit hooks see no file path.** Codex edits with `apply_patch`, so the board isn't refreshed and a run could edit protected files.
- **Reviewers are read-only by instruction only.** Codex has no tool list per agent, and plugins aren't documented to ship agents.
- **No question tool in Codex,** so "a run never asks" rests on the skill's wording.
- **The headless runner and `jsdd auto doctor`** know only `claude -p` and Claude's credentials and permission modes.
- **Smaller:** `jsdd` may not be on the PATH, bare skill names (`plan`, `status`) can collide with others, and Codex asks the user to trust the hooks again after each upgrade.

**Shape:** one repository and one plugin for all three agents.

1. **A spike for each agent.** Install today's plugin and record what loads, how skills are invoked, which edits the hooks catch, and whether a session ID reaches the shell.
2. **Finish the neutral part.** A git `commit-msg` hook from `jsdd init` (installed as DEC-24 says), one claim owner per session, and `hooks/_lib.sh` turning each agent's hook input into one shape.
3. **Codex adapter.** Agents generated from `agents/*.md`, reviews through `codex exec --sandbox read-only`, and `jsdd auto run --agent codex`.
4. **Copilot adapter.** Its own hook format and generated agents.
5. **Tests and docs.** Scenarios with Codex-shaped hook input, and a plain list of what each agent enforces less than Claude Code.

### 11. A dependency graph of specs and tasks

*From Taskmaster's task dependencies.*

**Gap:** dependencies are recorded but never drawn. To see what blocks what across specs, or which tasks can run in parallel, you have to read the files.

**Shape:** `jsdd graph [specs|tasks] [ID ...]`:

- `specs` orders specs by `depends_on`, with each one's status and what it still waits on, and flags cycles.
- `tasks` shows each spec's tasks as steps, with a run of `[P]` tasks as one step, and each task's state.
- With no argument, it nests each spec's tasks under it.
- `--mermaid` prints the same graph as a Mermaid flowchart.

### 12. Autonomous mode: what is left

*From GSD's unattended runs and Taskmaster's task loop.*

**Built:** autopilot and autonomous modes, the charter, the product agent, and the loop. See [Autonomous mode](docs/autonomous-mode.md).

**Open:**

- **Try it on a real project,** under each preset. Count where runs park, and have the owner grade the assumed decisions. If most inferred or uncited ones are rejected, the presets should allow less. Do this before adding more autonomy.
- **A personal off switch:** a per-user setting that never allows autonomous runs, whatever the project's charter says.
- **Narrowing only:** a setting that lets a run narrow a Should or Could requirement after verify, but make no other spec change.

### 13. Cloud-native runs: what is left

*From [jsdd-runtime](https://github.com/JoDi-SDD/jsdd-runtime), and any script that drives the kit.*

**Built:** the `cloud` profile, JSON output, exit codes, run results, events, and `jsdd auto run`. See [Running jsdd from scripts and the cloud](docs/machine-output.md).

**Open:**

- `jsdd release <ID> --all --force`, to clear a dead run's claims in one command.
- `--json` on `capabilities`, `gate`, and `budget`.
- Gate decisions as events. The model writes them in Markdown today, so this needs a command that the skills call.

### 15. Specs from other ticketing systems

*From spike [005](specs/005-specs-from-a-ticketing-system/spec.md).*

**Built:** specs linked to GitHub issues. See [Linking issues](docs/linking-issues.md).

**Gap:** teams on Jira, Linear, GitLab, or Azure Boards still copy tickets by hand and add closing references themselves.

**Shape:** more values for `system` in the `tickets:` section of `specs/jsdd.yml`, each with its own closing form: Linear's magic words, Jira's key in the branch or title, GitLab's `Closes #n`, Azure Boards' `AB#n`. The client still reads the ticket, and `bin/jsdd` stays offline.

## Shipped

[CHANGELOG.md](CHANGELOG.md) has the details of each release.

| # | Idea | Since | Where to read about it |
| --- | --- | --- | --- |
| 1 | Living capability specs | 0.7.0 | `jsdd capabilities`, and this project's own [capability documents](docs/product/capabilities/) |
| 3 | A fresh context for each task (off by default) | 0.13.3 | Spec [013](specs/013-a-fresh-context-for-each-task/spec.md) |
| 9 | Claims shared through the git remote (opt-in) | 0.7.8 | [Working in parallel](specs/README.md#several-people-claims-through-the-git-remote) |
| 12 | Autopilot and autonomous modes | 0.7.7, 0.7.10 | [Autonomous mode](docs/autonomous-mode.md); [what is left](#12-autonomous-mode-what-is-left) |
| 13 | Cloud-native runs | 0.7.11 | [Scripts and the cloud](docs/machine-output.md); [what is left](#13-cloud-native-runs-what-is-left) |
| 14 | The core as a release artifact | 0.9.0 | [The core tarball](docs/machine-output.md#the-core-tarball) |

The original designs, with their trade-offs, are in [this file as of 0.13.3](https://github.com/JoDi-SDD/JoDi-SDD/blob/v0.13.3/ROADMAP.md).

## Considered and set aside

- **Other coding agents beyond Codex and Copilot, and an extension or preset catalog.** Enforcement depends on each agent's hooks, so each one costs real work. Codex and Copilot (idea 10) are the exceptions because they read the same plugin format. A cheaper middle ground is letting a project override the kit's templates.
- **A separate repository for the core.** The plugin installs straight from its folder, so a split would add a build step and a version bump in each channel for every core change. Revisit when the core needs more than bash and Markdown, or when plugin-only releases cost the core's other users real work.
- **Task complexity scoring** (Taskmaster). The plan reviewer can flag tasks that are too big.
- **Persona agents** (BMAD). They add ceremony without the guarantees the hooks and checks give.
