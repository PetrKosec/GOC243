# Connect to Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementRBAC.ReadWrite.All"

$GraphBase = "https://graph.microsoft.com/beta"

# Scope Tags to create
$ScopeTagNames = @(
    "T1"
    "T2"
    "L1"
    "L2"
    "L3"
)

# Get existing Scope Tags
$ExistingTags = @()
$Uri = "$GraphBase/deviceManagement/roleScopeTags"

do {
    $Response = Invoke-MgGraphRequest -Method GET -Uri $Uri

    $ExistingTags += @($Response.value)

    $Uri = $Response.'@odata.nextLink'

} while ($Uri)

# Create missing Scope Tags
foreach ($TagName in $ScopeTagNames) {

    $ExistingTag = @($ExistingTags | Where-Object {
        $_.displayName -eq $TagName
    })

    if ($ExistingTag.Count -gt 0) {
        Write-Host "SKIPPED: $TagName already exists." -ForegroundColor Yellow
        continue
    }

    $Body = @{
        displayName = $TagName
        description = "Scope Tag $TagName"
    } | ConvertTo-Json

    try {

        $Result = Invoke-MgGraphRequest `
            -Method POST `
            -Uri "$GraphBase/deviceManagement/roleScopeTags" `
            -Body $Body `
            -ContentType "application/json" `
            -ErrorAction Stop

        Write-Host "CREATED: $TagName (ID: $($Result.id))" -ForegroundColor Green

    }
    catch {

        Write-Host "ERROR: Failed to create $TagName" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}
