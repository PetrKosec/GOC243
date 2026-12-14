# Connect to Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All"

# Assignment Filter configuration
$body = @{
    "@odata.type" = "#microsoft.graph.deviceAndAppManagementAssignmentFilter"
    displayName   = "07: Entra Joined Devices"
    description   = "Filter for Microsoft Entra Joined devices"
    platform      = "windows10AndLater"
    rule          = '(device.deviceTrustType -eq "Azure AD joined")'
} | ConvertTo-Json -Depth 10

# Display JSON before sending
Write-Host "JSON request:" -ForegroundColor Cyan
Write-Host $body

# Create Assignment Filter
try {
    $result = Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/beta/deviceManagement/assignmentFilters" -Body $body -ContentType "application/json" -ErrorAction Stop

    Write-Host "Assignment Filter created successfully!" -ForegroundColor Green
    Write-Host "Filter ID: $($result.id)"
}
catch {
    Write-Host "ERROR creating Assignment Filter:" -ForegroundColor Red
    Write-Host $_.Exception.Message
}
