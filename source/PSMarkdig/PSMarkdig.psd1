@{
    #---------------------------------------------------------------------------
    #region Module Info

    ModuleVersion = '0.1.0'
    Description = 'Manage markdown content using the Markdig library. Provides pipeline-safe wrappers around MarkdownDocument for reading, manipulating, and writing Markdown.'
    GUID = 'df99648d-8550-4f30-af46-4d874f6b1622'
    # HelpInfoURI = ''

    #endregion Module Info
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    #region Module Components

    RootModule = 'PSMarkdig.psm1'
    # ScriptsToProcess = @()
    # TypesToProcess = @()
    # FormatsToProcess = @()
    # NestedModules = @()
    # ModuleList = ''
    # FileList = @()

    #endregion Module Components
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    #region Public Interface

    # Source/dev module exports everything for testing.
    CmdletsToExport = '*'
    FunctionsToExport = '*'
    VariablesToExport = '*'
    AliasesToExport = '*'
    # DSCResourcesToExport = @()
    # DefaultCommandPrefix = ''

    #endregion Public Interface
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    #region Requirements

    CompatiblePSEditions = @('Core')
    PowerShellVersion = '7.6'
    # PowershellHostName = ''
    # PowershellHostVersion = ''
    RequiredModules = @(
        # YAML + configuration helpers used by the front-matter functions and extension list
        @{ ModuleName = 'Configuration'; RequiredVersion = '1.6.0' }
        @{ ModuleName = 'Metadata';     RequiredVersion = '1.5.7' }
        @{ ModuleName = 'Yayaml';       RequiredVersion = '0.8.0' }
    )
    RequiredAssemblies = @("bin/markdig/1.6.0/lib/net10.0/Markdig.dll")
    # ProcessorArchitecture = ''
    # DotNetFrameworkVersion = ''
    # CLRVersion = ''

    #endregion Requirements
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    #region Author

    Author = 'Timothy Aldrich'
    CompanyName = 'aldrichtr'
    Copyright = '(c) Timothy Aldrich. All rights reserved.'

    #endregion Author
    #---------------------------------------------------------------------------

    PrivateData = @{
        PSData = @{
        #---------------------------------------------------------------------------
        #region Project

        Tags = @('Parser', 'Markdown')
        LicenseUri = 'https://github.com/aldrichtr/PSMarkdig/blob/main/LICENSE.md'
        ProjectUri = 'https://github.com/aldrichtr/PSMarkdig'
        # IconUri = ''
        PreRelease = '0001'
        RequireLicenseAcceptance = $false
        ExternalModuleDependencies = @()
        ReleaseNotes = ''

        #endregion Project
        #---------------------------------------------------------------------------

        } # end PSData
    } # end PrivateData
} # end hashtable