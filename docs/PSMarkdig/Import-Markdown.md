---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Import-Markdown
---

# Import-Markdown

## SYNOPSIS

Parse markdown from the pipeline or a file into a [MarkdigDocument] wrapper.

## SYNTAX

### AsText (Default)

```
Import-Markdown [-Content <string[]>] [-Extensions <string[]>] [-IgnoreTrivia] [-DebugParser]
 [-LogPath <string>]
```

### AsPath

```
Import-Markdown [-Path <string[]>] [-Extensions <string[]>] [-IgnoreTrivia] [-DebugParser]
 [-LogPath <string>]
```

## ALIASES

None

## DESCRIPTION

Accepts markdown content as text or a file path, parses it using the Markdig library,
and returns a [MarkdigDocument] object that carries the AST, pipeline, context, source
path, and encoding together.
(Line endings are tracked by Markdig; see Get-MarkdownLineEnding.)

## EXAMPLES

### EXAMPLE 1

$doc = Import-Markdown ./README.md
$doc | Select-MarkdownYamlFrontMatterBlock

### EXAMPLE 2

$doc = Get-ChildItem "Changelog.md" | Import-Markdown

### EXAMPLE 3

$doc = Get-Content "Changelog.md" | Import-Markdown

### EXAMPLE 4

$doc = Import-Markdown -Path "./notes.md" -Extensions 'pipetables','yaml'

## PARAMETERS

### -Content

Content to be converted

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsText
  Position: Named
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DebugParser

Enable debug logging in the Markdown parser

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Extensions

A list of Markdig Extensions to add to the pipeline
all Extensions are enabled by default

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IgnoreTrivia

Ignore trivia (whitespace, extra heading characters, unescaped strings, etc)

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -LogPath

Path to the debug log for the parser (if enabled)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Path

A markdown file to be converted

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- PSPath
ParameterSets:
- Name: AsPath
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### - [System.String[]]

{{ Fill in the Description }}

### System.String[]

{{ Fill in the Description }}

## OUTPUTS

## NOTES

The wrapper prevents PowerShell's pipeline unrolling of the underlying MarkdownDocument
(which implements IEnumerable), so you can pipe naturally:


## RELATED LINKS

- [ConvertTo-MarkdigObject
Show-MarkdigAst]()
