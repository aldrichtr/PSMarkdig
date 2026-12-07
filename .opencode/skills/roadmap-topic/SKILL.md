---
name: Roadmap Topic
description: Pick the next unchecked item from docs/ROADMAP.md and carry it through the full PSMarkdig trunk-based workflow - branch off main, implement with a commit per function+tests, push, open a PR, keep pushing/testing, then finalize, merge, sync main and delete the branch. Use whenever the user says "work the next roadmap item", "pick up the next topic", or similar.
---

# Roadmap Topic (PSMarkdig trunk-based lifecycle)

Carries one **Topic** from `docs/ROADMAP.md` end-to-end: selection -> branch -> implementation -> PR ->
merge -> cleanup. Uses the **Topic / Group** vocabulary defined in `docs/ROADMAP.md`'s "Task vocabulary"
section: a **Topic** is a leaf checkbox (no children) and the atomic unit this skill executes — one
branch, one PR, one tick; a **Group** is a checkbox with child checkboxes and is never branched directly,
only ever worked by picking a Topic underneath it. This is the project's standard unit of work; follow
`AGENTS.md` branching/versioning rules throughout. Don't skip steps or reorder them (especially: PR only
after first push, merge commit only, sync `main` before deleting the branch).

## 0. Preconditions

- `git status` on `main` is clean (or ask the user before starting if it isn't — never discard work).
- `git switch main && git pull` so the branch point is current.
- `gh auth status` succeeds (PRs/merges use `gh`, already configured in this repo).

## 1. Pick the Topic

Read `docs/ROADMAP.md` top to bottom and take the **first unchecked Topic (`- [ ]` with no unchecked
children of its own)**, skipping anything already `[x]`. Scan in document order across all sections
(Review findings -> Still open -> Markdown Elements table -> backlog) — whatever appears first wins, don't
jump to a favorite section. If the first unchecked checkbox you hit is a **Group** (it has child
checkboxes), descend into it and take its first unchecked child Topic instead; never branch on a Group
itself.

For the "Markdown Elements" table specifically: an element row is a Group with per-verb sub-checkboxes
(Select/ConvertFrom/ConvertTo/Add/Update/Remove) as its Topics. Take the first unchecked verb Topic under
the first Group with any unchecked verb (e.g. `ConvertTo-MarkdownYamlFrontMatterBlock`) — each verb is its
own function and its own commit per step 3.

State the chosen Topic back to the user in one line before branching, e.g.:
> Next roadmap Topic: `ConvertTo-MarkdownYamlFrontMatterBlock` (Group: Markdown Elements table).

If a checkbox reads as a bundle of unrelated changes (a Topic that should really be several), it wasn't
split correctly when added — split it into sibling Topics now (per `roadmap-add-item`'s rules) before
picking one, rather than branching on the whole bundle.

## 2. Branch

Derive `<short-topic-name>` as a kebab-case slug of the Topic's text (3-6 words, drop the leading verb
article, keep it specific): e.g. "ConvertTo-MarkdownYamlFrontMatterBlock" -> `convertto-yaml-front-matter`;
"`Select-FencedCodeBlock` → conforming name" -> `rename-select-fencedcodeblock`.

Prefix by change type per `AGENTS.md` (`feat|fix|docs|chore|refactor|test`); default to `feat/` for new
element verbs or roadmap features, `fix/` for bug-section Topics, `docs/` for docs-only Topics:

```powershell
git switch main
git pull
git switch -c feat/<short-topic-name>
```

## 3. Implement

Work in small, reviewable commits, roughly **one commit per function + its Pester tests** (matches this
repo's history, e.g. PR #28, #26). For a non-function Topic (docs/refactor/manifest), one commit per
logical change is fine.

For each step:

1. Write/modify the `.ps1` (one function per file, `<Verb>-Markdown<MarkdigObjectName>.ps1`, correct
   `public/`/`private/` placement per `AGENTS.md` naming conventions).
2. Write/update its Pester test(s) under `tests/PSMarkdig/...` in the same commit.
3. Run tests locally (`./runTests.ps1` or `Invoke-Build Test -File ./.build.ps1`) and confirm they pass
   before committing — don't commit red tests.
4. `git add` the function + its test file(s) together; commit with a **Conventional Commit** message,
   scoped like existing history: `feat(element): Add-MarkdownListItem + tests`,
   `fix(yaml): ConvertTo-MarkdownYamlFrontMatterBlock round-trip`.

If a design decision is made along the way (naming, verb semantics, a tricky Markdig behavior), add an
ADR under `docs/adr/` (copy `0000-template.md`, next number, update `docs/adr/README.md` index) in its own
commit — don't bundle silently into a code commit.

## 4. Push and open a PR

- Push after the **first** commit (or once you have at least one green commit) — don't wait for the whole
  Topic to be done: `git push -u origin feat/<short-topic-name>`.
- Open the PR right after that first push:

  ```powershell
  gh pr create --base main --head feat/<short-topic-name> \
    --title "<type>(<scope>): <summary>" \
    --body "<one-line summary of what/why, matching existing terse PR bodies>"
  ```

  Match the terse one-line body style already used in this repo's PRs (not the full
  `.github/pull_request_template.md` checklist) unless the user asks for the fuller template.
- Keep pushing to the same branch/PR as you add commits — `git push` after each commit or small batch of
  commits, as often as needed. **Run tests before every push**, not just before merge.

## 5. Finalize the topic

Once the Topic is fully implemented and green, in the same branch/PR (not a follow-up):

1. Tick the Topic's checkbox in `docs/ROADMAP.md` (`- [ ]` -> `- [x]`); if this was the last unchecked
   Topic under a Group, tick the Group too. Update the "Current state" / relevant narrative section if the
   roadmap text describes behavior that changed — keep this update terse, matching existing style.
2. **Keep the roadmap from re-accumulating narrative.** If the Topic's checkbox annotation has grown past
   a line or two of investigative prose (a correction, a research finding, "here's what I tried and why"),
   don't leave it inline:
   - Durable **decision** (naming, API shape, a "we will do X because Y" call) -> new/updated ADR in
     `docs/adr/` (own commit, per step 3's ADR guidance).
   - Dated **research/correction/handoff note** (not a decision, just investigative detail worth keeping)
     -> new file in `docs/history/` (`YYYY-MM-DD-slug.md`, see `docs/history/README.md`).
   - Either way, replace the inline prose with a one-line pointer (e.g. "See
     [docs/history/2026-12-10-foo.md](../history/2026-12-10-foo.md).") so the roadmap line stays scannable.
3. Add an entry under `## [Unreleased]` in `CHANGELOG.md` (Added/Changed/Fixed per Keep a Changelog).
4. If implementing surfaced a new bug/gap worth tracking, file it now using `roadmap-add-item`'s rules
   (own Topic, correct section, end of section) in this same commit — don't lose it.
5. Commit these doc updates: `docs(roadmap): tick <topic>; changelog`.
6. Push.

## 6. Merge and clean up

```powershell
gh pr merge <number> --merge   # merge commit, not squash/rebase — this repo's convention
git switch main
git pull
git branch -d feat/<short-topic-name>
git push origin --delete feat/<short-topic-name>
```

This repo has "delete branch on merge" turned **off**, so the remote branch deletion is explicit — don't
rely on `--delete-branch` being automatic, and don't skip the remote delete. Confirm `git branch -a` no
longer lists the branch locally or under `remotes/origin/`.

## 7. Report and loop

Tell the user what shipped (PR number, merged commit) and name the **next** unchecked Topic per step 1,
so they can decide whether to continue immediately or stop here.
