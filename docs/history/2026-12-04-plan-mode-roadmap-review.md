# PSMarkdig — Turn-over / Context Handoff

Generated during a Plan-mode review. Date context: Fri Dec 04 2026.
**No project source was modified.** Turn-over doc. Originally `docs/TURNOVER.md`; moved into
`docs/history/` 2026-12-07 (see [docs/history/README.md](README.md)) — content below is unchanged/frozen.
A working copy also remained at `C:\Users\TimAldrich\.opencode\plan\PSMarkdig-turnover.md`.

---

## 1. Goal & scope

The user asked: *"look over the code base, and the docs/ROADMAP.md file and suggest a prioritized list
of changes."* I produced a prioritized, verified plan (Tiers 0–7), then folded in the user's six
answers to my decision points (see §7). Next step on confirmation: implement, starting with Tier 0.

I am currently in **Plan mode**: discussion only; cannot edit files. To implement, the user must switch
agents/out of Plan mode. Per repo `AGENTS.md`, work should go on a `feat/<slug>` or `fix/<slug>`
branch off `main`, then PR → merge commit → back to `main`.

---

## 2. Environment

- OS: Windows (`win32`); shell = **PowerShell 7.6.10**; **.NET 10** runtime in PS 7.6.
- **`dotnet` CLI is NOT installed.** `.build.ps1 add_markdig_lib` cannot run; rely on committed DLLs.
- Working directory / git root: `C:\Users\TimAldrich\projects\PSMarkdig`.
- Git: branch `main`, up to date with `origin/main`, **with uncommitted local changes** (see §5).
- Scratch/temp approved: `C:\Users\TimAldrich\AppData\Local\Temp\opencode`.
- **Plan mode blocks writes** outside `C:\Users\TimAldrich\.opencode\plan` (verified empirically).

---

## 3. Project (PSMarkdig)

- Open-source PowerShell module wrapping **Markdig** (Markdown → AST), exposing `Select/ConvertFrom/
  ConvertTo/Add/Update/Remove` per element type. Goal: programmatic Markdown manipulation.
- `AGENTS.md` (agent instructions), `docs/Agents/project-structure.md`, `docs/ROADMAP.md`.
- Module source: `source/PSMarkdig` (`PSMarkdig.psd1`, `PSMarkdig.psm1`, `suffix.ps1`, `Configuration.psd1`,
  `classes/MarkdigDocument.psm1`, `enum/`, `private/`, `public/`). `using namespace` is **per file**.
- `public/Parser`: `Import-Markdown`, `Get-MarkdigExtension`, `Get-MarkdigAttribute`.
  `public/Element`: `Get-MarkdigType`, `Select-MarkdigDescendant`, `Select-MarkdownHeading`, `Add/Set/
  Remove-MarkdownHeading`, `Format-HeadingText`, `Select-FencedCodeBlock`, `Select-MarkdownYamlFrontMatterBlock`,
  `ConvertFrom-MarkdownYamlFrontMatterBlock`, `Update-MarkdownYamlFrontMatter`, `Remove-MarkdownYamlFrontMatterBlock`.
  `public/Output`: `Write-MarkdownElement`.
  `private/Parser`: `ConvertTo-MarkdigObject`, `New-MarkdigPipeline`, `New-MarkdigPipelineBuilder`,
  `Get-MarkdigPipeline`, `New-MarkdownParserContext`, `Show-MarkdigAst`.
  `private/Text`: `Convert-LineEndings`, `Get-FileEncoding`, `Test-WindowsLineEnding`.
  `private`: `Import-DependentLibrary`, `Completers/*`.
- Class `MarkdigDocument` wraps `[Markdig.Syntax.MarkdownDocument]` (prevents pipeline unrolling since
  `MarkdownDocument` is `IEnumerable`), carrying `Ast, Pipeline, Context, Path, Encoding, LineEnding,
  Extensions, Modified, Metadata, ParsedAt`, `MarkModified()`, `ToString`.
- **No `ConvertTo-Markdown*`, no `Export-Markdown`/`Write-Markdown`, no `Add-MarkdownYamlFrontMatter`.**
- Source manifest currently exports **`'*'`** (functions/cmdlets/vars/aliases); **no `RequiredModules`;
  `RequiredAssemblies` = `bin/markdig/1.1.2/lib/net10.0/markdig.dll`**; no `PowerShellVersion`;
  no `CompatiblePSEditions`; `ModuleVersion 0.1.0`; `PreRelease 0001`.
