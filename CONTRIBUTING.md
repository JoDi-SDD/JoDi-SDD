# Contributing

Issues and pull requests are welcome. For anything bigger than a fix, open an issue first so we can agree on the shape. [ROADMAP.md](ROADMAP.md) lists feature ideas that are open for discussion.

## Trying changes

You don't need to install the plugin to test it. Run Claude Code in a test project with the plugin loaded from your checkout:

```sh
claude --plugin-dir path/to/jodi-sdd
```

Check the manifests with `claude plugin validate .`, and run `/bin/bash .github/scripts/smoke.sh` for an end-to-end test of `jsdd` and the hooks in a throwaway repository. `/bin/bash tests/scenarios/run.sh [filter...] [--skip filter...]` runs the scenario tests (all of them, those matching a number like `08` or part of a name, or all but some): whole workflows (migrating from the install.sh kit, a feature from planned to done across two sessions, a baseline and its capability document, parallel worktrees, claims shared between two clones through a bare remote, autopilot runs, the autonomous charter and loop, cloud runs, tasks written as blocks, the full-suite gate, the docs folder with moving it, and the core tarball working on its own), each in its own throwaway repository from `tests/fixtures/`. A change to how `jsdd` behaves over a workflow gets a step in a scenario, or a new `NN-name.sh`. [CI](.github/workflows/ci.yml) runs both on every pull request, plus `shellcheck -S warning` on the scripts; the smoke test runs on Linux, on macOS's bash 3.2, and on Windows in Git Bash. On Windows the scenarios are split across three parallel jobs, balanced by the time each one takes there (`run.sh` prints it); the last job runs every scenario the others don't name, so a new one is always run. Rebalance the lists in `ci.yml` when one job runs much longer than the others. The `smoke (windows-latest)` check passes only when all three do: main's ruleset requires it by that name.

## Releasing

