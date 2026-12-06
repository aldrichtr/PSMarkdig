# Devcontainer setup for PSMarkdig.
# Runs after the container is created. PowerShell + dotnet SDK are in the image.
$ErrorActionPreference = 'Stop'

Write-Host '== PSMarkdig devcontainer setup =='

# --- PowerShell build/test modules (matches ../PowerGit `requirements.psd1`, but no PSDepend needed) ---
$modules = @(
  @{ Name = 'ModuleBuilder'; Version = 'latest' }
  @{ Name = 'Pester';        Version = 'latest' }
  @{ Name = 'PSDepend';      Version = 'latest' }
  @{ Name = 'Configuration'; Version = '1.6.0' }
  @{ Name = 'Metadata';      Version = '1.5.7' }
  @{ Name = 'Yayaml';        Version = '0.8.0' }
)
foreach ($m in $modules) {
  if (-not (Get-Module -ListAvailable -Name $m.Name)) {
    Write-Host "Installing $($m.Name)..."
    Install-PSResource -Name $m.Name -Repository PSGallery -Scope CurrentUser -TrustRepository
  }
}

# Optional: PSDepend-driven install (`Invoke-PSDepend ./requirements.psd1`) if you prefer.
# if (Test-Path ./requirements.psd1) { Invoke-PSDepend ./requirements.psd1 }

# --- NuGet assembly restore (Markdig 1.6.0) when dotnet is available ---
$csproj = Join-Path $PSScriptRoot '..' 'source' 'PSMarkdig' 'PSMarkdig.csproj'
if ((Get-Command dotnet -ErrorAction SilentlyContinue) -and (Test-Path $csproj)) {
  Write-Host 'dotnet restore...'
  dotnet restore $csproj
}

Write-Host '== setup complete =='
