# install.ps1
# DscNativeResources installer
# v0.1.0

#Requires -RunAsAdministrator

$installPath = Join-Path $env:ProgramData 'Ringo.DSC3'
$resourceSource = Join-Path $PSScriptRoot 'resources'

Write-Host '[INFO] Installing DscNativeResources to ' $installPath

# Create install directory
if (-not (Test-Path $installPath)) {
    New-Item -Path $installPath -ItemType Directory -Force | Out-Null
}

# Copy resources
$resources = Get-ChildItem -Path $resourceSource -Directory
foreach ($res in $resources) {
    $dest = Join-Path $installPath $res.Name
    Write-Host "[INFO] Installing $($res.Name)..."
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Copy-Item -Path $res.FullName -Destination $dest -Recurse -Force
}

# Add to DSC_RESOURCE_PATH (machine-level)
$currentPath = [Environment]::GetEnvironmentVariable('DSC_RESOURCE_PATH', 'Machine')
$paths = if ($currentPath) { $currentPath -split [IO.Path]::PathSeparator } else { @() }

$needsUpdate = $false
foreach ($res in $resources) {
    $resPath = Join-Path $installPath $res.Name
    if ($resPath -notin $paths) {
        $paths += $resPath
        $needsUpdate = $true
    }
}

if ($needsUpdate) {
    $newPath = $paths -join [IO.Path]::PathSeparator
    [Environment]::SetEnvironmentVariable('DSC_RESOURCE_PATH', $newPath, 'Machine')
    $env:DSC_RESOURCE_PATH = $newPath
    Write-Host '[INFO] Updated DSC_RESOURCE_PATH (machine-level)'
}

# Verify
Write-Host ''
Write-Host '[INFO] Verifying resource discovery...'
$discovered = dsc resource list 2>&1 | Out-String
foreach ($res in $resources) {
    $manifest = Get-ChildItem -Path (Join-Path $installPath $res.Name) -Filter '*.dsc.resource.json' | Select-Object -First 1
    if ($manifest) {
        $m = Get-Content $manifest.FullName -Raw | ConvertFrom-Json
        if ($discovered -match [regex]::Escape($m.type)) {
            Write-Host "  [OK] $($m.type) v$($m.version)" -ForegroundColor Green
        } else {
            Write-Host "  [WARN] $($m.type) not discovered - restart shell and retry" -ForegroundColor Yellow
        }
    }
}

Write-Host ''
Write-Host '[INFO] Installation complete. Restart your shell for PATH changes to take effect.'
