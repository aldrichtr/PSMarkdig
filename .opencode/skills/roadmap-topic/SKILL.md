---
name: Roadmap Topic
description: |
 Pick the next unchecked item from docs/ROADMAP.md and carry it through this project's trunk-based
 workflow - branch off main, implement with a commit per function+tests, push, open a PR, keep
 pushing/testing, then finalize, merge, sync main and delete the branch. Also handles a whole Group/feature
 (e.g. "implement the WidgetBlock feature") as one branch/one PR with one commit per child Topic.
 Use whenever the user says "work the next roadmap item", "pick up the next topic", "implement
 <feature>", or similar. Assumes a PowerShell module project laid out as main/ (trunk checkout) plus
 sibling git worktrees per branch, with docs/ROADMAP.md using the Topic/Group vocabulary, AGENTS.md
 branching rules, and ModuleBuilder packaging.
---

# Roadmap Topic (trunk-based roadmap lifecycle)

Carries work from `docs/ROADMAP.md` end-to-end: selection -> branch -> implementation -> PR -> merge ->
cleanup. Uses the **Topic / Group** vocabulary defined in `docs/ROADMAP.md`'s "Task vocabulary" section: a
**Topic** is a leaf checkbox (no children) - the atomic unit of implementation, always one commit; a
**Group** is a checkbox with child checkboxes, labeling a cluster of Topics that together form one
user-facing feature (e.g. a `WidgetBlock` Group's six verb-Topics together mean the module now fully
supports Widgets - select, add, remove, etc.). This skill runs in one of two modes:

- **Topic mode (default).** One Topic, one branch, one PR, one implementation commit. Triggered by "work the
  next roadmap item", "pick up the next topic", or similar - no specific Group/feature named.
- **Group mode.** All remaining unchecked Topics under one named Group, one branch, one PR, one
  implementation commit *per child Topic*, Group ticked at the end alongside its children. Triggered when
  the user names a Group/feature directly, e.g. "implement the WidgetBlock feature" or "add Logging
  support."

Follow `AGENTS.md` branching/versioning rules throughout in either mode. Don't skip steps or reorder them
(especially: PR only after first push, merge commit only, sync `main` before deleting the branch).

## 0. Preconditions

- `gh auth status` succeeds (PRs/merges use `gh`, already configured in this repo).
- Check `git status` on `main` **before** pulling:
  - **Clean** - `git switch main && git pull`, then proceed normally.
  - **Dirty, and the diff only touches `docs/ROADMAP.md`** (e.g. the user promoted a Group/Topic out of the
    backlog, reordered priority, or otherwise staged what to work on next) - this is the expected hand-off
    pattern in this repo: the user edits the roadmap on `main` and leaves it uncommitted, then names the
    Group/Topic to work. Treat the edit as **organizing future work**, carry it forward, and fold it into
    this run:
    1. `git pull` first if the branch is behind (a roadmap-only dirty diff rebases/merges cleanly in the
       normal case; if it doesn't, stop and ask rather than force it).
    2. Branch as normal (step 2) - `git switch -c` from a dirty `main` carries the uncommitted edit onto the
       new branch.
    3. Make it the **first commit** on the branch, separate from implementation, e.g.
       `docs(roadmap): promote WidgetBlock from backlog to scheduled`.
    4. Continue with step 1 (Pick the Topic/Group) using the roadmap as now edited.
    - **Exception:** if the edit *contradicts* already-completed/checked-off work (e.g. it un-checks a
      `[x]` Topic, rewrites a decision an Accepted ADR already recorded, or deletes history) - stop and ask
      the user before branching. That's not "organizing future work," it's a conflict worth a quick check.
  - **Dirty, and the diff touches anything else** (code, tests, other docs) - stop and ask the user before
    starting; never discard work.

## 1. Pick the Topic (or Group)

**Topic mode.** Read `docs/ROADMAP.md` top to bottom and take the
**first unchecked Topic (`- [ ]` with no unchecked children of its own)**, skipping anything already `[x]`.
Scan in document order across all of the file's sections, whatever they're labeled in this project -
whatever appears first wins, don't jump to a favorite section. If the first unchecked checkbox you hit is a
**Group** (it has child checkboxes), descend into it and take its first unchecked child Topic instead; never
branch on a Group itself in this mode.

If the roadmap organizes some section as a **table of Groups with per-verb (or per-aspect) sub-checkboxes**
- a common pattern for a feature made of several related functions - treat each table row as a Group and
each sub-checkbox as its own Topic. Take the first unchecked sub-checkbox under the first Group that has
one, in whatever order the table defines for this project (e.g. Select/Add/Update/Remove/ConvertFrom/
ConvertTo, if that's the project's standard verb set) - each sub-checkbox is its own function and its own
commit per step 3.

State the chosen Topic back to the user in one line before branching, e.g.:
> Next roadmap Topic: `ConvertTo-WidgetBlock` (Group: Widgets table).

**Group mode.** When the user names a Group/feature directly (e.g. "implement the WidgetBlock feature",
"add Logging support"), find that Group's line in `docs/ROADMAP.md` and collect **every unchecked child
Topic underneath it**, in document order. The whole Group becomes the unit of work for this run - all its
children, not just the first.

State the chosen Group and its remaining child Topics back to the user before branching, e.g.:
> Next roadmap Group: `WidgetBlock` - remaining Topics: `Add-WidgetBlock`, `Set-WidgetBlock`,
> `ConvertTo-WidgetBlock`.

If the Group is already fully `[x]`, say so instead of branching - there's nothing to do.

In either mode: if a checkbox reads as a bundle of unrelated changes (a Topic that should really be
several), it wasn't split correctly when added - split it into sibling Topics now (per `roadmap-add-item`'s
rules) before picking one, rather than branching on the whole bundle.

