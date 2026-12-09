---
document type: cmdlet
external help file: PSMarkdig-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PSMarkdig
ms.date: 12-09-2026
PlatyPS schema version: 2024-05-01
title: ConvertFrom-MarkdownYamlFrontMatterBlock
---

# ConvertFrom-MarkdownYamlFrontMatterBlock

## SYNOPSIS

Convert a front matter block into an object

## SYNTAX

### AsDocument (Default)

```
ConvertFrom-MarkdownYamlFrontMatterBlock [-Document <MarkdigDocument>] [-AsHashtable] [-Ordered]
 [-Options <hashtable>]
```

### AsBlock

```
ConvertFrom-MarkdownYamlFrontMatterBlock [-Block <YamlFrontMatterBlock>] [-AsHashtable] [-Ordered]
 [-Options <hashtable>]
```

## ALIASES

None

## DESCRIPTION

Reads the YAML front matter from a [MarkdigDocument] (via -Document) or a raw
[YamlFrontMatterBlock] (via -Block) and parses it into a PowerShell object using
Yayaml's ConvertFrom-Yaml.
Returns a [PSCustomObject] by default; -AsHashtable or
-Ordered return a [hashtable]/[ordered] dictionary instead.

## EXAMPLES

### EXAMPLE 1

$fm = cat file.md | Import-Markdown | ConvertFrom-MarkdownYamlFrontMatterBlock

## PARAMETERS

### -AsHashtable

Optionally return a hashtable instead of an object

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

### -Block

The Markdig YamlFrontMatterBlock object

```yaml
Type: Markdig.Extensions.Yaml.YamlFrontMatterBlock
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsBlock
  Position: Named
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Document

The Document to get the frontmatter from

```yaml
Type: MarkdigDocument
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsDocument
  Position: Named
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Options

Options to be passed to the YAML parser (Yayaml ConvertFrom-Yaml):
- **Schema**: `$true`|`$false`|string (YAML schema)
- **NoEnumerate**: `$true`|`$false`
(Unknown keys are filtered; `Ordered` is a no-op - Yayaml always returns `[ordered]`.)

```yaml
Type: System.Collections.Hashtable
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

### -Ordered

Optionally return an Ordered Dictionary instead of an object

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

### MarkdigDocument

{{ Fill in the Description }}

### Markdig.Extensions.Yaml.YamlFrontMatterBlock

{{ Fill in the Description }}

## OUTPUTS

## NOTES

## RELATED LINKS

{{ Fill in the related links here }}

