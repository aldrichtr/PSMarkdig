
using namespace System.Text
using namespace Markdig
using namespace Markdig.Syntax
using namespace Markdig.Helpers
using namespace Markdig.Parsers

class MarkdigDocument {
  <#
  .SYNOPSIS
    Wrapper for Markdig.Syntax.MarkdownDocument that prevents pipeline unrolling
    and carries parse context alongside the AST.
  .DESCRIPTION
    MarkdownDocument implements IEnumerable, which causes PowerShell to unroll it
    on the pipeline. This class wraps the document and its associated parsing context
    so it can be piped naturally between PSMarkdig functions.

    Deliberately minimal. Line endings, extensions, trivia, spans live in Markdig
    (`Block.NewLine`, `Pipeline.Extensions`, `TrackTrivia`, `Span`, ...); dirty
    tracking and metadata are not carried. See Get-MarkdownLineEnding.
  .PARAMETER Document
    The parsed Abstract Syntax Tree
  .PARAMETER Pipeline
    The pipeline that produced this document (needed for roundtrip rendering and re-parsing;
    exposes `Pipeline.Extensions`, `TrackTrivia`, `PreciseSourceLocation`, ...)
  .PARAMETER Context
    The parser context (holds extension state, properties, etc.)
  .PARAMETER Path
    Source file path ($null when parsed from a string)
  .PARAMETER Encoding
    Original file encoding (`[System.Text.Encoding]`, incl. BOM; for faithful write-back)
  #>

  [MarkdownDocument]$Ast
  [MarkdownPipeline]$Pipeline
  [MarkdownParserContext]$Context
  [string]$Path
  [Encoding]$Encoding = [Encoding]::UTF8

  # SECTION Constructors

  MarkdigDocument([MarkdownDocument]$ast, [MarkdownPipeline]$pipeline) {
    $this.Ast = $ast
    $this.Pipeline = $pipeline
    $this.Context = [MarkdownParserContext]::new()
  }

  MarkdigDocument([MarkdownDocument]$ast,
                  [MarkdownPipeline]$pipeline,
                  [MarkdownParserContext]$context) {
    $this.Ast = $ast
    $this.Pipeline = $pipeline
    $this.Context = $context
  }
  # !SECTION

  # SECTION Methods

  [string] ToString() {
    $blocks = $this.Ast.Count
    $ext = $this.Pipeline.Extensions.Count
    $src = if ($this.Path) { $this.Path | Split-Path -Leaf } else { '<string>' }
    return "MarkdownDocument [$src] ($blocks blocks, $ext extensions)"
  }
  # !SECTION
}