- **No `source/PSMarkdig/build.psd1`** (ModuleBuilder) despite docs; `.build.ps1` minimal
  (`add_markdig_lib`/`Validate`/`Test`; `dotnet package download` no-unpack); **no `.github/workflows` CI**;
  `PSScriptAnalyzerSettings.psd1` references machine-specific `~/projects/AnalyzerRules` + PS5.1 targets;
  `docs/PSMarkdig/` empty for platyPS; `docs/ROADMAP.md` says Markdig 1.1.2.
- Tests: **Pester** under `tests/PSMarkdig/...`; `runTests.ps1`; **no `tests/data/`** (yet
  `debugHarness.ps1` references `tests/data/GenericAttributesSpecs.md`); **not BDD/data-driven** (roadmap says move).
- Version computed **at build time from git tag** (`v0.1.0-3-ae55f82` style) per `AGENTS.md`.

---

## 4. What I did

1. Read `AGENTS.md`, `docs/ROADMAP.md` (incl. "Review findings (2026‑10‑07)" backlog + Markdown Elements
   tables), `docs/Agents/project-structure.md`, README, `.build.ps1`, `PSScriptAnalyzerSettings.psd1`.
2. Read every source file in `source/PSMarkdig` (not `bin/`).
3. **Ran the source module** and **`runTests.ps1`**.
4. **Empirically reproduced** each suspicious claim (see §6, tagged **[verified]**) with smoke tests.
5. Checked loaded assemblies + .NET **type identity**.
6. Checked external modules (`Configuration`, `Yayaml`, `Metadata`) + **`ConvertFrom-Yaml`** shape.
7. **`websearch`**: confirmed **latest stable Markdig = 1.6.0** (2026‑11‑04); `Markdig.Signed` exists.
8. Checked `Test-Path -IsValid` semantics.

---

## 5. Current repo state

- `git status`: on `main`, synced; **uncommitted**: modified `.build.ps1`, `PSMarkdig.psm1`, `suffix.ps1`,
  `cspell.config.yaml`; deleted `.cspell/project-dictionary.txt`; untracked `.config/`, `.rumdl.toml`,
  `AGENTS.md`, `docs/Agents/`, `docs/ROADMAP.md`. (`docs/ROADMAP.md` + `docs/Agents/` are untracked.)
- `suffix.ps1` (working tree): commented `# 1.1.2`, active `Import-DependentLibrary -Name 'markdig'
  -DotnetVersion "10.0" -LibraryVersion "1.6.0"`. `PSMarkdig.psd1` still pins **1.1.2**. `bin/` has
  **both `markdig/1.1.2` and `markdig/1.6.0`**; `out/markdig.1.6.0.nupkg`.
- **Tests: 134 passed, 9 failed, 1 skipped** (5.1s). **All 9 failures are YAML front-matter**; and two
  use a **nonexistent `Select-MarkdigYamlFrontMatter`**:
  - `ConvertFrom-MarkdownYamlFrontMatterBlock` PSTypeName (`PSMarkdig.YamlFrontMatter`); `-AsHashtable`.
  - `Select-MarkdownYamlFrontMatterBlock` title/author/tags/PSTypeName; raw-`MarkdownDocument`.
  - `ConvertTo-MarkdigObject` + `Import-Markdown` "pipe to downstream" `.title`.

---

## 6. Findings (prioritized; tags: [verified] reproduced, [roadmap] in ROADMAP, [new] not tracked)

### P0-1 Markdig version soup + broken .NET type identity [verified, partly roadmap]
- On fresh import **3-4 Markdig assemblies** load: `Markdig 1.1.0.0` (package 1.1.2, via
  `RequiredAssemblies`; **effective parsing assembly**); `Markdig 1.6.0.0` **in-memory twice** (double
  suffix); **`Markdig.Signed 0.44.0.0` shipped by PowerShell 7.6**; (Markdig 1.6.0.0 present but unused).
- `suffix.ps1` enables **1.6.0** but manifest pins **1.1.2**; both DLLs ship; roadmap says 1.1.2. [new]
- **Fully-qualified `[Markdig.Syntax.*]` literals resolve to `Markdig.Signed 0.44.0`**; `$ast -is
  [Markdig.Syntax.MarkdownDocument]` → `$false`. Only **short names + `using namespace`** resolve unsigned.
  `[Markdig.MarkdownDocument]` invalid; `[Markdig.Markdown]` → `Markdig.Signed`. [verified,new]
