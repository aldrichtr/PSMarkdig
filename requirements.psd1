# PSDepend requirements (Invoke-PSDepend ./requirements.psd1), mirroring ../PowerGit.
# PSMarkdig itself requires these at runtime (also declared in source/PSMarkdig/PSMarkdig.psd1 RequiredModules).
@{
    PSDependOptions = @{
        Target = 'CurrentUser'
    }

    # Build-time
    InvokeBuild = @{
        Version = 'latest'
        tags    = @('dev')
    }
    ModuleBuilder = @{
        Version = 'latest'
        tags    = @('dev')
    }
    Pester = @{
        Version = 'latest'
        tags    = @('dev')
    }
    'Microsoft.PowerShell.PlatyPS' = @{
        Version = 'latest'
        tags    = @('dev')
    }

    # Runtime (matches PSMarkdig.psd1 RequiredModules; pinned there)
    Configuration = @{ Version = '1.6.0';  tags = @('runtime') }
    Metadata      = @{ Version = '1.5.7';  tags = @('runtime') }
    Yayaml        = @{ Version = '0.8.0';  tags = @('runtime') }
}
