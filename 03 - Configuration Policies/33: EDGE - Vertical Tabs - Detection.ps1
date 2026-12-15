#Requires -Version 5.1

$ErrorActionPreference = "Stop"

$EdgeData = Join-Path $env:LOCALAPPDATA "Microsoft\Edge\User Data"

if (-not (Test-Path -LiteralPath $EdgeData)) {
    Write-Output "Compliant: Edge user data does not exist."
    exit 0
}

try {
    $Profiles = @(
        Get-ChildItem -LiteralPath $EdgeData -Directory |
        Where-Object {
            $_.Name -eq "Default" -or
            $_.Name -match '^Profile \d+$'
        }
    )

    $NonCompliant = 0

    foreach ($Profile in $Profiles) {

        $Path = Join-Path $Profile.FullName "Preferences"

        if (-not (Test-Path -LiteralPath $Path)) {
            continue
        }

        $Json = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 |
            ConvertFrom-Json

        $Tabs = $Json.edge.vertical_tabs

        if (
            $null -eq $Tabs -or
            $Tabs.opened -cne $true -or
            $Tabs.collapsed -cne $false
        ) {
            Write-Output "Non-compliant: $($Profile.Name)"
            $NonCompliant++
        }
        else {
            Write-Output "Compliant: $($Profile.Name)"
        }
    }

    if ($NonCompliant -gt 0) {
        Write-Output "Non-compliant profiles: $NonCompliant"
        exit 1
    }

    Write-Output "All existing Edge profiles compliant."
    exit 0
}
catch {
    Write-Output "Detection failed: $($_.Exception.Message)"
    exit 1
}
