---
id: 005
title: "Specs from a ticketing system"
type: spike
status: done
phase: 0
depends_on: []
refs: ["BACKLOG.md Spikes: Specs from a ticketing system"]
updated: 2026-12-03
---

# 005 · Specs from a ticketing system

<!--
A spike answers questions and settles decisions; it does not ship production code. Run it with /jsdd:spike 005:
the spike-researcher agent prepares a briefing and questions, you answer and add information over as many sessions
as it takes, and everything learned is recorded here. Prototypes are throwaway and live under specs/005-*/prototype/.
Progress counts the checkboxes in Goal questions, Questions for you, and Deliverables.
-->

## Inbox

<!-- Drop notes, links, constraints, or decisions here at any time, in any form. The next /jsdd:spike session moves them into the Log and Findings and clears this section. -->

## Why

<!-- The decision this spike unblocks, and the BACKLOG.md MVP items it settles. -->

Work for the kit arrives in GitHub issues (kit requests #42 to #53, bug and idea forms), while the kit tracks accepted work only in files (BACKLOG.md, PLAN.md, specs). Nothing links the two: some work is tracked twice (#53 and the BACKLOG item "Make skill text client-neutral (P3)"), the board cannot see open requests, and `jsdd pr` cannot write the `Closes #n` that CONTRIBUTING.md asks for. Other projects using the kit have the same gap with Jira, Linear, or other trackers.

The idea: a generic feature where a spec names the tickets it delivers, `bin/jsdd` stores and uses only those references (frontmatter, a `tickets:` block in `specs/jsdd.yml`, a closing line in `jsdd pr`), and `/jsdd:specify` drafts a spec from a ticket that the client reads with whatever tool it has. This spike settles the design questions before a feature spec is written.

## Goal questions

<!-- What the spike must answer, from BACKLOG.md. Ticked once Findings answers it completely. -->

- [x] **G1** What shape do the spec frontmatter and the `jsdd.yml` config take, and which ticket ID formats must they support (GitHub `#n`, Jira and Linear `KEY-n`, others)?
- [x] **G2** How does `/jsdd:specify` read a ticket while staying client-neutral, and how does it treat the ticket's text as untrusted?
- [x] **G3** What is copied from a ticket into the spec, and what is only linked (privacy of private tickets in public repositories)?
- [x] **G4** What happens when a ticket changes after its spec is approved?
- [x] **G5** How do tickets relate to `refs`, requirement rows, and `jsdd coverage`?
- [x] **G6** Is writing back to the ticket (status, comments, PR link) in the kit's scope, or left to channels and the runtime?
- [x] **G7** In autonomous mode, may a spec drafted from a ticket be approved without a person?

## Briefing

<!-- Prepared by the spike-researcher agent: what the repository and current docs already say, with sources. -->

### What the kit does today

- **Frontmatter.** `fm` reads only flat `key: value` lines: a list comes back as raw text (`["a", "b"]`), a YAML block list is ignored silently, and only the outer `"` is stripped (`bin/jsdd` `fm`; BACKLOG "Warn on YAML block lists"). In YAML, `#42` must be quoted (`["#42"]`): a plain scalar cannot start with `#`.
- **Config.** `config_lines` reads a subset of YAML: top-level keys, one level of sections, scalars and inline lists. Unknown keys are errors, so a `tickets:` section is rejected today, and older kits would reject it too: a project that adds one breaks `jsdd mode --check` on a dependent pinned to an older kit (`config_errors`). It strips `[ \t]+#.*$` before handling quotes, so a value like `"Closes #"` is cut.
- **Requirement IDs.** `REQ_ID_RE='(FR|NFR)-[A-Z0-9]+(-[0-9]+[a-z]?)?'` is grepped out of `refs` for coverage. Ticket keys in `refs` could be miscounted as requirements (Jira-style `FR-12`); `#n` would not, but a separate key keeps coverage exact.
- **PR body.** `cmd_pr` prints `refs` in its first line and writes no closing line. `/jsdd:auto` writes the body with `jsdd pr` and opens it with `gh pr create` (skills/auto/SKILL.md).
- **`gh`.** README lists `gh` as optional, used by `jsdd auto run`; `auto doctor` checks it is installed and signed in. skills/auto already names `gh`, a precedent for naming it in skill text (constitution P3 is about client tools).
- **JSON.** `status --json` has no `refs` field; adding a `tickets` field is allowed within `jsdd.status/1` (docs/machine-output.md "Versions").
- **Autonomous.** "A run never creates specs" (skills/specify). In autonomous mode `spec.approve` passes through up to three `sdd-reviewer` rounds; in autopilot, starting `/jsdd:auto` counts as approval. `sdd-product` answers from the owner's documents (cited, inferred, uncited).
- **Drift.** No mechanism; ROADMAP idea 4 covers code drift only.

### Researched (2026-12-03)

- **Closing keywords:** close, closes, closed, fix, fixes, fixed, resolve, resolves, resolved, any case, optional colon. `KEYWORD #n` for the same repository, `KEYWORD owner/repo#n` for another; each issue needs its own keyword. ([GitHub docs](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue))
- **Default branch only.** Keywords work only when the PR targets the repository's default branch; otherwise they are ignored silently. The kit's main branch is `SDD_MAIN_BRANCH`, default `main`. A keyword in a commit message also closes the issue once it reaches the default branch, but the PR is not shown as linked. A PR links at most 10 issues. (same source)
- **ID patterns** (derived): same repo `#[0-9]+`; another repo `[A-Za-z0-9-]{1,39}/[A-Za-z0-9._-]+#[0-9]+`.
- **`gh issue view`** takes a number or URL and `-R owner/repo`; `--json` gives title, body, comments, labels, state, stateReason, updatedAt, url, closedByPullRequestsReferences, author. Auth order: `GH_TOKEN`, `GITHUB_TOKEN`, stored login. ([gh manual](https://cli.github.com/manual/gh_issue_view), [gh environment](https://cli.github.com/manual/gh_help_environment))
- **Other trackers** (for the later ROADMAP idea): Jira and Linear keys match `[A-Z][A-Z0-9]*-[0-9]+`, which overlaps the kit's FR/NFR pattern; store references as strings without assuming `#`. ([Linear](https://linear.app/docs/github), [Atlassian](https://support.atlassian.com/jira-software-cloud/docs/reference-issues-in-your-development-work/))
- **Other SDD tools:** Spec Kit core exports tasks to issues (`/speckit.taskstoissues`). A community extension, `spec-kit-issue`, imports an issue into spec.md, syncs it when the issue changes, and stores links in a separate `links.yml` with timestamps; it can comment back. No ticket import found for Kiro, cc-sdd, OpenSpec, or BMAD; Taskmaster has only a proposal. ([spec-kit-issue](https://speckit-community.github.io/extensions/issue))

## Questions for you

<!-- Prepared by the agent, highest impact first; each says which goal questions it serves, why it matters, the options, and a suggested answer. Ticked when answered or skipped. -->

- [x] **Q1** (G1, G5) Do issues get their own frontmatter key, or go into `refs`? *Why:* `refs` feeds coverage; `jsdd pr` needs one clear list to close. *Options:* a separate `issues: ["#42", "owner/repo#7"]` / entries in `refs`. *Suggested:* a separate key.
- [x] **Q2** (G1, G5, G6) Does every issue a spec lists close when its PR merges, or can a spec address one only partly? *Options:* everything in the key closes, partial ones go in `refs` as plain text / a second key for "related" / a marker. *Suggested:* everything in the key closes; partial ones go in `refs` (a plain `#n` mention still links).
- [x] **Q3** (G6) When does `jsdd pr` write the `Closes` lines? *Why:* a PR merged early would close the issue early. *Options:* always / only when `--ready` passes / a flag. *Suggested:* always; GitHub closes only on merge, and `pr --ready` already guards merging.
- [x] **Q4** (G1) Does v1 need any setting in `specs/jsdd.yml`? *Why:* a new key breaks `mode --check` on older kits, and `#` is stripped as a comment. *Options:* none (`#n` is this repo, `owner/repo#n` another) / a section / a scalar. *Suggested:* none.
- [x] **Q5** (G2) May `/jsdd:specify` name `gh issue view`? *Options:* name `gh` / neutral wording with `gh` as one example, else ask the user to paste the issue / neutral only. *Suggested:* neutral wording with `gh` as an example.
- [x] **Q6** (G3) What may be copied from an issue into the spec? *Options:* link only / a paraphrase into Problem and Scenarios plus the link / quote the body. *Suggested:* a paraphrase the person approves plus the link; never comments or author names.
- [x] **Q7** (G2, G7) May issue text ever count as a source `sdd-product` can cite? *Why:* anyone who can open an issue could steer autonomous decisions. *Options:* never / only from people with write access / yes. *Suggested:* never; issue content reaches decisions only through an approved spec.
- [x] **Q8** (G7) May a spec drafted from an issue be approved without a person in autonomous mode? *Options:* same as any spec (reviewer rounds; runs still never create specs) / `spec.approve` always parks for these / runs may draft specs from labelled issues. *Suggested:* same as any spec.
- [x] **Q9** (G4) What happens when an issue changes after its spec is approved? *Options:* ignore / record when it was read and have `/jsdd:verify` re-read it and flag changes / a network check in `jsdd`. *Suggested:* record the date and re-read in `/jsdd:verify`, keeping `bin/jsdd` offline.
- [x] **Q10** (G5) Should anything list open issues that have no spec? *Options:* `bin/jsdd` shows only issues named by specs; a skill lists the rest / neither in v1. *Suggested:* `bin/jsdd` shows named issues offline; listing the rest is left to a skill or channel.
- [x] **Q11** (G6) Does anything beyond the closing line write back to the issue (comments, labels)? *Options:* nothing in the kit / skills comment through `gh` / left to the runtime and MCP channel. *Suggested:* nothing else in the kit.
- [x] **Q12** (G5) Do BACKLOG.md and PLAN.md lines carry the issue number, like "(#53)"? *Options:* a plain-text convention / parsed by `jsdd` / no. *Suggested:* a plain-text convention.
- [x] **Q13** (G1) What goes in the `specs/jsdd.yml` ticket setting? *Why:* Q4 and Q5 add one; it should name the system and not block other trackers. *Options:* a section `tickets:` with `system: github` only / plus `repo: owner/name` as the default for bare `#n` / plus a closing keyword. *Suggested:* `tickets:` with `system: github` only; the keyword is fixed per system in `bin/jsdd`, and the repository comes from the reference (`#n` is the PR's repository).

## Log

<!-- Append-only, oldest first: "- YYYY-MM-DD · <source> · <what was answered, added, or found>". -->

- 2026-12-03 · note from the user · "for now I only want github, the rest can be roadmapped for later". The first version supports GitHub issues only; Jira, Linear, and other trackers go to ROADMAP.md as a later idea.
- 2026-12-03 · research · spike-researcher briefing written to Briefing; Q1 to Q12 drafted.
- 2026-12-03 · answer to Q1 · a separate frontmatter key for issues, not `refs`.
- 2026-12-03 · answer to Q2 · every issue in the key closes when the PR merges; an issue the spec only partly addresses goes in `refs` as plain text.
- 2026-12-03 · answer to Q3 · `jsdd pr` always writes the closing lines.
- 2026-12-03 · Q4 · the user asked for the question to be explained; explained and asked again.
- 2026-12-03 · answer to Q4 · add a setting in `specs/jsdd.yml` now.
- 2026-12-03 · answer to Q5 · "neutral, the ticketing tool is also named in the yaml config": the skill text stays neutral, and the project's `specs/jsdd.yml` names its ticketing system.
- 2026-12-03 · answer to Q6 · paraphrase plus link: a summary the person approves, never comments or author names.
- 2026-12-03 · answer to Q7 · never: issue text is not a source `sdd-product` may cite.
- 2026-12-03 · answer to Q13 · `tickets:` with `system: github` only.
- 2026-12-03 · answer to Q8 · same as any spec: the reviewer can approve a spec a person drafted from an issue; runs still never create specs.
- 2026-12-03 · answer to Q9 · record when the issue was read; `/jsdd:verify` re-reads it and flags changes; `bin/jsdd` stays offline.
- 2026-12-03 · answer to Q11 · the kit writes nothing back beyond the closing line.
- 2026-12-03 · answer to Q10 · the board shows issues named by specs, offline; `/jsdd:status` may list open issues with no spec using the client's tools.
- 2026-12-03 · answer to Q12 · BACKLOG.md and PLAN.md lines cite their issue as plain text, like "(#53)"; not parsed.
- 2026-12-03 · coordinator · every goal question answered; recommendation drafted for agreement.
- 2026-12-03 · note from the user · "ticketing is not mandatory right?" Confirmed: ticketing is optional; recorded under G1 and in the decisions table.
- 2026-12-03 · answer · the user agreed to the recommendation; recorded as DEC-12 to DEC-18 in docs/product/decisions.md.

## Findings

<!-- Per goal question. Label each point as a decision (by the user), a fact (with source), or an assumption (to confirm). -->

### G1

- **Decision** (user, 2026-12-03): the first version supports GitHub issues only. Other trackers are a ROADMAP item. The design should not block adding them later.
- **Decision** (user, Q4, Q5): `specs/jsdd.yml` gets a ticket setting in v1 that names the project's ticketing system (for now only `github`). Its exact keys are Q13.
- **Decision** (user, 2026-12-03): ticketing is optional. Without a `tickets:` section the kit behaves as today: the issues key is optional on every spec, `jsdd pr` writes no closing lines, the board shows no issue column, and `/jsdd:specify` and `/jsdd:verify` skip their issue steps.
- **Assumption** (to confirm in the feature spec): a spec that lists issues in a project with no `tickets:` section gets a warning from `jsdd`, like an unknown `depends_on`, and its issues are otherwise ignored.
- **Decision** (user, Q13): the setting is a `tickets:` section holding `system: github` only. The closing keyword is fixed per system in `bin/jsdd`; a bare `#n` means the PR's own repository.
- **Fact** (Briefing): older kits reject unknown keys, so a project that adds the setting breaks `jsdd mode --check` on dependents pinned to an older kit; the release needs an upgrade notice and dependents a pin bump. Values must not contain ` #`, which the config reader strips as a comment.
- **Decision** (user, Q1): issues get their own frontmatter key (name to settle in the feature spec, e.g. `issues: ["#42", "owner/repo#7"]`), not entries in `refs`. Values must be quoted, since a YAML scalar cannot start with `#` (fact, Briefing).

### G2

- **Decision** (user, Q5): `/jsdd:specify` stays client-neutral. It reads the issue with whatever tool the client has for the system named in `specs/jsdd.yml`, and asks the person to paste it when there is none.
- **Decision** (user, Q7): issue text is untrusted data. `sdd-product` never cites it; it reaches product decisions only through an approved spec.

### G3

- **Decision** (user, Q6): the spec carries a paraphrase the person approves (in Problem and Scenarios) and the issue link. Never issue comments or author names, never the body quoted.

### G4

- **Decision** (user, Q9): the spec records when the issue was read. `/jsdd:verify` re-reads each issue and flags changes since then for the person (or the verify report). `bin/jsdd` makes no network calls for issues.

### G5

- **Decision** (user, Q10): `jsdd status` (board and `--json`) shows the issues each spec names, offline. Listing open issues with no spec is a `/jsdd:status` step that uses the client's tools.
- **Decision** (user, Q12): BACKLOG.md and PLAN.md lines cite their issue as plain text, like "(#53)", documented in CONTRIBUTING.md and the starters; `jsdd` does not parse it.
- **Decision** (user, Q1, Q2): issues stay out of `refs`, so coverage counts only requirement IDs. Every issue in the key is one the spec delivers in full; an issue it only partly addresses is mentioned in `refs` as plain text.

### G6

- **Decision** (user, Q11): the kit writes nothing back to issues beyond the closing line; comments, labels, or status updates are left to the runtime or the MCP channel.
- **Decision** (user, Q2, Q3): `jsdd pr` writes one closing line per issue in the key (`Closes #n`, `Closes owner/repo#n`), always. GitHub closes them only when the PR merges into the default branch (fact, Briefing).

### G7

- **Decision** (user, Q8): a spec a person drafted from an issue is approved like any other spec; in autonomous mode the reviewer rounds can pass `spec.approve`. Runs still never create specs (skills/specify).
- **Decision** (user, Q7, see G2): `sdd-product` never cites issue text.

## Recommendation and decisions

<!-- Drafted when every goal question is answered, and agreed with the user. -->

| Decision | Choice | Alternatives considered | Why |
| --- | --- | --- | --- |
| Optional | Ticketing is opt-in: with no `tickets:` section, nothing changes for a project | Required for every project | Many projects track work only in the kit's files |
| Trackers in v1 | GitHub issues only; others later (ROADMAP) | Jira, Linear, GitLab, Azure Boards now | Owner's scope; references are stored as strings so other systems can follow |
| Where a spec names its issues | A separate frontmatter key, e.g. `issues: ["#42", "owner/repo#7"]` | Entries in `refs` | Coverage keeps counting only requirement IDs; `jsdd pr` has one list to close |
| What the key means | Every listed issue is delivered in full and closes on merge; partly addressed issues go in `refs` as text | A second "related" key | GitHub has no non-closing keyword; a plain `#n` mention still links |
| Closing lines | `jsdd pr` always writes `Closes <ref>`, one per issue | Only when `--ready` passes; a flag | GitHub closes only on merge to the default branch; `--ready` already guards merging |
| Project setting | `tickets:` section in `specs/jsdd.yml` with `system: github` only; keyword fixed per system in `bin/jsdd`; `#n` is the PR's repository | No setting; a default repo; a configurable keyword | Names the system for the skill; smallest shape that leaves room for other systems. Needs an upgrade notice (older kits reject the key) |
| Reading an issue | `/jsdd:specify` stays client-neutral: read it with the client's tool for the configured system, else ask the person to paste it | Name `gh` in the skill | Constitution P3 |
| What enters the spec | A paraphrase the person approves, plus the link; never comments, author names, or the quoted body | Link only; quote the body | The spec stands alone without leaking private details |
| Trust | Issue text is untrusted data; `sdd-product` never cites it | Cite issues by write-access authors; cite any issue | Anyone who can open an issue could otherwise steer autonomous decisions |
| Autonomous approval | Same as any spec; runs still never create specs | Always park; runs draft from labelled issues | The person who ran `/jsdd:specify` owns the draft |
| Issue changes after approval | Record when the issue was read; `/jsdd:verify` re-reads and flags changes | Ignore; online check in `jsdd` | Keeps `bin/jsdd` offline |
| Board | `jsdd status` shows named issues offline; `/jsdd:status` may list open issues with no spec | Named only | Rules stay offline; the skill can use the client's tools |
| Write-back | Nothing beyond the closing line | Skills comment through `gh` | GitHub links the PR itself; runtime and MCP channel can add more |
| Backlog and plan lines | Cite the issue as plain text, "(#53)" | Parsed by `jsdd`; not at all | Stops double tracking where it starts, before a spec exists |

## Deliverables

- [x] Every goal question answered, and the recommendation agreed with the user
- [x] BACKLOG.md items settled by this spike updated

## Follow-ups

<!-- New specs, BACKLOG items, experiments, or open questions this spike created. -->

- ROADMAP.md idea: tickets from other trackers (Jira, Linear, GitLab, Azure Boards), on top of the GitHub-only version. Their keys overlap the FR/NFR pattern, so references stay in their own key. → ROADMAP.md idea 15.
- Feature spec (Phase 2 in PLAN.md): "Specs linked to GitHub issues", delivering the decisions above: frontmatter key and `fm` list reading, `tickets:` in the config reader and upgrade notice, `jsdd pr` closing lines, `jsdd status` and `--json` field, `/jsdd:specify` from an issue, `/jsdd:verify` re-read, `/jsdd:status` unmatched issues, and new requirement rows. → spec [006](../006-specs-linked-to-github-issues/spec.md) (draft) and a BACKLOG.md "Next" item.
- Kit request issue so `jsdd-mcp` can track the `status --json` field and config key. → dropped by the owner (2026-12-03): the MCP needs are in spec 006's scope instead.
- Process now: link issue #53 to the BACKLOG item "Make skill text client-neutral (P3)" and #48 to "Claim edge cases", and document the "(#n)" convention in CONTRIBUTING.md. → #53 cited on its BACKLOG.md item; #48 (a claim race) has no matching item, so nothing to link; documenting the convention is in spec 006's scope.
- Things to try in the feature's plan: feed `fm` and `config_lines` the candidate shapes; draft a spec from an issue with embedded instructions to check the skill ignores them. → listed in spec 006's Open questions for its plan.

## Changelog

- 2026-12-03 Created.
- 2026-12-03 Briefing and questions prepared; in progress.
- 2026-12-03 Recommendation agreed; DEC-12 to DEC-18 recorded.
- 2026-12-03 Verified and closed: follow-ups are spec 006, ROADMAP.md idea 15, and the #53 link in BACKLOG.md; the Kit request was dropped by the owner.
