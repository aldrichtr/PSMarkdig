---
title: Project structure
---

## Project structure

The root of the project is synonymous with the git repository root. Configuration files for developer tools,
and project documentation (readme, license, agent instructions, etc.) are stored in the project root, along
with several directories that isolate project items:

```text
+---docs
+---out
+---source
+---stage
+---tests
```

### Documentation Directory (docs/)

Additional project documentation and the markdown source files that are used by
[platyPS](https://github.com/PowerShell/platyPS) to create updateable help.

```text
\---docs
    +---adr        Architecture Decision Records (durable, Michael-Nygard format, superseded not edited)
    +---Agents     Agent-facing reference docs (this file and similar)
    +---history    Dated, append-only notes: research spikes, corrections, session handoffs
    +---PSMarkdig  platyPS-generated help markdown (built; command docs + module page)
    +---ROADMAP.md Living task list (`Topic`/`Group` checkboxes); single source for "what's next"
```

`docs/ROADMAP.md` stays a short checklist + current-state summary; dated investigative narrative belongs in
`docs/history/` (linked, not pasted inline) and durable decisions in `docs/adr/`. See
[docs/history/README.md](../history/README.md) and [docs/adr/README.md](../adr/README.md).

### Output Directory (out/)

Artifacts from tools and processes write to this directory including logs, nuget packages, etc.

### Source Directory (source/)

The code that makes up the module are stored in `source/PSMarkdig` and are divided into folders based on the
type of functionality (this follows the community best practices, and the ModuleBuilder recommendations):

```text
\---source/PSMarkdig
    +---bin
    +---classes
    +---enum
    +---private
    +---public
    +---build.psd1
    +---Configuration.psd1
    +---PSMarkdig.psd1
    +---PSMarkdig.psm1
    +---suffix.ps1
```

| Directory | Purpose                                                  |
| :-------: | :------------------------------------------------------- |
|    bin    | Executables & Libraries                                  |
|  classes  | Define PowerShell classes                                |
|   enum    | Define enum types                                        |
|  private  | Define functions that are not exported in release builds |
|  public   | Define functions that are exported                       |

|        File        | Purpose                                               |
| :----------------: | :---------------------------------------------------- |
|     build.psd1     | Defines information used by ModuleBuilder             |
| Configuration.psd1 | Defines configuration data used internally            |
|   PSMarkdig.psd1   | A conformant module manifest                          |
|   PSMarkdig.psm1   | A module file that loads all source files for testing |
|     suffix.ps1     | Executed at the end of loading the module             |

In the "*function*" directories, functions are organized in subfolders according to "*components*" that they
affect. This is only for organizing the files, so that the function directory is not one long list of files.
The "component" folders do not translate to the built module.

Each file represents one function, and is named after it: `<Verb>-Markdown<MarkdigObjectName>.ps1`, matching
the function name inside. Classes and enums are stored in module/class files; classes use `.ps1` so
**ModuleBuilder** merges them into the built module (a `.psm1` class file is *not* merged) - e.g.
`classes/MarkdigDocument.ps1`. The source loader registers them as type accelerators; everything else is
PowerShell script (.ps1). The manifest and module in the source directory is referred to as "the source
module", for example "Importing the source module". See [Conventions](../../AGENTS.md#conventions) in
`AGENTS.md`.

### Staging Directory (stage/)

ModuleBuilder writes the "built" module and supporting files to this directory

### Testing Directory (tests/)

[Pester](https://github.com/Pester/Pester) test files are stored here.
