---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: Remove-MarkdownFencedCodeBlock
---

# Remove-MarkdownFencedCodeBlock

## SYNOPSIS

Remove a fenced code block from the document AST.

## SYNTAX

### __AllParameterSets

```
Remove-MarkdownFencedCodeBlock [-FencedCodeBlock] <FencedCodeBlock> -Document <MarkdigDocument>
 [-WhatIf] [-Confirm]
```

## ALIASES

None

## DESCRIPTION

Removes the specified FencedCodeBlock from its parent container using Markdig's
built-in Remove() helper, which handles parent/child ownership correctly.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownFencedCodeBlock -Language python | Remove-MarkdownFencedCodeBlock -Document $doc
# Remove all python fenced code blocks from the document

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -Document

The MarkdigDocument that contains this fenced code block (needed to mark dirty)

```yaml
Type: MarkdigDocument
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FencedCodeBlock

The FencedCodeBlock to remove

```yaml
Type: Markdig.Syntax.FencedCodeBlock
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### Markdig.Syntax.FencedCodeBlock

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}

