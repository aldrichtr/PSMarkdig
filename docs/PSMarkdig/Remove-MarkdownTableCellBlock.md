---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: Remove-MarkdownTableCellBlock
---

# Remove-MarkdownTableCellBlock

## SYNOPSIS

Remove a cell from the row it belongs to.

## SYNTAX

### __AllParameterSets

```
Remove-MarkdownTableCellBlock [-Cell] <MarkdigElement> [-WhatIf] [-Confirm]
```

## ALIASES

Remove-MarkdownTableCell

## DESCRIPTION

Removes the specified TableCell from its owning TableRow using Markdig's
built-in Remove() helper, which handles parent/child ownership correctly.
Accepts the cell wrapped in a [MarkdigElement] (see ADR-0015), e.g.
from
Select-MarkdownTableCellBlock - this makes piping a captured variable safe,
unlike piping a raw TableCell (which is itself IEnumerable and would unroll at
the pipe operator before this function ever saw it).

Removing a cell makes its row narrower than other rows in the table; this
function does not rebalance column counts or ColumnDefinitions.

## EXAMPLES

### EXAMPLE 1

$doc | Select-MarkdownTableCellBlock -ColumnIndex 2 | Remove-MarkdownTableCellBlock
# Remove the third cell from every row in the document

## PARAMETERS

### -Cell

The TableCell to remove, wrapped in a MarkdigElement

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

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}

