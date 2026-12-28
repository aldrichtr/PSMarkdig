
using namespace System
using namespace System.Collections
using namespace System.Text
using namespace Markdig
function New-MarkdigPipeline {
  <#
  .SYNOPSIS
    Create a parser pipeline for Markdig
  #>
  [CmdletBinding()]
  param(
    # Provide a custom list of extensions
    [Parameter()]
    [string[]]$Extensions,

    # Ignore trivia (whitespace, extra heading characters, unescaped strings, etc)
    [Parameter(
    )]
    [switch]$IgnoreTrivia,

    # Enable debug logging in the Markdown parser
    [Parameter(
      ParameterSetName = 'debuglog'
    )]
    [switch]$DebugParser,

    # If DebugParser is given but no LogPath, then use [System.Console]::Out as the TextWriter
    # Path to the debug log for the parser (if enabled)
    [Parameter(
      ParameterSetName = 'debuglog'
    )]
    [string]$LogPath
  )
  begin {}
  process {
    # SECTION Create the pipeline builder
    $options = @{
      TrackTrivia           = (-not $IgnoreTrivia)
      PreciseSourceLocation = $true
    }
    $builder = New-MarkdigPipelineBuilder @options
    Remove-Variable options
    # !SECTION

    # SECTION Parser debugging output

    if ($DebugParser) {
      Write-Debug 'Markdown parser debug enabled'
      if ($PSBoundParameters.ContainsKey('LogPath')) {
        Write-Debug "- Writing to $LogPath"
        [TextWriter]$Script:ParserDebugWriter = [File]::CreateText( $LogPath )
        $builder.DebugLog = $ParserDebugWriter
      } else {
        Write-Debug '- Writing to Console'
        $builder.DebugLog = [Console]::Out
      }
    }
    # !SECTION

    # SECTION Setup extensions

    <# NOTE
       # Extension Names
       The extension system is very robust and configurable, but there are two problems we need to deal
       with:
       1.  If what we want is to enable *all* extensions, and thus be able to parse the *most* amount of
           markdown elements, that is not easy to do programmatically.  It is trivial to get a list of
            extensions, see [[Get-MarkdigExtension]], but some of the extensions are "grouping" extensions,
            like the `AdvancedExtensions` which represents about half of the most used (but critically, not
            the YAML front matter ext), or the `SelfPipeline` which ignores all other extensions and builds
            the list from special comments in the document.
            Unfortunately, there is currently no property or method on the extensions that can help with
            identifying which are groups.
        2.  There are *short-codes* for the extensions [^1], which is what gets passed (as a '+' separated
            string) but these names are also not part of the extension object, you just have to *know them*
        That said, I'm making an assumption that by default, we would want all of the extensions that
        actually contribute additional parsing "turned on".  So I'm going to need to hard code those names
        here for the time being until markdig adds some properties or methods to get the list
        programmatically

        [^1] https://github.com/xoofx/markdig/blob/master/src/Markdig/MarkdownExtensions.cs#L548
     #>
    # LINK Get-MarkdigExtension.ps1
    $allExtensions = Get-MarkdigExtension


    if (-not ($PSBoundParameters.ContainsKey('Extensions'))) {
      <# This is my opinionated list of "All" extensions #>
      $wanted = @(
        <# -- Not used
            'Advanced', -- Group of extensions listed individually below
            'SoftlineBreak', -- Non-obvious change to output so it should be explicitly added
            'SelfPipeline',  -- alternate method of adding extensions
            'JiraLinks',  -- Needs a jira url, so it should be configured and added explicitly
            'ReferralLinks', -- Adds rel attributes, should be explicitly added
            'PragmaLines', -- Non-obvious change to code blocks
            'NonAsciiNoEscape', -- Only useful for specific browser rendering
          -- #>
        <# -- Advanced -- #>
        'AlertBlocks', 'Abbreviations', 'AutoIdentifiers', 'Citations', 'CustomContainers',
        'DefinitionLists', 'EmphasisExtras', 'Figures', 'Footers', 'FootNotes', 'GridTables',
        'Mathematics', 'MediaLinks', 'PipeTables', 'ListExtras', 'TaskLists', 'Diagrams',
        'AutoLinks',
        <# -- Additional --
            'EmojiAndSmiley' is intentionally not listed here. Its shortcode ('emojis') maps to
            UseEmojiAndSmiley() with ASCII-smiley/arrow substitution *enabled*, which rewrites
            literal text sequences such as '->', '=>', '<=', '<=>' into Unicode arrow glyphs - a
            surprising, lossy transform for a markdown-*editing* library, and it corrupts
            round-trip output. Named emoji shortcodes (':smile:') are still enabled by default,
            just not ASCII smileys/arrows; see the UseEmojiAndSmiley($false) call below. #>
        'SmartyPants', 'Bootstrap', 'YamlFrontMatter',
        <# -- Required Last -- #>
        'GenericAttributes'
      )

      $extList = [ArrayList]::new()

      foreach ($w in $wanted) {
        $ext = $allExtensions | Where-Object Name -Like $w
        if ($null -ne $ext) {
          if ([string]::IsNullOrEmpty($ext.ShortCode)) {
            Write-Warning "$($ext.Name) Extension has no shortcode. It was not added to the parser"
          } else {
            $null = $extList.Add($ext.ShortCode)
          }
        } else {
          Write-Warning "Wanted extension '$w' not found. It was not added to the parser"
        }
      }
    } else {
      # -Extensions: string[] of Markdig shortcodes; '+'-joined allowed; no PSTypeName requirement.
      $extList = $Extensions
    }

    # Build a '+'-separated shortcode list for [Markdig.MarkdownExtensions]::Configure
    $mdExt = [StringBuilder]::new()
    foreach ($e in $extList) {
      foreach ($code in ("$e" -split '\+')) {
        $code = $code.Trim()
        if (-not [string]::IsNullOrEmpty($code)) {
          if ($mdExt.Length -gt 0) { $null = $mdExt.Append('+') }
          $null = $mdExt.Append($code)
          Write-Debug "Adding Extension $code"
        }
      }
    }
    # -- Add the extensions to the builder
    $builder = [MarkdownExtensions]::Configure($builder, $mdExt.ToString())

    if (-not ($PSBoundParameters.ContainsKey('Extensions'))) {
      <# NOTE The 'emojis' shortcode (used by -Extensions) maps to UseEmojiAndSmiley() with ASCII
         smileys/arrows enabled; there is no shortcode for the smiley-disabled overload. So for our
         default/opinionated pipeline, add it directly with smileys off instead of through the
         shortcode string - see the note next to $wanted above. #>
      $builder = [MarkdownExtensions]::UseEmojiAndSmiley($builder, $false)
    }
    # !SECTION

    # SECTION Build the pipeline
    Write-Debug 'Parser configured'
    Write-Debug ('-' * 40)
    $extensions = $builder.Extensions
    | ForEach-Object {
      $_.GetType()
      | Select-Object -ExpandProperty Name
    }
    Write-Debug ('- {0,-28} => {1}' -f 'Extensions', (($extensions -replace 'Extension$', '') -join ', '))
    Write-Debug ('- {0,-28} => {1}' -f 'Precise Source Location', $builder.PreciseSourceLocation)
    Write-Debug ('- {0,-28} => {1}' -f 'Track trivia(whitespace)', $builder.TrackTrivia)
    Write-Debug ('- {0,-28} => {1}' -f 'Context properties', $context.Properties.Keys.Count)
    Write-Debug ('- {0,-28} => {1}' -f 'Debug Log', $builder.DebugLog)
    Write-Debug ('-' * 40)

    $Pipeline = $builder.Build()
    # !SECTION

    $Pipeline
  }
  end {}
}