## 2. Branch

**Topic mode:** derive `<short-topic-name>` as a kebab-case slug of the Topic's text (3-6 words, drop the
leading verb article, keep it specific): e.g. "`ConvertTo-WidgetBlock`" -> `convertto-widget-block`;
"`Select-LegacyThing` → conforming name" -> `rename-select-legacything`.

**Group mode:** derive `<short-topic-name>` as a kebab-case slug of the Group's name/feature, not any one
child verb: e.g. `WidgetBlock` -> `widget-block`; `LoggingSupport` -> `logging-support`.

Prefix by change type per `AGENTS.md` (`feat|fix|docs|chore|refactor|test`); default to `feat/` for new
feature verbs/Groups or roadmap features, `fix/` for bug-section Topics, `docs/` for docs-only Topics:

```powershell
git switch main
git pull
git switch -c feat/<short-topic-name>
```

If step 0 found `main` dirty with a roadmap-only edit, `git pull` here is already done (or skipped per step
0's guidance) - just `git switch -c feat/<short-topic-name>` from the dirty `main` so the uncommitted edit
carries onto the new branch.

## 3. Implement

Work in small, reviewable commits, roughly **one commit per function + its Pester tests** (matches this
repo's history). For a non-function Topic (docs/refactor/manifest), one commit per logical change is fine.

**Topic mode:** run the loop below once, for the one chosen Topic.

**Group mode:** run the loop below once *per remaining child Topic*, in the order collected in step 1 - each
child still gets its own commit; don't merge several verbs into one commit just because they share a
branch/PR.

For each (Topic or child Topic):

1. Write/modify the `.ps1` (one function per file, matching this project's `<Verb>-<Noun>.ps1` naming
   convention and `public/`/`private/` placement per `AGENTS.md`).
2. Write/update its Pester test(s) under `tests/<ModuleName>/...` in the same commit.
3. Run tests locally (`./runTests.ps1` or `Invoke-Build Test -File ./.build.ps1`) and confirm they pass
   before committing - don't commit red tests.
4. `git add` the function + its test file(s) together; commit with a **Conventional Commit** message, scoped
   like existing history: `feat(widgets): Add-WidgetBlock + tests`, `fix(widgets): ConvertTo-WidgetBlock
   round-trip`.

If a design decision is made along the way (naming, verb semantics, a tricky library behavior), add an ADR
under `docs/adr/` (copy `0000-template.md`, next number, update `docs/adr/README.md` index) in its own
commit - don't bundle silently into a code commit. In Group mode this can happen more than once across the
run; each gets its own ADR commit when it happens, not one retroactive summary at the end.

## 4. Push and open a PR

- Push after the **first** commit (or once you have at least one green commit) - don't wait for the whole
  Topic/Group to be done: `git push -u origin feat/<short-topic-name>`.

- Open the PR right after that first push:

  ```powershell
  gh pr create --base main --head feat/<short-topic-name> \
    --title "<type>(<scope>): <summary>" \
    --body "<one-line summary of what/why, matching existing terse PR bodies>"
  ```

  **Topic mode:** title summarizes the one function, e.g. `feat(widgets): Add-WidgetBlock`.
  **Group mode:** title summarizes the feature, e.g.
  `feat(widgets): complete WidgetBlock feature (Add/Set/ConvertTo)` - name the Group and, briefly, which
  verbs it closes out.

  Match the terse one-line body style already used in this repo's PRs (not the full
  `.github/pull_request_template.md` checklist) unless the user asks for the fuller template.

- Keep pushing to the same branch/PR as you add commits - `git push` after each commit or small batch of
  commits, as often as needed. **Run tests before every push**, not just before merge. In Group mode this
  means pushing after each child Topic's commit, not just once at the end.

## 5. Finalize

Once everything is fully implemented and green, in the same branch/PR (not a follow-up):

1. **Topic mode:** tick the Topic's checkbox (`- [ ]` -> `- [x]`); if it was the last unchecked Topic under
   its Group, tick the Group too. **Group mode:** tick every child Topic just implemented, and tick the
   Group's own checkbox (all children should now be `[x]`). Update the "Current state" / relevant narrative
   section if the roadmap text describes behavior that changed - keep this update terse, matching existing
   style.

2. **Keep the roadmap from re-accumulating narrative.** If a checkbox's annotation has grown past a line or
   two of investigative prose (a correction, a research finding, "here's what I tried and why"), don't leave
   it inline:
   - Durable **decision** (naming, API shape, a "we will do X because Y" call) -> new/updated ADR in
     `docs/adr/` (own commit, per step 3's ADR guidance).
   - Dated **research/correction/handoff note** (not a decision, just investigative detail worth keeping) ->
     new file in `docs/history/` (`YYYY-MM-DD-slug.md`, see `docs/history/README.md`).
   - Either way, replace the inline prose with a one-line pointer (e.g. "See
     [docs/history/2026-12-10-foo.md](../history/2026-12-10-foo.md).") so the roadmap line stays scannable.

3. Add an entry under `## [Unreleased]` in `CHANGELOG.md` (Added/Changed/Fixed per Keep a Changelog).
   **Group mode:** one entry for the completed feature reads better than one per verb, e.g. "Added: full
   `WidgetBlock` feature support (Select/Add/Remove/Update/Set/ConvertFrom/ConvertTo)."

4. If implementing surfaced a new bug/gap worth tracking, file it now using `roadmap-add-item`'s rules (own
   Topic, correct section, end of section) in this same commit - don't lose it.

5. **Lint the markdown you touched.** If this project lints markdown with `rumdl` (per its `.rumdl.toml`),
   run `rumdl fmt` on every `.md` file changed in this step (at least `docs/ROADMAP.md`, `CHANGELOG.md`, and
   any new/updated ADR or `docs/history/` file), then skim the diff before committing:

   ```powershell
   rumdl fmt docs/ROADMAP.md CHANGELOG.md
   ```

   `fmt` auto-fixes wrapping, frontmatter quote/dash normalization, and similar `.rumdl.toml`-driven rules.
   If `rumdl check` still reports something after `fmt` (a rule it can't auto-fix), fix it by hand or, if
   it's a false positive (e.g. an illustrative placeholder path), leave it and don't chase it further. See
   the `rumdl-linter` skill (outside this repo) for the full command reference if you need it.

6. Commit these doc updates: `docs(roadmap): tick <topic/group>; changelog`.

7. Push.

## 6. Merge and clean up

```powershell
gh pr merge <number> --merge   # merge commit, not squash/rebase — this repo's convention
git switch main
git pull
git branch -d feat/<short-topic-name>
git push origin --delete feat/<short-topic-name>
```

This repo has "delete branch on merge" turned **off**, so the remote branch deletion is explicit - don't
rely on `--delete-branch` being automatic, and don't skip the remote delete. Confirm `git branch -a` no
longer lists the branch locally or under `remotes/origin/`.

## 7. Report and loop

**Topic mode:** tell the user what shipped (PR number, merged commit) and name the **next** unchecked Topic
per step 1, so they can decide whether to continue immediately or stop here.

**Group mode:** tell the user the Group is complete (PR number, merged commit, list of verbs closed out) and
name the **next** unchecked Topic or Group per step 1, so they can decide whether to continue immediately or
stop here.
