---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: Write-MarkdownElement
---

# Write-MarkdownElement

## SYNOPSIS

Render a Markdown element back to text using the Markdig roundtrip renderer.

## SYNTAX

### __AllParameterSets

```
Write-MarkdownElement [[-Element] <Object>] [-RenderLinkReferences]
```

## ALIASES

None

## DESCRIPTION

Accepts a [MarkdigDocument] wrapper, a raw [MarkdownObject], or individual AST elements
and renders them back to markdown text.
When a [MarkdigDocument] is provided, the pipeline
that produced it is available for renderer configuration.

(VT100/terminal output was removed; see docs/ROADMAP.md - a Markdig VT100/terminal-output
extension is planned instead.
Use PowerShell's `Show-Markdown` for console display.)

## EXAMPLES

## PARAMETERS

### -Element

{{ Fill Element Description }}

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -RenderLinkReferences

Output Link References at the end of the document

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Object

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}

