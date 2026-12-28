# Fix: `Write-MarkdownElement` dropped SmartyPants text; default pipeline mangled ASCII arrows/smileys

Two related round-trip bugs found and fixed on `fix/writer-roundtrip`.

## SmartyPants vanished on round-trip

Markdig's `SmartyPants` extension (in `New-MarkdigPipeline`'s opinionated "all extensions on" default list)
replaces typographic sequences - `--`, `---`, `...`, `'`, `"`, `<<`, `>>` - with a `SmartyPant` inline.
Markdig's `RoundtripRenderer` (`Markdig.Renderers.Roundtrip.RoundtripRenderer`) registers no
`ObjectRenderer` for `SmartyPant` at all - only `HtmlSmartyPantRenderer` exists, for HTML output. Without a
registered renderer, `RendererBase.Write`'s fallback for a `LeafInline` with no children writes nothing: the
original characters simply vanish. Confirmed before the fix:

- `"A -- B"` round-tripped to `"A  B"`
- `"Wait..."` round-tripped to `"Wait"`
- a pipe-table header separator `"| --- | --- |"` round-tripped to `"|  |  |"`

Markdig's own `Roundtrip.md` documents this as a known, unaddressed gap ("Extensions are currently not
supported" for roundtrip); `xoofx/markdig#155` (the GFM roundtrip tracking issue) still lists SmartyPants as
unchecked.

**Fix:** `source/PSMarkdig/classes/MarkdigSmartyPantRoundtripRenderer.ps1`, a
`RoundtripObjectRenderer[SmartyPant]` that reconstructs the original text from `SmartyPant.Type`
(`SmartyPantType` enum) + `.OpeningCharacter` - which carry enough information to do this losslessly, unlike
`SmartyPant.ToString()` (used only for the HTML-entity fallback, and lossy: it returns the same `"--"` for
both `Dash2` and `Dash3`, and `"."` for `Ellipsis`). Registered ahead of the default renderers in
`Write-MarkdownElement`, the same pattern used for `MarkdigTableRoundtripRenderer` (Table has the same kind
of Markdig-ships-none gap).

This also fixes the GFM pipe-table header separator, which parses through `SmartyPants`' `Dash3` type.

## Default pipeline rewrote ASCII arrows/smileys to Unicode glyphs

Separately: `New-MarkdigPipeline`'s default extension list previously included `EmojiAndSmiley` via its
`'emojis'` shortcode. That shortcode maps to `[MarkdownExtensions]::UseEmojiAndSmiley($builder, $true)` -
ASCII-smiley/arrow substitution *enabled* - which rewrites literal sequences like `->`, `=>`, `<=`, `:)`
into Unicode glyphs during parsing. That's a surprising, lossy transform for a markdown-*editing* library
(not just corrupting round-trip output, corrupting the parsed AST itself), confirmed via
`[Markdig.Markdown]::ToHtml('A -> B :) C', ...)`: with smileys on, output was `A  B ?? C`; with smileys off,
`A -&gt; B :) C`.

There is no shortcode for the smiley-disabled overload, so **removing** `'EmojiAndSmiley'` from the
`$wanted` shortcode list (as the previous code did) only avoided the glyph rewrite by disabling named emoji
shortcodes too (`:smile:`). **Fix:** keep `EmojiAndSmiley` out of the shortcode list, but after building the
extensions from `$wanted`, call `[MarkdownExtensions]::UseEmojiAndSmiley($builder, $false)` directly
whenever `-Extensions` wasn't explicitly passed (i.e., only for the default/opinionated pipeline) - this
keeps named emoji shortcodes enabled while leaving ASCII smileys/arrows untouched.

Note for future `Measure-*`/test code: `EmojiExtension`/`EmojiAndSmileyExtension` instances don't expose the
smiley-enabled flag as a readable property (`Get-Member` shows only `EmojiMapping`), so this can't be
asserted directly on the built pipeline's extension object - it has to be verified behaviorally, by parsing
a string containing `->`/`:)` and checking the output wasn't rewritten.

## Tests

Added to `tests/PSMarkdig/Output/Write-MarkdownElement.Tests.ps1` (SmartyPants: dash2, dash3, ellipsis,
quotes, pipe-table separator; EmojiAndSmiley: ASCII arrow and smiley preserved) and
`tests/PSMarkdig/Parser/Pipeline/New-MarkdigPipeline.Tests.ps1` (default pipeline includes `EmojiExtension`;
behaviorally confirms ASCII arrows aren't rewritten). Full suite: 736 passed / 0 failed.

See `source/PSMarkdig/classes/MarkdigSmartyPantRoundtripRenderer.ps1`,
`source/PSMarkdig/private/Parser/Pipeline/New-MarkdigPipeline.ps1`,
`source/PSMarkdig/public/Output/Write-MarkdownElement.ps1`.