- **`Get-MarkdigType` scans `[Markdig.Markdown].Assembly` = `Markdig.Signed 0.44.0`** (59 types) not active
  Markdig 1.1.0.0; `-as [Type]` + `MakeGenericMethod` can pick wrong/absent types; not cached; short-name
  ambiguity. [verified,roadmap] → use `[Markdig.Syntax.MarkdownObject].Assembly`, cache, disambiguate.
- **`Write-MarkdownElement -AsVT100Encoded` broken**: `Cannot find an overload for "Insert"...`.
  `VT100Renderer` (`Microsoft.PowerShell.MarkdownRender`, **`Markdig.Signed`**-based) + unsigned
  `YamlFrontMatterRoundtripRenderer`. [verified,roadmap] (roadmap says 1.1.2; actual `Markdig.Signed 0.44`).
- `YamlFrontMatterRoundtripRenderer` inserted at index 0 for **every** renderer. [new]

### P0-2 Module loader `PSMarkdig.psm1` [verified, roadmap]
- `suffix.ps1` dot-sourced **twice** → `Import-DependentLibrary` runs twice → **Markdig 1.6.0.0 loaded twice**. (262-270)
- Prefix uses `$_` instead of `$prefixFile`. (112) [roadmap says `$prefixFile`]
- OnRemove removes `$typeToExport` in `$typeName` loop → only last type cleaned. (277-282)
- `$fullTypeToExport` never assigned → "already exists" never fires. (228)
- `$__save_pref` captured **after** `$DebugPreference='Continue'`, only when debug on; `finally` nulls
  prefs when `$__save_pref` null. Save before, always restore. (33-46,284-286)
- Smaller: `LoadOrder.txt` comment regex `^\s*#$`→`^\s*#`; `$typesToExport.Count` on `$null`;
  `using namespace` doesn't propagate to dot-sourced files; `.psm1` loaded via `[scriptblock]::Create` not
  `using module`. [new]

### P0-3 `Import-DependentLibrary` [verified, new]
- `Test-Path **-IsValid**` checks **syntax, not existence** (returns `$true` for nonexistent) → path
  "validation" can't throw; failure deferred to `[File]::ReadAllText`. Use `Test-Path`.
- **Case:** `markdig.dll` vs shipped **`Markdig.dll`**; same in `RequiredAssemblies`. Fine on Windows,
  **fails on Linux/macOS**. `-DotnetVersion`/`-LibraryVersion`; no already-loaded check; `Assembly::Load(
  byte[])` separate contexts (root of P0-1).

### P0-4 `Import-Configuration` undeclared dependency [verified, roadmap]
- `Get-MarkdigExtension` calls `Import-Configuration`, **not defined in module**; works only because
  **`Configuration`** module installed. `Configuration.psd1` at root, **not** loaded by loader (only
  enum/classes/private/public scanned). `RequiredModules` empty. Also **`Metadata`** (`Update-Object`),
  **`Yayaml`** (`ConvertFrom-Yaml`, `ConvertTo-Yaml`, `Add-YamlFormat`). Declare + pin `RequiredModules`.

### P1-1 `Import-Markdown` / pipeline contract [verified, roadmap]
- `Import-Markdown -Extensions` is `[string[]]`, forwarded to `[PSTypeName('PSMarkdig.MarkdownExtensionInfo')]`
  → **`-Extensions 'pipetables','yaml'` and `'advanced+yaml'` throw**; `-Extension` works only via prefix;
  README `-Extension`; README `Write-Markdown`; README `Set-MarkdownHeading` no `-Document`;
  README `README.md | Import-Markdown`; help `Select-MarkdigYamlFrontMatter`; `-Extension(s)`. [roadmap]
- **`'Mathmatics'` typo** → math never enabled; `Where Name -Like` silently skips; `Mathematics` in
  `Configuration.psd1`. [verified,roadmap] suggest `Write-Warning`.
- **`[TextWriter]`/`[File]` without `using namespace System.IO` "throws"**: **empirically PS7.6 resolves
  them; `-DebugParser -LogPath` works.** [verified stale,roadmap] Real: undefined `$context`
  (`$context.Properties.Keys.Count` empty debug), missing `using namespace System.IO`, `$null.Properties`
  silent. `Mathmatics` stands. `[MarkdownPipeline]` etc fine.
- Cosmetic `Write-Debug "Parsing '$"`. [new]

