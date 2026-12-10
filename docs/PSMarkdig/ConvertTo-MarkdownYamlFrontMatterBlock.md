---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-10-2026
PlatyPS schema version: 2024-05-01
title: ConvertTo-MarkdownYamlFrontMatterBlock
---

# ConvertTo-MarkdownYamlFrontMatterBlock

## SYNOPSIS

Convert a PowerShell object into a YAML front matter block

## SYNTAX

### __AllParameterSets

```
ConvertTo-MarkdownYamlFrontMatterBlock [-InputObject] <Object> [-Document <MarkdigDocument>]
```

## ALIASES

None

## DESCRIPTION

Serializes the given object (hashtable or PSObject) to YAML and parses it back into a
detached Markdig.Extensions.Yaml.YamlFrontMatterBlock.
The returned block is not attached
to any document - use Add-MarkdownYamlFrontMatterBlock to insert it into one, or splice it
into an AST directly.

## EXAMPLES

### EXAMPLE 1

$block = @{ title = 'New Document' } | ConvertTo-MarkdownYamlFrontMatterBlock

## PARAMETERS

### -Document

An existing MarkdigDocument to use for the pipeline, context, and line ending.
When omitted, a default pipeline and LF line ending are used.

```yaml
Type: MarkdigDocument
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

### -InputObject

The object to convert into front matter (hashtable or PSObject)

```yaml
Type: System.Object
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Object

{{ Fill in the Description }}

## OUTPUTS

### Markdig.Extensions.Yaml.YamlFrontMatterBlock

{{ Fill in the Description }}

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}

