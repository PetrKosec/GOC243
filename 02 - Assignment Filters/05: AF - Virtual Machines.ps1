# Přihlášení k Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All"

# Definice filtru
$filter = @{
    displayName = "05: Virtual Machines"
    description = "VMs"
    platform    = "windows10AndLater"
    rule        = '(device.model -contains "Microsoft Virtual Machine") or (device.model -contains "VMware Virtual Platform")'
}

# Převedení na JSON
$filterJson = $filter | ConvertTo-Json -Depth 10

# Vytvoření filtru
try {
    $createdFilter = Invoke-MgGraphRequest `
        -Method POST `
        -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters" `
        -Body $filterJson `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "Filter created successfully." -ForegroundColor Green
    Write-Host "Name: $($createdFilter.displayName)"
    Write-Host "ID: $($createdFilter.id)"
}
catch {
    Write-Error "Failed to create filter: $_"
}
