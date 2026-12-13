Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All"

$body = @{
    "@odata.type" = "#microsoft.graph.deviceAndAppManagementAssignmentFilter"
    displayName   = "04: Personal Windows devices"
    description   = "Personal Windows devices only"
    platform      = "windows10AndLater"
    rule          = '(device.deviceOwnership -eq "Personal")'
    roleScopeTags = @("0")
} | ConvertTo-Json -Depth 5

Invoke-MgGraphRequest `
    -Method POST `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters" `
    -Body $body `
    -ContentType "application/json"
