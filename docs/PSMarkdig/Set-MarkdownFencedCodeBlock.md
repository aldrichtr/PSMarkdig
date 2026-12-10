---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Set-MarkdownFencedCodeBlock
---

# Set-MarkdownFencedCodeBlock

## SYNOPSIS

Overwrite an existing fenced code block's code content and language.

## SYNTAX

### __AllParameterSets

```
Set-MarkdownFencedCodeBlock [-FencedCodeBlock] <FencedCodeBlock> -Document <MarkdigDocument>
 -Code <string> -Language <string> [-PassThru] [-WhatIf] [-Confirm]
```

## ALIASES

None

## DESCRIPTION

Replaces both the code content and the language (info string) of an
existing FencedCodeBlock in the AST wholesale.
Unlike
Update-MarkdownFencedCodeBlock (which changes only the parameters given
and leaves the rest untouched), both -Code and -Language are required
here, matching Set-* overwrite semantics (see AGENTS.md).

Internally the new code/language is parsed as a small fenced code block
using the document's own pipeline/context, and the resulting Info,
UnescapedInfo, and Lines are copied onto the existing block so the
RoundtripRenderer produces well-formed output.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownFencedCodeBlock -Language python | Select-Object -First 1 | Set-MarkdownFencedCodeBlock -Code 'print(2)' -Language python3 -Document $doc
# Replace the first python fenced code block's code and language

## PARAMETERS

### -Code

The new code content

```yaml
Type: System.String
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

The FencedCodeBlock to overwrite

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

The new info string (typically the language name)

```yaml
Type: System.String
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

