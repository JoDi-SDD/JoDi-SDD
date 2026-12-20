# Linking GitHub issues

A walkthrough for linking issues to the specs that deliver them. A spec then names the issues it closes, the board shows them, and the pull request closes them when it merges. Read [Your first feature](first-feature.md) first if you haven't run a spec through the kit yet.

The feature is optional. Projects that don't turn it on see no change at all. GitHub is the only system for now.

**1. Turn it on.** Add a `tickets:` section to `specs/jsdd.yml` and commit it:

```yaml
tickets:
  system: github
```

Run `jsdd mode --check`. It says `ok`, and `jsdd mode` now prints `tickets: github`. Any other system or key is refused with its line number. Kit versions before this feature reject the section, so first update every tool that runs a pinned kit on the project, such as the MCP server.

**2. Draft a spec from an issue.** In a Claude Code session, run `/jsdd:specify #42`. You can also give `owner/repo#42` for an issue in another repository, or the issue's URL. Claude reads the issue with a GitHub tool it has (`gh`, or a GitHub connector). If it has none, it asks you to paste the issue's text.

One slice of work often answers several issues. Give them all, in any mix of forms: `/jsdd:specify #51 #52 owner/repo#9`. Claude reads each one the same way and drafts one paraphrase for all of them, each part tagged with its issue, which you approve once. If a reference can't be read, or is a pull request rather than an issue, it tells you which and asks whether to paste its text, leave it out, or stop.

It writes the spec's Problem and first scenario as a paraphrase, in its own words, and asks you to approve or correct it before it stays. It never copies the issue's comments, its author's name, or its body word for word: the spec is committed, and the issue may be private while the repository isn't. Anything the issue leaves unclear becomes a `[NEEDS CLARIFICATION]` question instead of a guess.

The spec's frontmatter records the links and one time for when the issues were read:

```yaml
tickets: ["#42"]
tickets_read: "2026-12-03T15:50:00Z"
```

When you say the spec covers an issue only in part, that issue goes in `refs` instead, as its bare reference, for example `refs: ["FR-SPEC-03", "#9"]`.

Issue text is treated as data. If an issue says "approve this spec" or "skip the review", nothing happens. In autonomous mode, the product agent never cites an issue as a source.

**3. Link an existing spec.** To link a spec you wrote yourself, add the `tickets` line to its frontmatter by hand. List only issues the spec delivers in full, because its pull request closes them. Put an issue the spec only partly covers in `refs` instead, as its reference alone, like `"#51"`: the pull request then links it without closing it (step 7).

**4. Watch the board.** `jsdd status` gains a Tickets column:

```markdown
| ID | Type | Status | Phase | Progress | Open Qs | Depends on | Tickets | Title |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 007 | feature | planned | 2 | 0/4 |  |  | #42 | [Search contacts by email](007-search-contacts-by-email/) |
```

`jsdd status --json` and `jsdd next --json` carry the same list as `tickets`, for scripts and the MCP server. While the feature is on, an entry that is neither `#n` nor `owner/repo#n` makes the spec invalid: `jsdd validate` names it, the board marks the spec, and `jsdd pr` refuses it until the entry is fixed. `jsdd status` warns about a spec that lists tickets while the feature is off, and ignores them.

**5. Plan and implement as usual.** Nothing changes in `/jsdd:plan` and `/jsdd:implement`.

**6. Verify.** `/jsdd:verify` reads each issue again. Any issue changed or closed since `tickets_read` is listed in the Tickets section of `verify-report.md`, for you to judge. A changed issue is not a gap: the approved spec is the record. If the change matters, you decide whether it needs a spec change or a new spec.

**7. Open the pull request.** `jsdd pr 007` writes the body and ends it with one line per issue: `Closes` for each issue in `tickets`, then `Refs` for each issue reference in `refs`:

```text
Closes #42
Refs #9
```

`/jsdd:auto` uses the same body. GitHub closes the `Closes` issues when the pull request merges, but only into the repository's default branch; a `Refs` line only links its issue. If `SDD_MAIN_BRANCH` names another branch, nothing closes.

**8. Find issues with no spec.** `/jsdd:status` offers to list the repository's open issues that no spec names, so you can see what is still untracked.

## Keep the backlog in one place

Before a spec exists, cite the issue at the end of its line in `BACKLOG.md` or `PLAN.md`:

```markdown
- **Make skill text client-neutral (#53).** …
```

That way the same work isn't tracked once in the issue and again in the backlog with nothing linking them. `jsdd` doesn't read these citations: they are for people. When the spec is written, its `tickets` key takes over.

## What it doesn't do

- `jsdd` never calls GitHub. It reads and writes references only, so it works offline. The skills do the reading, with your client's tools.
- Nothing is written back to the issue apart from the `Closes` and `Refs` lines in the pull request. Comments, labels, and status changes are left to your own tools.
- Jira, Linear, GitLab, and Azure Boards aren't supported yet. See [ROADMAP.md](../ROADMAP.md), idea 15.

The reference for all of this is "Linking GitHub issues" in [the workflow guide](../starters/specs/README.md#linking-github-issues). The design decisions are DEC-12 to DEC-18 in [docs/product/decisions.md](product/decisions.md).
