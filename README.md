# DscNativeResources

Native DSC v3 command-based resources by Ringosystems.

These resources operate **without** the PowerShell adapter layer. Each resource is a standalone executable with a `.dsc.resource.json` manifest, discoverable directly by `dsc.exe`.

## Namespace

All resources use the `Ringo.DSC3/` prefix.

## Installation

### WinGet (recommended)
```
winget install Ringo.DSC3.Resources
```

### Manual
Download the latest release, extract, and run:
```powershell
.\install.ps1
```

This copies resources to `%ProgramData%\Ringo.DSC3\` and adds the path to `DSC_RESOURCE_PATH`.

## Available Resources

| Resource | Type | Status |
|----------|------|--------|
| `Ringo.DSC3/HostsFile` | Hosts file entry management | In Progress |

## Architecture

Each resource follows this structure:
```
resources/<Name>/
  <name>.dsc.resource.json    # DSC v3 manifest
  <name>.cmd                  # Launcher (pwsh -File wrapper)
  <name>.ps1                  # Implementation
  tests/                      # Pester tests
  README.md                   # Resource docs
```

## Requirements

- DSC v3.1.x or later
- PowerShell 7.2+
- Windows 10/11 or Server 2022/2025

## License

MIT
