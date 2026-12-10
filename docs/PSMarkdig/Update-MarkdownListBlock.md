---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: Update-MarkdownListBlock
---

# Update-MarkdownListBlock

## SYNOPSIS

Modify an existing list's style in place.

## SYNTAX

### __AllParameterSets

```
Update-MarkdownListBlock [-List] <MarkdigElement> [-Ordered] [-Unordered] [-BulletType <char>]
 [-StartNumber <int>] [-OrderedDelimiter <char>] [-Loose] [-Tight] [-PassThru] [-WhatIf] [-Confirm]
```

## ALIASES

None

## DESCRIPTION

Changes the style of an existing ListBlock in the AST - whether it is ordered or
unordered, its bullet/delimiter characters, its starting number, and whether it is
loose - leaving anything not specified untouched.
Accepts a ListBlock from the
pipeline (e.g., from Select-MarkdownListBlock).

Unlike Add-MarkdownListBlock/ConvertTo-MarkdownListBlock (which build a brand new list
by reparsing generated markdown source), this mutates the existing ListBlock and its
ListItemBlock children directly - renumbering ordered items and/or stamping each
item's SourceBullet (consumed verbatim by Markdig's RoundtripRenderer) so the
rendered output reflects the new style.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownListBlock | Update-MarkdownListBlock -Ordered -StartNumber 1
# Convert every list in the document to an ordered list starting at 1

### EXAMPLE 2

$doc | Select-MarkdownListBlock | Update-MarkdownListBlock -BulletType '*'
# Change every unordered list's bullet character to '*'

## PARAMETERS

### -BulletType

The bullet character for an unordered list, or the marker character for an
ordered list (Markdig stores both as BulletType; e.g.
'1' for ordered lists)

```yaml
Type: System.Char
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

### -List

The ListBlock to modify, wrapped in a MarkdigElement (see ADR-0015)

```yaml
Type: MarkdigElement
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

### -Loose

Make the list loose (blank line between items) or tight.
Only affects
ListBlock.IsLoose (consulted by HTML rendering); the roundtrip markdown renderer
is unaffected - see .NOTES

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

### -Ordered

Make the list ordered (numbered)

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

### -OrderedDelimiter

The delimiter following the number in an ordered list

```yaml
Type: System.Char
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

Pass through the ListBlock on the pipeline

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

### -StartNumber

The starting number for an ordered list; also renumbers each item in order

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Tight

{{ Fill Tight Description }}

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

### -Unordered

Make the list unordered (bulleted)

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

### MarkdigElement

{{ Fill in the Description }}

## OUTPUTS

### MarkdigElement

{{ Fill in the Description }}

## NOTES

-Loose/-Tight only set ListBlock.IsLoose; the Roundtrip renderer used by
Write-MarkdownElement derives spacing from the document's actual source lines, not
from IsLoose, so this does not change the rendered markdown.
It is provided because
IsLoose is otherwise consulted by Markdig's own HTML renderer.


## RELATED LINKS

{{ Fill in the related links here }}