### P1-2 `Import-Markdown -Content` array + encoding [verified, roadmap]
- `$collect.Add($Content)` adds whole array → **array form ≠ string/piped form**; use **`AddRange`**;
  piped unaffected. `@('# h','','text')` lost blank line. [roadmap]
- **Encoding detected, never used** (`[File]::ReadAllText($File)`); use `[File]::ReadAllText($File,
  $encoding)`. [roadmap] **`$encoding` not reset per file** → reuse on failure. [roadmap]
- `Get-FileEncoding` **regression vs own docs**: promises UTF-8 fallback, returns `$null` (2 spots) →
  `$result.Encoding=$null` wipes `MarkdigDocument.Encoding`; `[Encoding]::ASCII` can corrupt; **8192-byte
  sample can split UTF-8 → `$null`**. Restore fallback. [verified,new] (`-IsValid` here too.)
- `Get-Content | Import-Markdown` strips endings → LF detection; `[File]::ReadAllText` path keeps fidelity. [new]

### P1-3 YAML front matter [verified, partly roadmap]  ← resolves to user's decision #3
- **`Select-MarkdownYamlFrontMatterBlock` returns raw `YamlFrontMatterBlock`, not converted**, despite
  `.DESCRIPTION`; **`ConvertFrom-MarkdownYamlFrontMatterBlock`** does conversion. **[user rule:
  Select→Markdig, Convert*→convert].** → **rewrite 9 tests** to `Select… | ConvertFrom…`; fix docs.
- **PSTypeName:** code `PSMarkdig.YamlFrontMatterBlock`; tests `PSMarkdig.YamlFrontMatter`. Pick.
- **`-Ordered` no-op; `-Options @{Ordered=$true}` throws.** **Yayaml `ConvertFrom-Yaml` has NO `-Ordered`**
  (params `InputObject,NoEnumerate,Schema`+common) and **already returns `OrderedDictionary`.** [verified,
  roadmap] **`-AsHashtable`→unordered `[hashtable]`.** Reconcile `-Ordered`/`-AsHashtable`/`-Options`.
- **`Update-MarkdownYamlFrontMatter` never `MarkModified()`.** [verified,roadmap] Also no output/`-PassThru`;
  `Remove-MarkdownYamlFrontMatterBlock` uses `.Modified=$true` not `MarkModified()`. [new]
