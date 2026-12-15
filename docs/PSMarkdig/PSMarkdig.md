---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: df99648d-8550-4f30-af46-4d874f6b1622
Module Name: PSMarkdig
ms.date: 12-15-2026
PlatyPS schema version: 2024-05-01
title: PSMarkdig Module
---

# PSMarkdig Module

## Description

Manage markdown content using the Markdig library. Provides pipeline-safe wrappers around MarkdownDocument for reading, manipulating, and writing Markdown.

## PSMarkdig

### [Add-MarkdownFencedCodeBlock](Add-MarkdownFencedCodeBlock.md)

Add a new fenced code block to a parsed markdown document.

### [Add-MarkdownHeadingBlock](Add-MarkdownHeadingBlock.md)

Add a new heading to a parsed markdown document.

### [Add-MarkdownListBlock](Add-MarkdownListBlock.md)

Insert a new list into a markdown document.

### [Add-MarkdownListItemBlock](Add-MarkdownListItemBlock.md)

Add a new item to an existing list.

### [Add-MarkdownParagraphBlock](Add-MarkdownParagraphBlock.md)

Add a new paragraph to a parsed markdown document.

### [Add-MarkdownTableBlock](Add-MarkdownTableBlock.md)

Insert a new table into a markdown document.

### [Add-MarkdownTableCellBlock](Add-MarkdownTableCellBlock.md)

Add a new cell to an existing table row.

### [Add-MarkdownTableRowBlock](Add-MarkdownTableRowBlock.md)

Add a new row to an existing table.

### [Add-MarkdownYamlFrontMatterBlock](Add-MarkdownYamlFrontMatterBlock.md)

Insert a new YAML front matter block into a document that doesn't have one

### [ConvertFrom-MarkdownFencedCodeBlock](ConvertFrom-MarkdownFencedCodeBlock.md)

Convert a fenced code block into its code content.

### [ConvertFrom-MarkdownHeadingBlock](ConvertFrom-MarkdownHeadingBlock.md)

Convert a heading block's inline content into plain text.

### [ConvertFrom-MarkdownListBlock](ConvertFrom-MarkdownListBlock.md)

Convert a list block into plain data describing its style and items.

### [ConvertFrom-MarkdownListItemBlock](ConvertFrom-MarkdownListItemBlock.md)

Convert a list item block's inline content into plain text.

### [ConvertFrom-MarkdownParagraphBlock](ConvertFrom-MarkdownParagraphBlock.md)

Convert a paragraph block's inline content into plain text.

### [ConvertFrom-MarkdownTableBlock](ConvertFrom-MarkdownTableBlock.md)

Convert a table block into plain data describing its headers, rows, and alignment.

### [ConvertFrom-MarkdownTableCellBlock](ConvertFrom-MarkdownTableCellBlock.md)

Convert a table cell into plain text (and its position/span metadata).

### [ConvertFrom-MarkdownTableRowBlock](ConvertFrom-MarkdownTableRowBlock.md)

Convert a table row into plain data describing its cell text.

### [ConvertFrom-MarkdownYamlFrontMatterBlock](ConvertFrom-MarkdownYamlFrontMatterBlock.md)

Convert a front matter block into an object

### [ConvertTo-MarkdownFencedCodeBlock](ConvertTo-MarkdownFencedCodeBlock.md)

Convert code text into a detached fenced code block.

### [ConvertTo-MarkdownHeadingBlock](ConvertTo-MarkdownHeadingBlock.md)

Convert text into a detached heading block.

### [ConvertTo-MarkdownListBlock](ConvertTo-MarkdownListBlock.md)

Convert item text into a detached list block.

### [ConvertTo-MarkdownListItemBlock](ConvertTo-MarkdownListItemBlock.md)

Convert text into a detached list item block.

### [ConvertTo-MarkdownParagraphBlock](ConvertTo-MarkdownParagraphBlock.md)

Convert text into a detached paragraph block.

### [ConvertTo-MarkdownTableBlock](ConvertTo-MarkdownTableBlock.md)

Convert header/row text into a detached table block.

### [ConvertTo-MarkdownTableCellBlock](ConvertTo-MarkdownTableCellBlock.md)

Convert text into a detached table cell block.

### [ConvertTo-MarkdownTableRowBlock](ConvertTo-MarkdownTableRowBlock.md)

Convert cell text into a detached table row block.

### [ConvertTo-MarkdownYamlFrontMatterBlock](ConvertTo-MarkdownYamlFrontMatterBlock.md)

Convert a PowerShell object into a YAML front matter block

### [Export-Markdown](Export-Markdown.md)

Write a [MarkdigDocument] back to a Markdown file (write-back / round trip).

### [Import-Markdown](Import-Markdown.md)

Parse markdown from the pipeline or a file into a [MarkdigDocument] wrapper.

### [Remove-MarkdownFencedCodeBlock](Remove-MarkdownFencedCodeBlock.md)

Remove a fenced code block from the document AST.

