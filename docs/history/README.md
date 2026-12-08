# History

Dated, append-only notes: session turnovers, research spikes, corrections, and other context that doesn't
belong in a living document. Same discipline as `docs/adr/`: files here are **never edited after the fact**
to rewrite what happened — if something changes, add a new dated file and link back, don't alter the old
one.

## Convention

- File name `YYYY-MM-DD-slug.md`; kebab-case slug; date = when the note was written (not the subject's
  date, if different — put that in the note body).
- Sorts chronologically by filename. No numbering, no index file to maintain (unlike `docs/adr/README.md`,
  which is curated because ADR status changes over time; history entries don't).
- Content is whatever shape the note needs: a turnover/handoff doc, a research spike, a stale narrative
  correction pulled out of `docs/ROADMAP.md`, etc. No fixed template.

## Why this exists

`docs/ROADMAP.md` is a living checklist (see its "Task vocabulary: Topic vs Group" section) — it should
stay a short, current list of Topics/Groups plus a brief "Current state" summary. Dated investigative
narrative (corrections, research notes, session handoffs) doesn't belong inlined there: it goes stale
immediately (nothing keeps it in sync with later work) and it crowds out the checklist it's supposed to
support. Durable **decisions** still go in `docs/adr/` (and get superseded there, not edited); durable
**facts already proven true** get folded into the roadmap's "Current state" section or `CHANGELOG.md`.
Everything else dated and investigative — handoffs, "here's what I found," research not yet acted on —
lives here, linked from the roadmap or an ADR with a one-line pointer instead of being pasted inline.

This folder replaces the old single `docs/TURNOVER.md` pattern (one file, meant to be a session handoff,
that inevitably went stale the moment the next session did unrelated work — see
[2026-12-04-plan-mode-roadmap-review.md](2026-12-04-plan-mode-roadmap-review.md), the first entry migrated
into this shape). Each session/finding gets its own file instead of overwriting (and staling) the one file.
