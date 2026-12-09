---
name: Roadmap Add Item
description: |
 Add a new finding, idea, bug, or backlog entry to docs/ROADMAP.md as one or more properly-scoped
 Topic checkboxes, filed into the right section at the right priority position. Use whenever the user
 reports a bug, requests a new feature, or when work on another topic surfaces something new
 that should be tracked rather than fixed immediately.
---

# Roadmap Add Item

Adds new work to `docs/ROADMAP.md` using the same **Topic / Group** vocabulary the roadmap defines (see its
"Task vocabulary" section near the top) so that `roadmap-topic` can pick it up correctly later. Order in the
file is priority - there is no separate backlog, label, or issue tracker. This is a docs-only change; it
does not itself implement anything.

## 1. Understand the request

Get a one-line description of what should be tracked: a bug, a missing function, a design question, a doc
gap, a test gap, etc. If the user hasn't said which, ask only if genuinely ambiguous - most requests are
self-evident (e.g. "ConvertFrom-Widget throws on empty input" is a bug).

## 2. Split into atomic Topics

A Topic names **one** function, one fix, or one tightly-scoped change. If the request bundles multiple
independent changes (e.g. "add tests for X, Y, and Z", "rename A, B, and C"), split it into separate sibling
Topic checkboxes. If there's a natural shared label for them, add one **Group** checkbox as the parent and
nest the Topics under it (see this project's `docs/ROADMAP.md` for existing examples of the pattern);
otherwise add the Topics as plain siblings in the section.

Don't bundle unrelated changes into one checkbox even if the user phrased them as one sentence.

## 3. Find the right section

Match the new item to whichever existing top-level section in this project's `docs/ROADMAP.md` most
resembles it in kind - common section shapes include a bugs/findings section, a tests section, a
design/consistency section, a per-feature table (Groups with per-verb sub-checkboxes), and a
manifest/packaging section. Use this project's actual section headings; don't invent new taxonomy:

- A correctness/behavior bug -> whichever section already holds bugs/findings.
- A missing or incomplete test -> the tests section.
- A naming/structure/API consistency gap -> the consistency or design/refactoring section.
- A new feature with its own table row (a multi-function component, e.g. a new element/widget/resource
  type) -> the feature table, as a new Group or a new verb/aspect Topic under an existing Group if it
  already exists there.
- Build/manifest/packaging -> the manifest/dependencies section.
- Anything that doesn't fit an existing section header -> ask the user before inventing a new section.

## 4. Place it: end of section = lowest priority in that section

Insert the new Topic (or Group+Topics) as the **last** item(s) in the matched section, immediately before
the section's closing blank line / next `##`/`###` heading. This defaults new items to lowest priority
within their topic area - order = priority, so don't insert in the middle or top unless the user explicitly
says this is more urgent than existing items in that section, in which case place it there and say so back
to the user.

For a **table-style section** (Groups with per-verb/per-aspect sub-checkboxes - a common pattern for a
feature made of several related functions): if the row/Group already exists, add the new verb/aspect as a
sub-checkbox under it in whatever order the table already uses for that project. If the Group doesn't exist
yet, add a new Group at the end of its table (`scheduled` vs `backlog`, matching what the user intends) with
the project's standard sub-checkbox set, checking off any that already happen to exist.

## 5. Write the checkbox(es)

Keep the existing terse style of the file: short, code-spans for identifiers, parenthetical context only
where it disambiguates (see existing lines for tone). Don't add verbose prose - this is a scan-and-pick
list, not a design doc. If the finding needs more explanation than one or two lines - research notes,
"here's what I tried," a correction to earlier narrative - write that as its own dated file in
`docs/history/` (`YYYY-MM-DD-slug.md`; see `docs/history/README.md`) and leave a one-line pointer on the
checkbox instead (e.g. "See [docs/history/2026-12-10-foo.md](../history/2026-12-10-foo.md)."), not a
pasted-in paragraph.

## 6. Lint and commit

If this project lints markdown with `rumdl` (per its `.rumdl.toml`), run `rumdl fmt` on `docs/ROADMAP.md`
(and any `docs/history/`/ADR file you touched) before committing, then skim the diff - `fmt` auto-fixes
wrapping and `.rumdl.toml`-driven normalization; a leftover `rumdl check` finding is either a real
fix-by-hand or a known false positive (e.g. an illustrative placeholder path) - don't chase the latter. See
the `rumdl-linter` skill (outside this repo) for the full command reference if you need it.

```powershell
rumdl fmt docs/ROADMAP.md
```

This is a docs-only change - it does **not** need its own `roadmap-topic` branch/PR cycle by default:

- If you're in the middle of a `roadmap-topic` run and this finding came up as a side discovery, add it to
  the roadmap as part of that branch's own "finalize" commit
  (`docs(roadmap): tick <topic>; file <new item> for later`), not a separate branch.
- If this is a standalone request with no active branch, commit directly only if the user says so; otherwise
  prefer a small `docs/roadmap-add-<slug>` branch + PR, consistent with `AGENTS.md`'s "no direct commits to
  main" rule - ask the user which they want if unclear.

## 7. Confirm

Tell the user exactly what was added, to which section, and its position (e.g. "added as the last Topic
under the Tests section, right after the previous entry"), so they can re-sequence it if the placement
doesn't match their intended priority.