### [Remove-MarkdownHeadingBlock](Remove-MarkdownHeadingBlock.md)

Remove a heading from the document AST.

### [Remove-MarkdownListBlock](Remove-MarkdownListBlock.md)

Remove a list from the document AST.

### [Remove-MarkdownListItemBlock](Remove-MarkdownListItemBlock.md)

Remove a list item from the document AST.

### [Remove-MarkdownParagraphBlock](Remove-MarkdownParagraphBlock.md)

Remove a paragraph from the document AST.

### [Remove-MarkdownTableBlock](Remove-MarkdownTableBlock.md)

Remove a table from the document AST.

### [Remove-MarkdownTableCellBlock](Remove-MarkdownTableCellBlock.md)

Remove a cell from the row it belongs to.

### [Remove-MarkdownTableRowBlock](Remove-MarkdownTableRowBlock.md)

Remove a row from the table it belongs to.

### [Remove-MarkdownYamlFrontMatterBlock](Remove-MarkdownYamlFrontMatterBlock.md)

Delete the YAML frontmatter block from the document

### [Select-MarkdownFencedCodeBlock](Select-MarkdownFencedCodeBlock.md)

Get fenced code blocks from a parsed markdown document.

### [Select-MarkdownHeadingBlock](Select-MarkdownHeadingBlock.md)

Get heading blocks from a parsed markdown document.

### [Select-MarkdownListBlock](Select-MarkdownListBlock.md)

Return the list block(s) in a parsed markdown document.

### [Select-MarkdownListItemBlock](Select-MarkdownListItemBlock.md)

Get list item blocks from a parsed markdown document.

### [Select-MarkdownParagraphBlock](Select-MarkdownParagraphBlock.md)

Get paragraph blocks from a parsed markdown document.

### [Select-MarkdownTableBlock](Select-MarkdownTableBlock.md)

Return the table block(s) in a parsed markdown document.

### [Select-MarkdownTableCellBlock](Select-MarkdownTableCellBlock.md)

Get table cell blocks from a parsed markdown document.

### [Select-MarkdownTableRowBlock](Select-MarkdownTableRowBlock.md)

Get table row blocks from a parsed markdown document.

### [Select-MarkdownYamlFrontMatterBlock](Select-MarkdownYamlFrontMatterBlock.md)

Return an object representing the Yaml Frontmatter of the given markdown document

### [Set-MarkdownFencedCodeBlock](Set-MarkdownFencedCodeBlock.md)

Overwrite an existing fenced code block's code content and language.

### [Set-MarkdownHeadingBlock](Set-MarkdownHeadingBlock.md)

Overwrite an existing heading's level and text.

### [Set-MarkdownListBlock](Set-MarkdownListBlock.md)

Overwrite an existing list's items and style.

### [Set-MarkdownListItemBlock](Set-MarkdownListItemBlock.md)

Overwrite an existing list item's text and task-list state.

### [Set-MarkdownParagraphBlock](Set-MarkdownParagraphBlock.md)

Overwrite an existing paragraph's text.

### [Set-MarkdownTableBlock](Set-MarkdownTableBlock.md)

Overwrite an existing table's rows and column alignment.

### [Set-MarkdownTableCellBlock](Set-MarkdownTableCellBlock.md)

Overwrite an existing table cell's text, and optionally its span.

### [Set-MarkdownTableRowBlock](Set-MarkdownTableRowBlock.md)

Overwrite an existing table row's cells wholesale.

### [Set-MarkdownYamlFrontMatterBlock](Set-MarkdownYamlFrontMatterBlock.md)

Replace the YAML Frontmatter with the given object

### [Update-MarkdownFencedCodeBlock](Update-MarkdownFencedCodeBlock.md)

Modify an existing fenced code block's code content and/or language.

### [Update-MarkdownHeadingBlock](Update-MarkdownHeadingBlock.md)

Modify an existing heading's level or text.

### [Update-MarkdownListBlock](Update-MarkdownListBlock.md)

Modify an existing list's style in place.

### [Update-MarkdownListItemBlock](Update-MarkdownListItemBlock.md)

Modify an existing list item's text or task-list checked state.

### [Update-MarkdownParagraphBlock](Update-MarkdownParagraphBlock.md)

Modify an existing paragraph's text.

### [Update-MarkdownTableBlock](Update-MarkdownTableBlock.md)

Modify an existing table's column alignment in place.

### [Update-MarkdownTableCellBlock](Update-MarkdownTableCellBlock.md)

Modify an existing table cell's text in place.

### [Update-MarkdownTableRowBlock](Update-MarkdownTableRowBlock.md)

Modify one or more cells' text (and/or header state) of an existing table row.

### [Update-MarkdownYamlFrontMatterBlock](Update-MarkdownYamlFrontMatterBlock.md)

Update the values in the markdown frontmatter

### [Write-MarkdownElement](Write-MarkdownElement.md)

Render a Markdown element back to text using the Markdig roundtrip renderer.

