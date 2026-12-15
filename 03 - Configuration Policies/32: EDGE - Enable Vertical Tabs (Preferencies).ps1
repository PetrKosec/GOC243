# Microsoft Edge - Enable Vertical Tabs
# Unsupported configuration method
# Run in logged-on user's context

$ErrorActionPreference = "Stop"

$EdgeData = Join-Path $env:LOCALAPPDATA "Microsoft\Edge\User Data"

if (-not (Test-Path $EdgeData)) {
    Write-Output "Edge user data directory not found."
    exit 1
}

# Edge must be closed
if (Get-Process -Name "msedge" -ErrorAction SilentlyContinue) {
    Write-Output "Microsoft Edge is running. Close Edge and retry."
    exit 1
}

# Find existing Edge profiles
$Profiles = Get-ChildItem -Path $EdgeData -Directory |
    Where-Object {
        $_.Name -eq "Default" -or
        $_.Name -match "^Profile \d+$"
    }

$Updated = 0

foreach ($Profile in $Profiles) {

    $PreferencesPath = Join-Path $Profile.FullName "Preferences"

    if (-not (Test-Path $PreferencesPath)) {
        continue
    }

    Write-Output "Processing profile: $($Profile.Name)"

    try {
        # Read preferences
        $Json = Get-Content $PreferencesPath -Raw -Encoding UTF8 |
            ConvertFrom-Json

        # Create edge object if missing
        if (-not $Json.edge) {
            $Json | Add-Member `
                -MemberType NoteProperty `
                -Name "edge" `
                -Value ([PSCustomObject]@{})
        }

        # Create vertical_tabs object if missing
        if (-not $Json.edge.vertical_tabs) {
            $Json.edge | Add-Member `
                -MemberType NoteProperty `
                -Name "vertical_tabs" `
                -Value ([PSCustomObject]@{})
        }

        # Enable vertical