- **Hard-coded `` `n ``** instead of `$Document.LineEnding`. [verified,roadmap] (CRLF doc → LF front matter.)
- `$conversion_depth=16`, `$indentLists`, `$scalar_style=SingleQuoted`, `$collection_style=Block`
  hard-coded; `Add-YamlFormat`+`ConvertTo-Yaml`; re-parses generated YAML. [roadmap]
- `Update-MarkdownYamlFrontMatter` **merge** (`Update-Object`). `ShouldProcess`. 
- **Add tests** `Update-MarkdownYamlFrontMatter` + `Remove-MarkdownYamlFrontMatterBlock`. [roadmap]
- **Naming:** `...YamlFrontMatterBlock` vs `...YamlFrontMatter`; `Update-MarkdownYamlFrontMatter`
  + aliases `Update-MarkdownFrontMatter`/`Update-FrontMatter`; `Update-MarkdownYamlFrontMatter` vs
  `...Block`. [roadmap] ConvertFrom uses `-Block`/`-Document`; `PSMarkdig.YamlFrontMatter*`.
- `ConvertTo`/`Add` missing. [roadmap]

### P1-4 Headings [verified, roadmap + new]
- **`Set-MarkdownHeading` on Setext promoted to ≥3 stays `IsSetext`** → emits `Title`+`---`, re-parses
  **setext H2**, not H3. Convert to ATX when `Level≥3` (`IsSetext=$false`, `HeaderChar`,`HeaderCharCount`).
- `Set-MarkdownHeading` also sets `HeaderCharCount=$Level` on setext. **`-Document` `[Mandatory]`.** [roadmap]
- `-Text` rebuilds single `LiteralInline`, **drops inline markup**. [new]
- **`Format-HeadingText`:** accumulates `$headingText` across pipeline, `-NoLink` **overwrites**, assumes
  `.Content`, no null-`Inline`. [new,roadmap rename]
- `Add-MarkdownHeading` trivia best-effort; `-PassThru`. [new]
- **user #6 + roadmap:** `Set-*`=overwrite, `Update-*`=modify → **`Set-MarkdownHeading`→`Update-MarkdownHeading`
  (alias `Set-MarkdownHeading`)**; `-Document` optional. **(see §7#6 conflict)**

### P1-5 `Write-MarkdownElement` + write-back [verified, roadmap]
- `-AsVT100Encoded` broken (P0-1). `YamlFrontMatterRoundtripRenderer`. **drops `LinkReferenceDefinition`s
  by default** (`-RenderLinkReferences`; `[ref]: url` lost). [roadmap] `Write-Output`.
- **Write-back milestone:** no **`Export-Markdown`** (roadmap `Write-Markdown`; README `Write-Markdown`).
  Write `[MarkdigDocument]`→`$Document.Path`/`-Path`, original `Encoding`+`LineEnding`, keep link-refs;
  round-trip tests. **user #4 → `Export-Markdown`.** [roadmap]

### P1-6 `Convert-LineEndings` [verified, roadmap + new]
- **No-switch default errors** `No EOL format specified` though `DefaultParameterSetName='Unix'` + docs
  "Unix (LF) is the default." **Broken sets:** `-LF` in `Unix`, `-Unix` in `LF`, `-CRLF`/`-Windows`
  separate; can't combine. **`Get-Content`/`Set-Content` rewrites losing encoding + trailing newline.**
  `$file.Name` on `[string[]]`. **private/ + exported.** add tests. (PS `Set-Content` PS7=UTF8NoBOM.)

### P1-7 Other verified correctness [verified, partly new]
- `Test-WindowsLineEnding`: `-match '\r\n$'` only if CRLF at **EOF**; doc says "contains". `-match '\r\n'`. add tests. [new,roadmap]
- `ConvertTo-MarkdigObject` `[string]::IsNullorEmpty($collect)` on `ArrayList` (works via PS join);
  `$Content=$collect` vs string; `[Markdig.MarkdownDocument]`; error-wrap loses stack/`ErrorRecord`;
  `$Script:ParserDebugWriter`; `Remove-Variable`; `IsNullorEmpty`. [new,roadmap]
- `[Markdig.MarkdownDocument]` invalid; `[Markdig.Markdown]`→wrong assembly. [verified]
- `MarkdigDocument`: `Extensions` `OrderedList[IMarkdownExtension]`; `Encoding` default UTF8 → `$null`;
  no `SetData`; `Modified`. [new,roadmap]
- `Get-MarkdigType` outputs PSCustomObject; `Type`+`FullName`. `Get-MarkdigExtension` `^Use\w+`. [new]
- `Select-FencedCodeBlock` forwards all params to `Select-Object`, applied **per pipeline item**. [new,roadmap]
- `Show-MarkdigAst`. [new]

### Tier 2 Manifest / dependencies / build [roadmap + new]
`PowerShellVersion='7.6'`, `CompatiblePSEditions=@('Core')`, `RequiredModules`, explicit exports (**user
#5**), `build.psd1`, version-from-tag, `add_markdig_lib` (dotnet-optional+unpack+pinned; **dotnet absent
here**), `Validate`/`Test`, **CI**, analyzer settings, `tests/data`, `debugHarness`, cspell, docs/platyPS,
`docs` reconcile, **Markdig latest=1.6.0 not 1.1.2**, `Markdig.Signed 0.44` coexistence. 

### Tier 4 API consistency [roadmap + user]
`-Document` optional + `SetData`, `ArgumentTransformationAttribute`, `New-PSMarkdigErrorRecord`,
Write-Debug helper, cache `Get-MarkdigType`, shared `Select-*` selection, naming (**user #6** + #4),
`Set-StrictMode`.

### Tier 6 Element backlog [roadmap]
`<Verb>-Markdown<Element>`; finish YAML/Heading/Paragraph; backlog (`List*`,`TaskList`,`Quote`,`Alert`,
`Table*`,`LinkInline`,`Emphasis`,`CodeInline`,`Literal`,`LinkReferenceDefinition*`,`ThematicBreak`,
`Html*`,`Math*`,`Footnote*`,`Abbreviation*`,`CustomContainer*`,`Figure*`,`DefinitionList*`,`Emoji`,
`SmartyPant`,`JiraLink`,`LineBreak`,…); **re-verify against Markdig 1.6.0**; custom extensions later.

---

## 7. DECISIONS LOCKED IN (user's six answers)

1. **Markdig latest + single load + exact pin; tagged PSMarkdig release.**
   - **Markdig 1.6.0** (latest stable; already in `bin/markdig/1.6.0`); **drop `bin/markdig/1.1.2`.**
   - **Load once:** `RequiredAssemblies = @('bin/markdig/1.6.0/lib/net10.0/Markdig.dll')` **AND remove
     `Import-DependentLibrary` from `suffix.ps1`**; fix double-source; `Markdig.dll` casing; `net10.0`
     (`netstandard2.0` fallback); `PowerShellVersion='7.6'`, `CompatiblePSEditions=@('Core')`.
   - **Exact-version pin**; `.build.ps1 add_markdig_lib` fetch `Markdig --version 1.6.0`, unpack, tolerate
     no `dotnet`, not float. **"maybe pin a version to a tagged release of PSMarkdig" → YES:** keep
     build-time version-from-tag; publish `vX.Y.Z`; consumers pin PSMarkdig to a tag; don't hand-edit
     `ModuleVersion`.
   - Solve type identity; coexist with PS 7.6 **`Markdig.Signed 0.44.0`**; verify against **1.6.0**.
2. **`-Extensions`: shortcodes + `MarkdownExtensionInfo`, pipeline.** Accept `[string[]]` Markdig
   **shortcodes** (`pipetables`,`yaml`,`advanced`,`advanced+yaml`,`+`-joined) **and/or**
   `PSMarkdig.MarkdownExtensionInfo` (`Get-MarkdigExtension`), **`ValueFromPipeline`**, normalize via
   **`ArgumentTransformationAttribute`**; **drop `[PSTypeName]`**; fix `Mathmatics`→`Mathematics`; warn on
   unknown; **one name `-Extensions`**; update `Import-Markdown`+`ConvertTo-MarkdigObject`+
   `New-MarkdigPipeline`+README.
3. **Select returns Markdig; Convert converts.** `Select-Markdown*` (+ private `Select-MarkdigDescendant`)
   return raw Markdig; `ConvertFrom-*`/`ConvertTo-*` convert. **Conflicts with 9 red tests → rewrite tests.**
   `Select-MarkdownYamlFrontMatterBlock` raw `YamlFrontMatterBlock` + `ConvertFrom-MarkdownYamlFrontMatterBlock`;
   fix `.DESCRIPTION`; PSTypeName **`PSMarkdig.YamlFrontMatter`**; `-AsHashtable`/`-Ordered`/`-Options`;
   `ConvertFrom-Yaml` reality; `-Ordered`/`-AsHashtable`. Fix nonexistent `Select-MarkdigYamlFrontMatter`.
   Naming `...Block`. **NOTE:** this means `ConvertTo-MarkdigObject`/`Import-Markdown` test + help need edits.
4. **Write-back verb `Export-*`.** **`Export-Markdown`** (not `Write-Markdown`); output-to-file vs
   pipeline-to-string (`Write-MarkdownElement`→pipeline string; `Export-*`→file; `Out-*`→host); original
   encoding/line-ending; `SupportsShouldProcess`. Keep `Write-MarkdownElement`.
5. **All Markdig functions private.** Explicit `FunctionsToExport`; no `'*'`; move `*-Markdig*` + helpers
   to `private/` (`ConvertTo-MarkdigObject`,`Get-MarkdigType`,`Select-MarkdigDescendant`,`Get-MarkdigExtension`,
   `Get-MarkdigAttribute`,`Get-MarkdigPipeline`,`New-MarkdigPipeline*`,`New-MarkdownParserContext`,
   `Show-MarkdigAst`,`Import-DependentLibrary`,`*Completer`,`Get-FileEncoding`,`Convert-LineEndings`,
   `Test-WindowsLineEnding`). **Overrides roadmap "stay exported or private".** Public = `Import-Markdown`,
   `Select-Markdown*`, `ConvertFrom/To-Markdown*`, `Add-Markdown*`, `Set-/Update-Markdown*`, `Remove-Markdown*`,
   `Write-MarkdownElement`, `Export-Markdown`. `MarkdigDocument` type accelerator stays. **Select* still
   returns raw Markdig object (#3).** 
6. **Verb semantics: `Set-*` overwrites; `Update-*` modifies.** `Set-X` replaces wholesale; `Update-X`
   partial in-place. `Update-MarkdownYamlFrontMatter`=merge + **`MarkModified()`** + `-PassThru`;
   **`Set-MarkdownHeading`→`Update-MarkdownHeading` + alias `Set-MarkdownHeading`** (it currently partial
   in-place edits); reserve `Set-*`. roadmap verb table `Update`. 

---

## 8. Conflicts / implications to confirm

- **#3 vs 9 red tests:** Select-raw vs tests expecting Select converts → rewrite tests; PSTypeName choice.
- **#6 vs roadmap + current `Set-MarkdownHeading`:** rename→`Update-*`+alias; `Set-*`=overwrite; roadmap
  `Set-`vs`Update-` answered.
- **#5 vs roadmap + current exports:** `*-Markdig*` private; `Select-MarkdigDescendant` internal; explicit
  list; existing tests adjust to module-scope/private.
- **#4 vs current `Write-MarkdownElement` + roadmap `Write-Markdown`:** add `Export-Markdown`; keep
  `Write-MarkdownElement`.
- **#1 "latest available" vs "pin":** latest stable **1.6.0** + **exact pin** + tagged PSMarkdig releases.
  `dotnet` absent; ship `net10.0` `Markdig.dll`.
- `-Ordered`/`-AsHashtable`/`-Options` (not in my 6) still to settle; Convert* handles conversions.
- Front-matter function naming (`...Block`/`...YamlFrontMatter`) resolved by #3 to `Select-MarkdownYaml
  FrontMatterBlock` + `ConvertFrom-MarkdownYamlFrontMatterBlock`; `Update/Remove` naming minor.

---

## 9. Stale roadmap corrections (verified)

1. `[TextWriter]`/`[File]` without `using namespace System.IO` **doesn't throw** on PS7.6; `$null.Properties`
   silent. Real: undefined `$context`, missing `using`, `Mathmatics`.
2. VT100 note "not 1.1.2 assembly" → actual `Markdig.Signed 0.44.0` vs unsigned `Markdig 1.1.0.0`(+1.6.0.0
   twice); **effectively 1.1.2, not 1.6.0**, despite `suffix.ps1`. 
3. `ConvertFrom-MarkdownYamlFrontMatterBlock -Ordered` → **Yayaml has no `-Ordered`**; already ordered.
4. `-DebugParser -LogPath` works; `$__save_pref` naming; OnRemove/`$fullTypeToExport`/`$typeName`/
   `$prefixFile` details.
5. **`-IsValid` non-validation** + `markdig.dll` case [not in roadmap].
6. `Convert-LineEndings` sets + encoding [not in roadmap]; `Test-WindowsLineEnding` `\r\n$` [not];
   `Format-HeadingText` accumulation [not]; `Get-FileEncoding` `$null` [not]; per-item selection [not];
   `Markdig.Signed` ambiguity [not]; `Import-Configuration` [partly]; no CI [not]; analyzer [not];
   `tests/data` [not]; `-Options @{Ordered}` throws [not]; `Select-*` raw vs tests conflict [not]; `Set-`/
   `Update-` semantics [roadmap open → answered]; `Export-Markdown` [roadmap + answered]; `*-Markdig*`
   private [roadmap open → answered].

---

## 10. Prioritized plan (final)

**Tier 0 Foundation:** clean tree→branch; single Markdig 1.6.0 load-once; type-identity; loader fixes;
`Import-DependentLibrary`; manifest + `RequiredModules` + explicit exports (**#5**); `PowerShellVersion=7.6`+
`Core`; `build.psd1`; version-from-tag; `add_markdig_lib`; packaging; **CI**. 
**Tier 1 Green+correctness:** **`-Extensions` (#2)**; `Import-Markdown` (`AddRange`,encoding,reset,
fallback,`using`,help); **YAML Select/Convert (#3)** + `MarkModified`+`LineEnding`+naming; **headings
(#6,Setext,`-Document`,inline,`Format-HeadingText`)**; **`Write-MarkdownElement`+`Export-Markdown`(#4)**;
**`Convert-LineEndings`**; `Test-WindowsLineEnding`; `ConvertTo-MarkdigObject`; `MarkdigDocument`;
`Select-FencedCodeBlock`. 
**Tier 3 Write-back:** `Export-Markdown` + round-trip. 
**Tier 4 Consistency:** `-Document`,`SetData`,`ArgumentTransformation`,`New-PSMarkdigErrorRecord`,Write-
Debug,cache,shared selection,naming (#4/#6),strict. 
**Tier 6 Backlog:** Markdig 1.6.0-verified elements + custom extensions. 
**Tier 7 Tests+docs:** green; add listed tests; BDD+data; platyPS; README+roadmap+Agents. 
**Roadmap principle retained:** review findings before more element types; `docs/ROADMAP.md` is source.

---

## 11. Suggested execution order / next step

1. Commit/clean tree; `feat/` branch. 
2. **D1 + D5:** single Markdig 1.6.0 + type identity + loader + manifest/exports + RequiredModules. 
3. Green + **D3** YAML + **D2** `-Extensions`. 
4. Verified bugs + **D4** `Export-Markdown` + **D6** `Set/Update`. 
5. Consistency + backlog + tests/docs. 

**On confirmation of §7/§8 + target tier, implement** (requires leaving Plan mode). Still nothing modified.

---

## 12. Evidence appendix — commands run (read-only in Plan mode)

- `read`/`grep`/`glob` on source/docs/tests/README/`.build.ps1`/manifest/`suffix.ps1`/`PSMarkdig.psm1`/
  `Configuration.psd1`/`MarkdigDocument.psm1`/all `public`+`private`. 
- `pwsh -NoProfile -File .\runTests.ps1` → 134/9/1. 
- `pwsh ... Import-Module .\source\PSMarkdig\PSMarkdig.psd1 -Force` + `Get-Command -Module PSMarkdig`. 
- Assembly inventory `[AppDomain]::CurrentDomain.GetAssemblies() | ? Name -match Markdig`. 
- Type probes `[Markdig.X].Assembly`, `-is`, `-as [Type]`, `GetType`, `MakeGenericMethod`.Invoke. 
- `Import-Markdown` smoke (`-Content`,array,piped,`-Extensions`,`-Extension`,`-DebugParser -LogPath`,
  encoding/LineEnding,`Select-MarkdownYamlFrontMatterBlock`,`ConvertFrom-...`,`Update-...`,`Write-
  MarkdownElement`,`-AsVT100Encoded`,`Set-MarkdownHeading`,setext,`Convert-LineEndings`,`Show-Markdown`). 
- `Update-MarkdownYamlFrontMatter` (Modified/output/LineEnding). 
- `ConvertFrom-Yaml` (Yayaml) params + return type; `Import-Configuration` source; `Get-MarkdigExtension`. 
- `Test-Path -IsValid`. `TypeAccelerators::Get`. `git status`/`git diff`/`git log`. `dotnet --version`. 
- `websearch`: latest Markdig. 
- (temp scratch scripts were blocked by Plan mode; none written.)

---

## 13. Key file references

- `AGENTS.md`; `docs/ROADMAP.md`; `docs/Agents/project-structure.md`; `README.md`. 
- `source/PSMarkdig/PSMarkdig.psd1`; `PSMarkdig.psm1`; `suffix.ps1`; `Configuration.psd1`. 
- `source/PSMarkdig/classes/MarkdigDocument.psm1`. 
- `public/Parser/Import-Markdown.ps1`, `Get-MarkdigExtension.ps1`, `Get-MarkdigAttribute.ps1`. 
- `public/Element/...` (`Select-MarkdigDescendant`,`Get-MarkdigType`,`Heading/*`,`FencedCodeBlock/*`,
  `YamlFrontMatter/*`). `public/Output/Write-MarkdownElement.ps1`. 
- `private/Parser/ConvertTo-MarkdigObject.ps1`,`Pipeline/*`,`Context/*`,`Show-MarkdigAst.ps1`. 
- `private/Import-DependentLibrary.ps1`,`Text/*`,`Completers/*`. `private/Text/Convert-LineEndings.ps1`. 
- `.build.ps1`,`PSScriptAnalyzerSettings.psd1`,`runTests.ps1`,`debugHarness.ps1`. 
- `tests/PSMarkdig/...`. 
- `source/PSMarkdig/bin/markdig/{1.1.2,1.6.0}/lib/net10.0/Markdig.dll`; `out/markdig.1.6.0.nupkg`.

---

## 14. Caveats / honesty notes

- **[verified]** = reproduced on PS 7.6.10/.NET10 this session; **[roadmap]** = already in
  `docs/ROADMAP.md`; **[new]** = my addition. Others marked inferred.
- Roadmap line numbers approximate. `docs/ROADMAP.md` dated 2026‑10‑07; tree has since changed
  (e.g. Markdig **1.6.0** added + `suffix` flipped, `Source module template 0.7.3`, `Yayaml`, etc.);
  **re-verify against Markdig 1.6.0 when implementing.**
- No network guarantee inside build; `dotnet` absent here; `websearch` used read-only for Markdig version.
- `git` working tree has pre-existing uncommitted changes; preserve user work.
- Several roadmap items are judgment calls (naming, export surface, link-refs, etc.); my §7 answers the
  user's six; remaining minor choices flagged.
