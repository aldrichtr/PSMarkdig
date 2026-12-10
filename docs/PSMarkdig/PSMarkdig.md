---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: df99648d-8550-4f30-af46-4d874f6b1622
Module Name: PSMarkdig
ms.date: 12-09-2026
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

### [Add-MarkdownYamlFrontMatterBlock](Add-MarkdownYamlFrontMatterBlock.md)

Insert a new YAML front matter block into a document that doesn't have one

### [ConvertFrom-MarkdownFencedCodeBlock](ConvertFrom-MarkdownFencedCodeBlock.md)

Convert a fenced code block into its code content.

### [ConvertFrom-MarkdownHeadingBlock](ConvertFrom-MarkdownHeadingBlock.md)

Convert a heading block's inline content into plain text.

### [ConvertFrom-MarkdownYamlFrontMatterBlock](ConvertFrom-MarkdownYamlFrontMatterBlock.md)

Convert a front matter block into an object

### [ConvertTo-MarkdownFencedCodeBlock](ConvertTo-MarkdownFencedCodeBlock.md)

Convert code text into a detached fenced code block.

### [ConvertTo-MarkdownHeadingBlock](ConvertTo-MarkdownHeadingBlock.md)

Convert text into a detached heading block.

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

### [Remove-MarkdownYamlFrontMatterBlock](Remove-MarkdownYamlFrontMatterBlock.md)

Delete the YAML frontmatter block from the document

### [Select-MarkdownFencedCodeBlock](Select-MarkdownFencedCodeBlock.md)

Get fenced code blocks from a parsed markdown document.

### [Select-MarkdownHeadingBlock](Select-MarkdownHeadingBlock.md)

Get heading blocks from a parsed markdown document.

### [Select-MarkdownYamlFrontMatterBlock](Select-MarkdownYamlFrontMatterBlock.md)

Return an object representing the Yaml Frontmatter of the given markdown document

### [Set-MarkdownFencedCodeBlock](Set-MarkdownFencedCodeBlock.md)

Overwrite an existing fenced code block's code content and language.

### [Set-MarkdownHeadingBlock](Set-MarkdownHeadingBlock.md)

Overwrite an existing heading's level and text.

### [Set-MarkdownYamlFrontMatterBlock](Set-MarkdownYamlFrontMatterBlock.md)

Replace the YAML Frontmatter with the given object

### [Update-MarkdownFencedCodeBlock](Update-MarkdownFencedCodeBlock.md)

Modify an existing fenced code block's code content and/or language.

### [Update-MarkdownHeadingBlock](Update-MarkdownHeadingBlock.md)

Modify an existing heading's level or text.

### [Update-MarkdownYamlFrontMatterBlock](Update-MarkdownYamlFrontMatterBlock.md)

Update the values in the markdown frontmatter

### [Write-MarkdownElement](Write-MarkdownElement.md)

Render a Markdown element back to text using the Markdig roundtrip renderer.

