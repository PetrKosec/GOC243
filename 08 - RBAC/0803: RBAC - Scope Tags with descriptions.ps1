# Connect to Microsoft Graph
Connect-MgGraph -Scopes "DeviceManagementRBAC.ReadWrite.All"

$GraphBase = "https://graph.microsoft.com/v1.0"

# Scope Tags configuration
$ScopeTags = @(
    @{
        Name        = "T1"
        Description = "Test Environment - Level 1"
    },
    @{
        Name        = "T2"
        Description = "Test Environment - Level 2"
    },
    @{
        Name        = "L1"
        Description = "Production Environment - Level 1"
    },
    @{
        Name        = "L2"
        Description = "Production Environment - Level 2"
    },
    @{
        Name        = "L3"
        Description = "Production Environment - Level 3"
    }
)

# Get existing Scope Tags
$ExistingTags = @()
$Uri = "$GraphBase/deviceManagement/roleScopeTags"

do {
    $Response = Invoke-MgGraphRequest `
        -Method GET `
        -Uri $Uri `
        -ErrorAction Stop

    $ExistingTags += @($Response.value)
    $Uri = $Response.'@odata.nextLink'

} while ($Uri)

# Create or update Scope Tags
foreach ($ScopeTag in $ScopeTags) {

    $Name = $ScopeTag.Name
    $Description = $ScopeTag.Description

    $ExistingTag = @($ExistingTags | Where-Object {
        $_.displayName -eq $Name
    })

    if ($ExistingTag.Count -gt 1) {
        Write-Warning "Multiple Scope Tags found: $Name"
        continue
    }

    try {

        if ($ExistingTag.Count -eq 1) {

            # Skip if description is already correct
            if ($ExistingTag[0].description -eq $Description) {
                Write-Host "UNCHANGED: $Name" -ForegroundColor Gray
                continue
            }

            # Update existing Scope Tag
            $Body = @{
                description = $Description
            } | ConvertTo-Json

            Invoke-MgGraphRequest `
                -Method PATCH `
                -Uri "$GraphBase/deviceManagement/roleScopeTags/$($ExistingTag[0].id)" `
                -Body $Body `
                -ContentType "application/json" `
                -ErrorAction Stop | Out-Null

            Write-Host "UPDATED: $Name" -ForegroundColor Yellow

        }
        else {

            # Create new Scope Tag
            $Body = @{
                displayName = $Name
                description = $Description
            } | ConvertTo-Json

            $Result = Invoke-MgGraphRequest `
                -Method POST `
                -Uri "$GraphBase/deviceManagement/roleScopeTags" `
                -Body $Body `
                -ContentType "application/json" `
                -ErrorAction Stop

            Write-Host "CREATED: $Name (ID: $($Result.id))" -ForegroundColor Green
        }

    }
    catch {
        Write-Host "ERROR: $Name - $($_.Exception.Message)" -ForegroundColor Red
    }
}
