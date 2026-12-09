# Session checkpoint - style-guide idiom entries

OpenCode's automatic [compaction](https://opencode.ai/docs/compaction) summary for session
`ses_dad869e6bffeBd4zQTTBoH8ti0`, captured verbatim via `opencode session export` on 2026-12-08. The summary
covers the mid-point of a session that built `docs/Agents/style-guide.md` (PRs #35-#37): seeding the first
idiom, adding three more (terminating-error wrapper, begin/end debug banner, `ShouldProcess` guard), and the
state right before writing those three entries. It is kept here as a point-in-time snapshot of the session's
own "where was I" summary, not as a maintained plan - the "Next Move"/"Work State" sections below describe
what was pending at that moment, not the project's current state (by the time this file was written,
PRs #35-#37 had all merged; see `docs/Agents/style-guide.md` and `CHANGELOG.md` for the outcome).

---

## Objective

- Build/refine OpenCode skills for PSMarkdig's trunk-based roadmap workflow, execute real roadmap work
  (completed: `MarkdownYamlFrontMatterBlock` Group, `SupportsShouldProcess` compliance), and now document
  the user's PowerShell coding idioms in a new style guide.

## Requirements

- `docs/Agents/style-guide.md` catalogs named, recurring PowerShell **idioms** (code shapes) - distinct from
  `AGENTS.md` conventions (naming/verb contracts) and `docs/adr/` (durable design decisions).
- Each idiom entry format: **When to use it**, **Example**, **Rationale**, optional **Don't** contrast.
- Idioms must be sourced from real code in the repo (exact snippets), not approximated.
- User confirmed three more idioms to add: (1) `try/catch` + `$PSCmdlet.ThrowTerminatingError($PSItem)`
  wrapper, (2) begin/end `Write-Debug` banner
  (`` "`n$('-' * 80)`n-- Begin/End $($MyInvocation.MyCommand.Name)`n$('-' * 80)" ``), (3)
  `$PSCmdlet.ShouldProcess($description, 'Verb thing')` guard around mutations.
- All doc changes go through the trunk-based branch/PR/merge workflow (per `AGENTS.md`): branch, commit
  (Conventional Commits), push, PR, CI must pass, merge commit (not squash), delete branch, sync `main`.
- `rumdl fmt`/`rumdl check` must be run on changed `.md` files before committing; must be clean.

## Decisions

- Style guide lives at `docs/Agents/style-guide.md` (same tier as `project-structure.md` - agent-facing
  reference, not ADR/roadmap).
- `AGENTS.md` links to it from the Overview doc list and from a new "Code-level idioms" subsection at the
  end of Conventions, explaining idioms are style (can evolve) vs. naming/verb rules (contracts callers
  depend on).
- First idiom entry seeded: "Array-join string assembly" (user's original example).
- Real source examples identified for the three new idioms:
  - `try/catch` + `ThrowTerminatingError`: seen throughout
    `source/PSMarkdig/public/Element/YamlFrontMatter/Set-MarkdownYamlFrontMatterBlock.ps1` (lines 33-37,
    73-75, 85-87, 92-94, 97-105).
  - Begin/end debug banner:
    `` Write-Debug "`n$('-' * 80)`n-- Begin $($MyInvocation.MyCommand.Name)`n$('-' * 80)" `` (begin block) /
    same with "End" (end block) - present in 10 files including `Select-MarkdigDescendant.ps1`,
    `Add-MarkdownHeading.ps1`, `Write-MarkdownElement.ps1`,
    `ConvertFrom/ConvertTo-MarkdownYamlFrontMatterBlock.ps1`, `Remove-MarkdownHeading.ps1`,
    `Select-MarkdownHeading.ps1`, `Set-MarkdownHeading.ps1`.
  - `ShouldProcess` guard: cleanest example is
    `source/PSMarkdig/public/Element/Heading/Remove-MarkdownHeading.ps1` (lines 33-43) - builds a
    `$description` string, then `if ($PSCmdlet.ShouldProcess($description, 'Remove heading')) { ... }`
    wrapping the mutation.

## Work State

### Completed

- (From earlier in session, already merged to `main`) `MarkdownYamlFrontMatterBlock` Group fully implemented
  (PR #34): `Add-`, `ConvertTo-MarkdownYamlFrontMatterBlock` added; `SupportsShouldProcess` added to
  `Add-MarkdownHeading`; roadmap/CHANGELOG updated; merged, branch deleted, 186/0/1 tests passing on `main`.
- `docs/Agents/style-guide.md` created with intro, "Entry format" section, and first idiom ("Array-join
  string assembly"); `AGENTS.md` updated with doc-list link and "Code-level idioms" cross-reference
  subsection.
- PR #35 (`docs/style-guide`) opened, CI passed, merged via `gh pr merge 35 --merge`, `main` synced
  (fast-forward to `8b4f642`), branch deleted locally and on origin.
- Identified exact source snippets for the three new idioms (see Decisions) to use as accurate examples.
- Branched `docs/style-guide-idioms-2` off `main` for this next round of additions; re-read current
  `docs/Agents/style-guide.md` content to prepare the edit.

### Active (at the time this checkpoint was written)

- About to write three new idiom entries into `docs/Agents/style-guide.md` on branch
  `docs/style-guide-idioms-2`: "Terminating-error wrapper" (try/catch + ThrowTerminatingError), "Begin/end
  debug banner", and "ShouldProcess mutation guard" - using the real snippets identified above.

### Blocked

- (none)

## Next Move (as planned at checkpoint time)

1. Write the three new idiom entries in `docs/Agents/style-guide.md` (append under `## Idioms`, after
   "Array-join string assembly"), each with When/Example/Rationale per the established entry format, using
   verbatim snippets from the cited source files.
2. Run `rumdl fmt` then `rumdl check` on `docs/Agents/style-guide.md`; fix any remaining findings.
3. Run `./runTests.ps1` to confirm no regression (docs-only change, expect unchanged pass count ~186/0/1).
4. `git add`, commit with Conventional Commits message (e.g.
   `docs(style): add error-wrapper, debug-banner, and ShouldProcess idioms`).
5. Push branch, open PR via `gh pr create`, wait for CI (`gh pr checks <N>`, run in background per user's
   stated preference to avoid blocking/polling in foreground).
6. On green CI, `gh pr merge <N> --merge`, switch to `main`, `git pull`, delete branch locally and on
   origin.
7. Report completion to user.

## Relevant Files (at checkpoint time)

- `docs/Agents/style-guide.md`: the style guide being extended; at checkpoint time had intro + "Array-join
  string assembly" entry only (now has eight idioms - see current file).
- `AGENTS.md`: already links to style-guide.md.
- `source/PSMarkdig/public/Element/YamlFrontMatter/Set-MarkdownYamlFrontMatterBlock.ps1`: source of the
  try/catch+ThrowTerminatingError and ShouldProcess idiom examples (also shows both in one file).
- `source/PSMarkdig/public/Element/Heading/Remove-MarkdownHeading.ps1`: cleanest ShouldProcess guard example
  (lines 33-43).
- `.rumdl.toml`: lint config; must stay clean on `docs/Agents/style-guide.md`.

## Important Context

- `main` was at commit `8b4f642` (post PR #35 merge) when this checkpoint was written; working tree was
  clean before branching `docs/style-guide-idioms-2`.
- `gh` CLI authenticated as `aldrichtr`; repo `deleteBranchOnMerge: false` (must delete branches explicitly
  after merge); merge-commit-only convention (no squash/rebase).
- User prefers backgrounding CI-wait commands (`gh pr checks`) rather than foreground `sleep`-and-poll, per
  explicit system-level correction earlier in the session.
- Baseline test count on `main` at checkpoint time: 186 passed / 0 failed / 1 skipped via `./runTests.ps1`.

## What happened after this checkpoint

For the record, since this is a frozen snapshot: the three idioms above were added and merged as PR #36. The
user then asked for a review of their own additions (four more idiom entries they wrote directly), which
surfaced four cleanup items (an `MD036` lint fix, an Obsidian-only callout that needed converting to plain
GFM, an unsourced claim about `using namespace` de-duplication that needed citing `ModuleBuilder`'s
`Build-Module` internals, and missing "See also" links to real source files for two generic examples). Those
fixes merged as PR #37. `docs/Agents/style-guide.md` on `main` now has eight idioms total.
