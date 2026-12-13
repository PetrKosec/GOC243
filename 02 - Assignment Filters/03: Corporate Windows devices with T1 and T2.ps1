# Connect to Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All"

$GraphBase = "https://graph.microsoft.com/beta"

# Configuration
$FilterName = "03: Corporate Windows devices"
$ScopeTagNames = @("T1", "T2")

# Get Scope Tags
$RoleScopeTags = @()
$Uri = "$GraphBase/deviceManagement/roleScopeTags"

do {
    $Response = Invoke-MgGraphRequest -Method GET -Uri $Uri
    $RoleScopeTags += @($Response.value)
    $Uri = $Response.'@odata.nextLink'
} while ($Uri)

# Resolve Scope Tag IDs
$ScopeTagIds = @(
    foreach ($TagName in $ScopeTagNames) {
        $Tag = @($RoleScopeTags | Where-Object {
            $_.displayName -eq $TagName
        })

        if ($Tag.Count -ne 1) {
            throw "Scope Tag '$TagName' was not found or is not unique."
        }

        $Tag[0].id
    }
)

# Check whether the filter already exists
$Filters = @()
$Uri = "$GraphBase/deviceManagement/assignmentFilters"

do {
    $Response = Invoke-MgGraphRequest -Method GET -Uri $Uri
    $Filters += @($Response.value)
    $Uri = $Response.'@odata.nextLink'
} while ($Uri)

$ExistingFilter = @($Filters | Where-Object {
    $_.displayName -eq $FilterName
})

if ($ExistingFilter.Count -gt 1) {
    throw "Multiple assignment filters with name '$FilterName' exist."
}

# Build filter body
$Body = @{
    "@odata.type" = "#microsoft.graph.deviceAndAppManagementAssignmentFilter"
    displayName   = $FilterName
    description   = "Corporate Windows devices only"
    platform      = "windows10AndLater"
    rule          = '(device.deviceOwnership -eq "Corporate")'
    roleScopeTags = $ScopeTagIds
} | ConvertTo-Json -Depth 10

# Create or update filter
if ($ExistingFilter.Count -eq 1) {

    $FilterId = $ExistingFilter[0].id

    Invoke-MgGraphRequest `
        -Method PATCH `
        -Uri "$GraphBase/deviceManagement/assignmentFilters/$FilterId" `
        -Body $Body `
        -ContentType "application/json"

    Write-Host "Assignment Filter updated: $FilterName" -ForegroundColor Green

}
else {

    Invoke-MgGraphRequest `
        -Method POST `
        -Uri "$GraphBase/deviceManagement/assignmentFilters" `
        -Body $Body `
        -ContentType "application/json"

    Write-Host "Assignment Filter created: $FilterName" -ForegroundColor Green
}