Every PR merged into `main` is released by [the Release workflow](.github/workflows/release.yml): it bumps `version` in `.claude-plugin/plugin.json` and stamps it into `bin/jsdd` (`JSDD_VERSION`), moves the notes under `## Unreleased` in [CHANGELOG.md](CHANGELOG.md) into a section for the new version, tags it `vX.Y.Z`, and publishes a GitHub release with the core tarball `jsdd-core-vX.Y.Z.tar.gz` attached ([bundle.sh](.github/scripts/bundle.sh); layout in [docs/machine-output.md](docs/machine-output.md#the-core-tarball)). Projects pick up the new version with `claude plugin update jsdd@jodi-sdd`.

- The bump is a patch unless the PR has the `release:minor` or `release:major` label. While the version is 0.x, use `release:minor` for breaking changes. `release:skip` merges without a release.
- Minor and major releases are also posted to the organization's [Announcements](https://github.com/orgs/JoDi-SDD/discussions/categories/announcements) by [announce.sh](.github/scripts/announce.sh). It uses the `ANNOUNCE_TOKEN` secret, a fine-grained token with Discussions read and write on `JoDi-SDD/.github`. Without the secret the step is skipped, and a failed post never fails the release.
- Write user-facing notes under `## Unreleased` in your PR. With none, the PR title becomes the entry.
- `main` is protected: changes land through a PR whose `lint` and `smoke` checks pass, and nobody force-pushes or deletes it. The release commit and tag are pushed with the `RELEASE_TOKEN` secret, a fine-grained token of a repository admin with Contents read and write on this repository, because the workflow's own token cannot bypass the protection.
- Don't edit `version` by hand, in the manifest or in `bin/jsdd`. CI checks that they match.
- A change that asks something of projects set up before it (a file to move, a setting to choose) gets an upgrade notice: an id in `NOTICES` in `bin/jsdd` and a `notice_<id>` function that prints the notice only where it applies. The session-start hook shows each one once per clone. Also write the steps under `### Upgrading` in the changelog entry.

## Requests from dependents

Tools and products built on the kit use it only at a pinned release, through `bin/jsdd --json`, the shipped `skills/`, and the release files. When one needs something the kit doesn't expose, it opens a **Kit request** issue here. It never works around the kit or reads its internals.

**Asking**

- Open one issue per need, with the Kit request form. Describe the capability, why you need it, and the checks that show it's done.
- Don't say which release it belongs in or how to batch it. Grouping, order, and versioning are the kit's call. If two needs only work together, link them under "Must land with".
- Issues here are public. Describe the need without private code, plans, or product names.
- Track the issue from your own plan by linking it. Keep the details in the issue, not a copy in your repository.
- Once the issue is closed and the release that delivers it is published, bump your pin in a PR of your own that names that release.

**Answering**

- Triage each request: accept it, ask questions on the issue, or close it as not planned with the reason. A request that belongs in the asking repository is closed with a pointer there.
- The kit decides grouping and order. A milestone can name the target version when several requests should ship together.
- An accepted request gets a line in `BACKLOG.md` that ends with its issue, like "(#53)", or, when a line already covers it, the issue is added to that line: the work is tracked once, and the details stay in the issue. The spec that delivers it lists the issue under `tickets`.
- The PR that delivers a request says `Closes #n` (`jsdd pr` writes it from the spec's `tickets`), and its `## Unreleased` entry in `CHANGELOG.md` cites the issue. The release label follows [Releasing](#releasing). A change to a `--json` schema follows the versioning in [docs/machine-output.md](docs/machine-output.md).
- Every merge to `main` is released, so a request is delivered in the release made from the PR that closes it.

## Layout

| Path | What |
| --- | --- |
| `skills/<name>/SKILL.md` | One skill each, run as `/jsdd:<name>` |
| `skills/<name>/references/` | Helper prompts a skill owns: `sdd-reviewer` (verify), `sdd-product` (auto), `sdd-surveyor` (baseline), `spike-researcher` (spike), `sdd-implementer` (implement) |
| `agents/` | The plugin's agents for those helpers: their own frontmatter, and a body copied from the prompt by `.github/scripts/sync-agents.sh` |
| `hooks/` | Session-start board, `STATUS.md` regeneration, commit-message check, unreleased-claims warning, session names. Registered in `hooks/hooks.json` |
| `bin/jsdd` | The CLI (bash 3.2 and awk; jq for JSON output and the headless runner; never Python: README, Requirements). It works on the git checkout of the current directory, or `$SDD_ROOT` |
| `templates/` | `spec.md`, `fix.md`, `fix-tasks.md`, `spike.md`, `baseline.md`, `plan.md`, `tasks.md`, `verify-report.md`, `capability.md`, `run-report.md`, `loop-report.md` |
| `starters/` | What `jsdd init` copies into a project |
| `.claude-plugin/` | `plugin.json`, and `marketplace.json` that makes this repository its own marketplace |

## Adding a flow

1. **Skill:** `skills/<flow>/SKILL.md` with `name`, `description` (when to use it; the agent reads it to decide), and `argument-hint` in the frontmatter (the core tarball moves it under `metadata`). Write it as numbered steps, with a gate at the start (what must be true to begin) and a report at the end (what was done, and the next command). `skills/plan` shows the shape. Follow "Writing skill text" below.
2. **Helper** (optional, for a fresh-context or read-only helper): its prompt in `skills/<owner>/references/<name>.md`, with a fixed output format the calling skill can use, and the plugin's agent `agents/<name>.md` with `name`, `description`, and `tools`. Add it to `HELPERS` in `.github/scripts/sync-agents.sh` and run that script to copy the prompt into the agent.
3. **Hook** (optional, for something that must happen every time): a script in `hooks/` whose line 2 is `# <Event> on <matcher>: <what it does>`, registered in `hooks/hooks.json`. Hooks read JSON on stdin, must work without git, and exit quietly in a project without `specs/constitution.md`.
4. **State** goes in files in the project, never only in the conversation. If the flow touches specs, it uses the `jsdd` CLI rather than editing status or checkboxes by hand, and adds a subcommand when it needs one.
5. **Gates:** a step where the skill waits for a person names its gate, like (gate `plan.approve`). A new kind of decision gets a row in the `GATES` catalog in `bin/jsdd`, with its policy in every mode; scenario `05-modes` fails on a gate the catalog lacks. A new mode is a row in `MODE_TABLE` and a column in `GATES`.
6. **Docs:** describe it in `starters/specs/README.md` and add it to the commands table in `README.md`.

## Writing skill text

Every channel serves `skills/` as it is, so skill text works in any client (constitution P3; spec 007). A client's feature may appear only as the alternative to a neutral phrasing in the same sentence. `.github/scripts/check-skills.sh` enforces this in CI. Use these phrasings:

| Instead of | Write |
| --- | --- |
| `$ARGUMENTS` | "the input the skill was started with"; `specs/<ID>-*/` |
| `${CLAUDE_PLUGIN_ROOT}/templates/x.md`, `…/starters/…` | `jsdd template x`, `jsdd starter <name>` |
| "with AskUserQuestion" | "as a multiple-choice question (your client's question tool where it has one)" |
| "Launch the `x` agent" | "Start the <role> helper in a fresh context where available, else follow its prompt in this session (prompt: `references/x.md` in the <owner> skill; in Claude Code, the `x` agent)" (DEC-19) |
| `/jsdd:x` | "the x skill (`/jsdd:x`)": "the x skill" comes before every `/jsdd:x` on the line |
| Tool names (Bash, Read, Grep, Glob, WebSearch, WebFetch) | What the tool does: "use the shell", "search the web", "fetch a page" |
| Hooks, session start, settings files, the plugin | What happens, with the feature after "where available", "where your client …", "in Claude Code,", or "where the kit runs as" |

Edit a helper's prompt in `skills/<owner>/references/`, never in `agents/`, then run `.github/scripts/sync-agents.sh`. CI fails when an agent's body differs from its prompt. It also runs the Agent Skills reference validator on the core tarball's skills (`.github/scripts/validate-skills.sh`).

## Conventions

- `bin/jsdd` stays portable: bash 3.2 (stock macOS) and POSIX awk, no GNU-only flags. jq only where the README's Requirements say, and no Python. A new tool, or a command that starts needing one, updates that table.
- Every process costs about 15 ms in Git Bash, and the hooks run `jsdd` on every tool call. In `bin/jsdd`'s startup and in helpers called in loops, use parameter expansion and `read` loops rather than `$(...)`, pipes, and external commands; return values in `REPLY` where a caller would otherwise need `$(...)`.
- Windows runs everything in Git Bash. Project files may be CRLF, so awk that reads them starts with `{ sub(/\r$/, "") }`. Hooks read their input with `json` from `hooks/_lib.sh` (jq.exe prints CRLF, and paths arrive with backslashes) and find Python with `find_python`.
- Commit messages in this repository start with `[meta]`.
