# 0010. ModuleBuilder; trunk-based PR-only merge-commit; Conventional Commits; SemVer from git tag; `RequiredModules`; `CopyPaths`; shipped-DLL fallback; `dotnet` optional locally

- Status: Accepted
- Date: 2026-12-06

## Context

Need reproducible build, packaging, versioning, CI. Mirror `../PowerGit`. 

## Decision

- **ModuleBuilder.** `source/PSMarkdig/build.psd1`, `.build.ps1`, `source/PSMarkdig/PSMarkdig.csproj`, `Directory.build.props`,
  `requirements.psd1`, `build.psd1`; `InvokeBuild`. `Package`/`generateBuildConfig`. **explicit public-only exports.** 
  `stage/`,`out/`,`obj`,`bin` ignored. 
- **`CopyPaths=@('bin')`.** + `bin/*.dll`; `RequiredAssemblies=@('bin/Markdig.dll')`; **shipped-DLL fallback**. 
  not `CopyPaths=@('bin/markdig/1.6.0')`. `Update-ModuleManifest` `RequiredAssemblies`. 
- **`net10.0`.** `PowerShellVersion='7.6'`; `CompatiblePSEditions=@('Core')`. 
- **`RequiredModules` pinned.** `Configuration 1.6.0`, `Metadata 1.5.7`, `Yayaml 0.8.0`. 
- **Markdig 1.6.0 pinned** `PackageReference`. `dotnet restore`,`dotnet publish`,`dotnet package download`,`dotnet-gitversion`. 
- **`dotnet` optional locally**, required **devcontainer** + **CI** release. `.devcontainer`, `.github/workflows/ci.yml`
  `Validate -> Test -> Package`. 
- **Branching.** Trunk-based. `main` protected; **no direct commits; CI green; releasable.** `feat/`+`fix/<slug>`
  min; `docs/`,`chore/`,`refactor/`,`test/`; kebab; no `wip`; short-lived; sync main; one logical change. **PR-only.**
  **Merge commit** (not squash/rebase); version = commits-since-tag. Push→PR→merge→`git switch main && git pull`. 
- **Conventional Commits.** `feat`,`fix`,`docs`,`refactor`,`test`,`chore`,`build`,`ci`,`perf`,`scope`,`feat!`/`BREAKING CHANGE`. 
- **SemVer 2.0.0.** breaking→MAJOR; feat→MINOR; fix→PATCH; pre-1.0 breaking→MINOR; `1.0.0` at stable contracts.
  **Tag `vX.Y.Z`** `main`, annotated; `vX.Y.Z-rc.N`/`-beta.N`. **Build-time version** `git describe --tags --match 'v*' --long`
  → `vX.Y.Z-<n>-g<sha>`; tag→`X.Y.Z`; no tag→`0.1.0-<sha>` (fallback `0.1.0`); `SemVer`→`Build-Module`; **`ModuleVersion`
  not hand-edited**; `Prerelease`. `ModuleVersion 0.1.0` placeholder. `CHANGELOG.md`. 
- **`assembly-inclusion`** skill. 

## Consequences

- Source `'*'` vs built explicit. 
- `Get-Verb` checks. 
- Docs/`CHANGELOG` with code. 

## Notes

`docs/Agents/project-structure.md`. `docs/ROADMAP`. `docs/history/` (dated notes). 
