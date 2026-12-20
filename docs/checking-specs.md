# Checking specs outside an agent

`jsdd validate` checks each spec's frontmatter, and a spec that fails cannot move forward: the plan and implement skills, `jsdd claim`, `jsdd pr`, and `jsdd auto run` refuse it. All of those run inside a session or a `jsdd` command. A spec edited by hand and committed passes none of them.

Two checks need no agent. Use either, or both:

| | The commit check | A CI job |
| --- | --- | --- |
| Runs | on each commit, in a clone that installed it | on every pull request and push |
| Checks | the specs the commit adds or changes | every spec |
| Holds for | the person who installed it | everyone |
| Can be skipped | yes, with git's `--no-verify` | no |

The commit check tells you at once. The CI job is the one a team can rely on, and it also catches what the commit check does not: a spec that another spec's deletion or renumbering made invalid.

## The commit check

```bash
jsdd init --commit-check
```

It installs a git hook in this clone that runs `jsdd validate --staged` on each commit. Each person installs their own, since git keeps hooks per clone. `/jsdd:init` asks whether to install it.

A commit that adds or changes a `spec.md` with a problem is stopped, and the problem is listed with its file, key, bad value, and what is allowed. The staged version is what is checked. A commit that touches no `spec.md` is never checked. When `jsdd` cannot be run, the commit goes through with a warning.

If the clone already has a `pre-commit` hook, or a hook manager owns the hooks, the kit changes nothing and prints the line to add to yours. The detail is in "Checking specs outside an agent" in [the workflow guide](../starters/specs/README.md#checking-specs-outside-an-agent).

## In CI: the plain steps

The kit's core is one file attached to each release, `jsdd-core-vX.Y.Z.tar.gz` (see [the core tarball](machine-output.md#the-core-tarball)). `bin/jsdd validate` in it needs bash and awk, and nothing else: no agent, no plugin, no jq.

Use a release that has `jsdd validate`: any after 0.12.2. Take its digest from `gh release view vX.Y.Z --repo JoDi-SDD/JoDi-SDD --json assets`.

```bash
# 1. Get the kit's core, pinned to one release.
JSDD_VERSION=vX.Y.Z
JSDD_SHA256=<the sha256 digest of jsdd-core-vX.Y.Z.tar.gz>
curl -fsSL -o /tmp/jsdd-core.tar.gz \
  "https://github.com/JoDi-SDD/JoDi-SDD/releases/download/$JSDD_VERSION/jsdd-core-$JSDD_VERSION.tar.gz"
echo "$JSDD_SHA256  /tmp/jsdd-core.tar.gz" | sha256sum -c -
mkdir -p /tmp/jsdd-core && tar -xzf /tmp/jsdd-core.tar.gz -C /tmp/jsdd-core

# 2. Check every spec, from the project's root.
/tmp/jsdd-core/bin/jsdd validate
```

Step 2 exits 0 when every spec is valid. It exits 1 when one is not, after listing each problem, which fails the job:

```text
specs/004-invites/spec.md: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)
1 of 12 specs invalid
```

On macOS, `shasum -a 256 -c -` replaces `sha256sum -c -`.

## In CI: a GitHub Actions job

The same steps as a workflow, `.github/workflows/specs.yml`:

```yaml
name: Specs
on:
  pull_request:
  push:
    branches: [main]

jobs:
  validate:
    runs-on: ubuntu-latest
    env:
      JSDD_VERSION: vX.Y.Z
      JSDD_SHA256: <the sha256 digest of jsdd-core-vX.Y.Z.tar.gz>
    steps:
      - uses: actions/checkout@v7
      - name: Get the kit's core
        run: |
          gh release download "$JSDD_VERSION" --repo JoDi-SDD/JoDi-SDD \
            --pattern "jsdd-core-$JSDD_VERSION.tar.gz" --output "$RUNNER_TEMP/jsdd-core.tar.gz"
          echo "$JSDD_SHA256  $RUNNER_TEMP/jsdd-core.tar.gz" | sha256sum -c -
          mkdir -p "$RUNNER_TEMP/jsdd-core" && tar -xzf "$RUNNER_TEMP/jsdd-core.tar.gz" -C "$RUNNER_TEMP/jsdd-core"
        env:
          GH_TOKEN: ${{ github.token }}
      - name: Check every spec
        run: '"$RUNNER_TEMP/jsdd-core/bin/jsdd" validate'
```

Make the job a required check on the main branch, and no invalid spec is merged, whoever wrote it and with whatever tool.

To move to a newer kit, change `JSDD_VERSION` and `JSDD_SHA256` together.
