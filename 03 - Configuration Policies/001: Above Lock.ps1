# Zjisti nastaveni Above Lock
    $Uri = "https://graph.microsoft.com/beta/deviceManagement/configurationSettings?`$filter=contains(id,'abovelock')"

try {
    $Response = Invoke-MgGraphRequest -Method GET -Uri $Uri

    $Response.value |
        Select-Object id, displayName, '@odata.type' |
        Format-List
}
catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
}

# Zjisti hodnoty voleb
$Response.value |
    Where-Object {
        $_.id -match "device_vendor_msft_policy_config_abovelock_"
    } |
    ForEach-Object {
        Write-Host "`nSetting: $($_.displayName)" -ForegroundColor Cyan
        Write-Host "ID: $($_.id)"

        $_.options |
            Select-Object itemId, displayName |
            Format-Table -AutoSize
    }

# Kompletni script s konfiguraci

#Requires -Version 7.0

$ErrorActionPreference = "Stop"

Import-Module Microsoft.Graph.Authentication

Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All" -NoWelcome

$GraphBase  = "https://graph.microsoft.com/beta"
$PolicyName = "001: Above Lock"

# Verified Settings Catalog definitions
$SettingIds = @(
    "device_vendor_msft_policy_config_abovelock_configureaudioonlockscreen"
    "device_vendor_msft_policy_config_abovelock_allowtoasts"
    "device_vendor_msft_policy_config_abovelock_allowcortanaabovelock"
)

# Check existing policies
$Uri = "$GraphBase/deviceManagement/configurationPolicies?`$filter=name eq 'Above Lock'"

$Existing = Invoke-MgGraphRequest -Method GET -Uri $Uri

if (@($Existing.value).Count -gt 0) {
    throw "Policy '$PolicyName' already exists. No changes made."
}

# Build settings
$PolicySettings = @(
    foreach ($SettingId in $SettingIds) {

        @{
            settingInstance = @{
                "@odata.type" = "#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance"

                settingDefinitionId = $SettingId

                choiceSettingValue = @{
                    value = "${SettingId}_0"
                    children = @()
                }
            }
        }
    }
)

# Create policy
$Body = @{
    name         = $PolicyName
    description  = "Above Lock security configuration"
    platforms    = "windows10"
    technologies = "mdm"
    settings     = $PolicySettings
} | ConvertTo-Json -Depth 30

$Created = Invoke-MgGraphRequest `
    -Method POST `
    -Uri "$GraphBase/deviceManagement/configurationPolicies" `
    -Body $Body `
    -ContentType "application/json"

Write-Host "Policy created: $($Created.name)" -ForegroundColor Green
Write-Host "Policy ID: $($Created.id)"

# Verify policy settings
$Uri = "$GraphBase/deviceManagement/configurationPolicies/$($Created.id)/settings"

$Result = Invoke-MgGraphRequest -Method GET -Uri $Uri

$Actual = @(
    $Result.value | ForEach-Object {
        $_.settingInstance
    }
)

foreach ($SettingId in $SettingIds) {

    $Match = @(
        $Actual | Where-Object {
            $_.settingDefinitionId -eq $SettingId -and
            $_.choiceSettingValue.value -eq "${SettingId}_0"
        }
    )

    if ($Match.Count -ne 1) {
        throw "Verification failed: $SettingId"
    }

    Write-Host "Verified: $SettingId" -ForegroundColor Green
}

Write-Host "`nAbove Lock policy successfully created and verified." -ForegroundColor Green
