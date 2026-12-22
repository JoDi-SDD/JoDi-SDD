# Intent

> What we are building, for whom, and why: the short version. When a requirement, design, or decision conflicts with this file, either this file is wrong or the other thing is; resolve it, don't ignore it.

## The product in one sentence

A Claude Code plugin that turns each piece of work into a spec you approve step by step (specify → plan → implement → verify), with checks the agent can't skip and a board that says what's next.

## Who it is for

- Developers using Claude Code on work that spans more than one session: a feature with several moving parts, a change to code nobody fully remembers, a question that needs research, or several sessions working at once.
- Dependents that use the kit's core at a pinned release through `jsdd --json` and the shipped `skills/`: the MCP channel (`jsdd-mcp`) and the cloud runtime (`jsdd-runtime`).

## Why it should exist

Claude Code is fast, but on bigger work it drifts: it forgets what was decided, says work is done when it isn't, and loses track between sessions. A written spec, checks the agent cannot tick itself, and a board that survives sessions fix that.

## What we are building

What exists today: the four-step spec lifecycle with a board (`/jsdd:status`), spikes, brownfield baselines and capability documents, parallel claims across sessions, worktrees and a git remote, autopilot and autonomous modes with a charter, a machine interface (`--json`, profiles, exit codes, `jsdd auto run`) with a core tarball for other channels, and session hooks that load the board and check commit messages. Everything is plain Markdown in the project, driven by one bash script (`bin/jsdd`).

The next milestone changes three things:

- **An enforced spec schema.** `jsdd validate` checks each spec's frontmatter and structure, and a spec that fails cannot move to the next stage, so later settings such as tiers have something that enforces them.
- **A lighter track for small changes** ([ROADMAP idea 2](../../ROADMAP.md#2-a-lighter-track-for-small-changes)). The four-step ceremony keeps the kit out of everyday small changes, which people do outside it as `[meta]` commits.
- **A fresh subagent for each task** ([ROADMAP idea 3](../../ROADMAP.md#3-a-fresh-subagent-for-each-task)). Built by spec 013, off by default: a project turns it on, for autonomous runs too, to keep long runs from drifting.

## Principles

1. **The agent can't tick its own boxes.** A step is done only when a machine check or a fresh-context reviewer says so.
2. **Plain Markdown and one script.** State is Markdown in the project; rules run in `bin/jsdd` (bash and POSIX awk). No build step, no service.
3. **The core never names a channel.** Skill text stays client-neutral; rules have one implementation, in `bin/jsdd`, which channels call.
4. **The machine contract is stable.** Dependents rely only on `jsdd --json` and the shipped core at a pinned release.

## What success looks like

In a year:

- **Everyday use.** Small changes go through the kit too, rather than around it as `[meta]` commits.
- **Unattended runs land.** Autonomous and cloud runs produce pull requests that merge with few parks.
- **Several channels.** The MCP and runtime channels ship on pinned kit releases, with no forks of the kit.
- **Outside adoption.** Teams outside the organization use it, seen in installs and issues.

## Not now

See [ROADMAP.md](../../ROADMAP.md#considered-and-set-aside), "Considered and set aside": other coding agents beyond Codex and Copilot, an extension or preset catalog, task complexity scoring, and persona agents.

## Next milestone

See [PLAN.md](../../PLAN.md) Phases 0 and 1.
