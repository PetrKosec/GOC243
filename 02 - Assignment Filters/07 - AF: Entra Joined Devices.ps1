# Přihlášení do Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All"

# Vytvoření Assignment Filteru
$body = @{
 "@odata.type" = "#microsoft.graph.deviceAndAppManagementAssignmentFilter"
 displayName = "Entra Joined Devices"
 description = "Filter pro Entra Joined zařízení"
 platform = "windows10AndLater"
 rule = '(device.trustType -eq "Azure AD Joined")'
} | ConvertTo-Json -Depth 10

Invoke-MgGraphRequest `
 -Method POST `
 -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters" `
 -Body $body `
 -ContentType "application/json"

# Výpis filtrů
Invoke-MgGraphRequest `
 -Method GET `
 -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters"
