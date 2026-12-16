# Architecture Decision Records

Durable records of significant architecture/design decisions for PSMarkdig - what we've **done** and what we
**will do**. Lightweight **Michael Nygard** format.

## Convention

- File name `NNNN-title.md`; zero-padded 4-digit number; kebab-case title; append-only numbering.
- `0000-template.md` is the template.
- **Status:** `Proposed` | `Accepted` | `Deprecated` | `Superseded by ADR-NNNN`. Decisions aren't edited to
  rewrite history; supersede with a new ADR. (Roadmap status `[x]`/`[ ]` lives in `docs/ROADMAP.md`.)
- Keep `Context`, `Decision`, `Consequences`. Add `Alternatives considered`, `Notes`, links.
- Cite code paths (`source/PSMarkdig/...`), `docs/ROADMAP.md`, `AGENTS.md`, PRs.

## Index

|                                #                                 | Title                                                                                                                                                                       | Status                                    |
| :--------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------- |
|                   [0001](0001-wrap-markdig.md)                   | Wrap Markdig's AST + pipeline; don't reimplement CommonMark                                                                                                                 | Accepted                                  |
|           [0002](0002-pin-single-markdig-load-once.md)           | Pin single Markdig 1.6.0; load once; coexist with `Markdig.Signed`; short names; `net10.0`; PowerShell 7.6 Core                                                             | Accepted                                  |
|             [0003](0003-minimal-markdigdocument.md)              | Minimal `MarkdigDocument` wrapper; removed `LineEnding`/`Modified`/`Extensions`/`ParsedAt`/`Metadata`                                                                       | Accepted                                  |
|         [0004](0004-extensions-as-markdig-shortcodes.md)         | `-Extensions` = `[string[]]` Markdig shortcodes; `+`-joined; no `MarkdownExtensionInfo`                                                                                     | Accepted                                  |
|                   [0005](0005-line-endings.md)                   | Line endings: rely on Markdig `NewLine`/trivia; `Get-MarkdownLineEnding`; remove `LineEnding`                                                                               | Accepted                                  |
|             [0006](0006-encoding-and-write-back.md)              | Encoding detection + original-encoding write-back; `Export-Markdown`                                                                                                        | Accepted                                  |
|           [0007](0007-verb-and-naming-conventions.md)            | Approved verbs; `<Verb>-Markdown<MarkdigObjectName>`; `Set-*` vs `Update-*`; `Select-*` vs `ConvertFrom/To-*`; `Export-*` vs `Write-*`; private plumbing                    | Accepted                                  |
|                [0008](0008-yaml-front-matter.md)                 | YAML front matter: `...MarkdownYamlFrontMatterBlock`; Yayaml; `Set`/`Update`; `-Ordered`; `PSMarkdig.YamlFrontMatter`                                                       | Accepted                                  |
|           [0009](0009-remove-vt100-plan-extension.md)            | Remove broken `-AsVT100Encoded`; plan proper Markdig VT100 extension                                                                                                        | Accepted (removal) / Proposed (extension) |
|      [0010](0010-modulebuilder-packaging-and-versioning.md)      | ModuleBuilder; trunk-based PR-only merge-commit; Conventional Commits; SemVer from git tag; `RequiredModules`; `CopyPaths`; shipped-DLL fallback; `dotnet` optional locally | Accepted                                  |
|      [0011](0011-setmarkdownheading-setext-and-document.md)      | Update-MarkdownHeadingBlock: Setext→ATX; optional -Document; SetData/GetData                                                                                                | Proposed                                  |
|              [0012](0012-agents-md-conventions.md)               | AGENTS.md canonical project conventions; recorded as ADRs                                                                                                                   | Accepted                                  |
|     [0013](0013-headingblock-naming-and-set-update-split.md)     | `MarkdownHeadingBlock` naming (`HeadingBlock` suffix); `Set-*`/`Update-*` split                                                                                             | Accepted                                  |
|       [0014](0014-comma-wrap-enumerable-single-matches.md)       | Comma-wrap (`,$item`) enumerable single matches (e.g. `ListBlock`) before re-emitting from a pipeline function; rejected `Write-Output -NoEnumerate`                        | Accepted                                  |
|  [0015](0015-markdigelement-wrapper-for-enumerable-elements.md)  | `MarkdigElement` wrapper for enumerable Markdig block/inline types, superseding ADR-0014's comma-wrap pattern                                                               | Accepted                                  |
| [0016](0016-markdowntasklist-thin-wrapper-over-listitemblock.md) | `MarkdownTaskList` as a thin wrapper over `MarkdownListItemBlock`; typed `ConvertFrom-MarkdownTaskList` output                                                              | Accepted                                  |
| [0017](0017-table-family-roundtrip-renderer-and-implementation.md) | Custom Roundtrip renderer for GFM pipe tables; Table/TableRow/TableCell direct-construction vs. reparse split; documented renderer limitations                             | Accepted                                  |
