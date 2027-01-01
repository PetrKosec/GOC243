Install-Module Microsoft.Graph.Authentication -Scope CurrentUser

Connect-MgGraph -Scopes "WindowsUpdates.ReadWrite.All"

$uri = "https://graph.microsoft.com/beta/admin/windows/updates/tenantSettings"

$body = @{
    areDataProcessorServiceForWindowsFeaturesEnabled = $true
} | ConvertTo-Json

Invoke-MgGraphRequest -Method PATCH -Uri $uri `
    -Body $body -ContentType "application/json"

# Kontrola
Invoke-MgGraphRequest -Method GET -Uri $uri

Connect-MgGraph -Scopes "WindowsUpdates.ReadWrite.All"

$uri = "https://graph.microsoft.com/beta/admin/windows/updates/tenantSettings"

$result = Invoke-MgGraphRequest -Method GET -Uri $uri

$result.areDataProcessorServiceForWindowsFeaturesEnabled
