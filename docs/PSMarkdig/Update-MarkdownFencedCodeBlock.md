---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: Update-MarkdownFencedCodeBlock
---

# Update-MarkdownFencedCodeBlock

## SYNOPSIS

Modify an existing fenced code block's code content and/or language.

## SYNTAX

### __AllParameterSets

```
Update-MarkdownFencedCodeBlock [-FencedCodeBlock] <FencedCodeBlock> -Document <MarkdigDocument>
 [-Code <string>] [-Language <string>] [-PassThru] [-WhatIf] [-Confirm]
```

## ALIASES

None

## DESCRIPTION

Changes the code content and/or info string (language) of an existing
FencedCodeBlock in the AST, leaving anything not specified untouched.
Accepts a FencedCodeBlock from the pipeline (e.g., from
Select-MarkdownFencedCodeBlock) and a reference to the parent MarkdigDocument.

Internally the new code/language is parsed as a small fenced code block using
the document's own pipeline/context, and the resulting Info, UnescapedInfo, and
Lines are copied onto the existing block so the RoundtripRenderer produces
well-formed output.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1 | Update-MarkdownFencedCodeBlock -Code 'print(2)' -Document $doc
# Change the code content of the first python fenced code block

### EXAMPLE 2

$doc | Select-MarkdownFencedCodeBlock -Language python | Update-MarkdownFencedCodeBlock -Language python3 -Document $doc
# Re-tag all python fenced code blocks as python3

## PARAMETERS

### -Code

New code content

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

The MarkdigDocument that contains this fenced code block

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

The FencedCodeBlock to modify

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

### -Language

New info string (typically the language name)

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

### -PassThru

Pass through the FencedCodeBlock on the pipeline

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

