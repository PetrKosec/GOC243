# 1. Vytvoření Assignment Filter
$filter = @{
    displayName = "06: Autopilot Corporate Devices"
    description = "Filtr pro firemní zařízení s Autopilotem"
    platform = "windows10AndLater"
    rule = '(device.deviceOwnership -eq "Corporate") and (device.enrollmentProfileName -eq "Autopilot")'
}

$filterJson = $filter | ConvertTo-Json -Depth 10

$createdFilter = Invoke-MgGraphRequest -Method POST `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters" `
    -Body $filterJson `
    -ContentType "application/json"

# 2. Získání ID filtru
$filterId = $createdFilter.id

# 3. Získání ID konfiguračního profilu (např. nastavení zařízení)
# Zde použij název profilu, který chceš cílit
$profileName = "Nastavení zabezpečení VBS"
$profiles = Invoke-MgGraphRequest -Method GET `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/configurationPolicies"

$profileId = ($profiles.value | Where-Object { $_.displayName -eq $profileName }).id

# 4. Vytvoření přiřazení s filtrem
$assignment = @{
    target = @{
        "@odata.type" = "#microsoft.graph.configurationPolicyAssignmentTarget"
        deviceGroupName = "Všechny firemní zařízení"
        deviceGroupType = "group"
        assignmentFilterId = $filterId
        filterEvaluationMode = "include"
    }
}

$assignmentJson = $assignment | ConvertTo-Json -Depth 10

Invoke-MgGraphRequest -Method POST `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/configurationPolicies/$profileId/assignments" `
    -Body $assignmentJson `
    -ContentType "application/json"
