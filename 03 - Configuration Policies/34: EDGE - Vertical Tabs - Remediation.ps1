#Requires -Version 5.1

$ErrorActionPreference = "Stop"

$EdgeData = Join-Path $env:LOCALAPPDATA "Microsoft\Edge\User Data"

function Set-JsonProperty {
    param(
        [Parameter(Mandatory)]
        [object]$Object,

        [Parameter(Mandatory)]
        [string]$Name,

        [AllowNull()]
        [object]$Value
    )

    $Property = $Object.PSObject.Properties[$Name]

    if ($null -ne $Property) {
        $Property.Value = $Value
    }
    else {
        $Object | Add-Member `
            -MemberType NoteProperty `
            -Name $Name `
            -Value $Value
    }
}

if (-not (Test-Path -LiteralPath $EdgeData)) {
    Write-Output "Edge user data does not exist."
    exit 0
}

# Do not modify profiles while Edge is running.
if (Get-Process -Name "msedge" -ErrorAction SilentlyContinue) {
    Write-Output "Edge is running. Remediation deferred."
    exit 1
}

try {
    $Profiles = @(
        Get-ChildItem -LiteralPath $EdgeData -Directory |
        Where-Object {
            $_.Name -eq "Default" -or
            $_.Name -match '^Profile \d+$'
        }
    )

    $Updated = 0
    $Failed = 0

    foreach ($Profile in $Profiles) {

        $Path = Join-Path $Profile.FullName "Preferences"

        if (-not (Test-Path -LiteralPath $Path)) {
            continue
        }

        $TempPath = "$Path.intune.tmp"
        $BackupPath = "$Path.intune.bak"

        try {
            Write-Output "Processing: $($Profile.Name)"

            # Read original file
            $Original = [System.IO.File]::ReadAllBytes($Path)

            $JsonText = [System.Text.Encoding]::UTF8.GetString($Original)

            $Json = $JsonText | ConvertFrom-Json

            if ($null -eq $Json -or $Json -isnot [pscustomobject]) {
                throw "Invalid preferences structure."
            }

            # Create missing objects
            if ($null -eq $Json.edge) {
                Set-JsonProperty `
                    -Object $Json `
                    -Name "edge" `
                    -Value ([PSCustomObject]@{})
            }

            if ($null -eq $Json.edge.vertical_tabs) {
                Set-JsonProperty `
                    -Object $Json.edge `
                    -Name "vertical_tabs" `
                    -Value ([PSCustomObject]@{})
            }

            $Tabs = $Json.edge.vertical_tabs

            # Skip compliant profiles
            if (
                $Tabs.opened -ceq $true -and
                $Tabs.collapsed -ceq $false
            ) {
                Write-Output "Already configured."
                continue
            }

            # Update preferences
            Set-JsonProperty $Tabs "opened" $true
            Set-JsonProperty $Tabs "collapsed" $false
            Set-JsonProperty $Tabs "first_opened2" $true

            # Serialize
            $NewJson = $Json | ConvertTo-Json -Depth 100 -Compress

            # Validate serialized JSON
            $null = $NewJson | ConvertFrom-Json

            # Create backup before first modification
            if (-not (Test-Path -LiteralPath $BackupPath)) {
                [System.IO.File]::WriteAllBytes(
                    $BackupPath,
                    $Original
                )
            }

            # Write temporary file
            $Utf8 = New-Object System.Text.UTF8Encoding($false)

            [System.IO.File]::WriteAllText(
                $TempPath,
                $NewJson,
                $Utf8
            )

            # Validate temporary file
            $Validation = Get-Content `
                -LiteralPath $TempPath `
                -Raw `
                -Encoding UTF8 |
                ConvertFrom-Json

            if (
                $Validation.edge.vertical_tabs.opened -cne $true -or
                $Validation.edge.vertical_tabs.collapsed -cne $false
            ) {
                throw "Preferences validation failed."
            }

            # Atomic replacement on the same volume
            [System.IO.File]::Replace(
                $TempPath,
                $Path,
                $null
            )

            Write-Output "Successfully updated: $($Profile.Name)"
            $Updated++
        }
        catch {
            Write-Output "ERROR: $($Profile.Name): $($_.Exception.Message)"
            $Failed++
        }
        finally {
            if (Test-Path -LiteralPath $TempPath) {
                Remove-Item -LiteralPath $TempPath -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Write-Output "Updated profiles: $Updated"
    Write-Output "Failed profiles: $Failed"

    if ($Failed -gt 0) {
        exit 1
    }

    exit 0
}
catch {
    Write-Output "Remediation failed: $($_.Exception.Message)"
    exit 1
}
