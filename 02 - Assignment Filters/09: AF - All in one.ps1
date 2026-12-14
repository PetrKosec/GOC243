#Requires -Version 7.0
#Requires -Modules Microsoft.Graph.Authentication

$ErrorActionPreference = "Stop"

# ==========================================
# MICROSOFT GRAPH CONNECTION
# ==========================================

Connect-MgGraph -Scopes "DeviceManagementConfiguration.ReadWrite.All" -NoWelcome

# ==========================================
# ASSIGNMENT FILTER DEFINITIONS
# ==========================================

$Filters = @(

    @{
        displayName   = "03: Corporate Windows devices"
        description   = "GOC243 - Corporate Windows devices only"
        platform      = "windows10AndLater"
        rule          = '(device.deviceOwnership -eq "Corporate")'
    }

    @{
        displayName   = "04: Personal Windows devices"
        description   = "GOC243 - Personal Windows devices only"
        platform      = "windows10AndLater"
        rule          = '(device.deviceOwnership -eq "Personal")'
    }
    
    @{
        displayName = "05: Virtual Machines"
        description = "GOC243 - VMs"
        platform    = "windows10AndLater"
        rule        = '(device.model -contains "Microsoft Virtual Machine") or (device.model -contains "VMware Virtual Platform")'
    }

    @{
        displayName = "07: Entra Joined Devices"
        description = "GOC243 - Filter for Microsoft Entra Joined devices"
        platform    = "windows10AndLater"
        rule        = '(device.deviceTrustType -eq "Azure AD joined")'
    }

    @{
        displayName = "08: Entra Hybrid Joined Devices"
        description = "GOC243 - Filter for Microsoft Entra Hybrid Joined devices"
        platform    = "windows10AndLater"
        rule        = '(device.deviceTrustType -eq "Hybrid Azure AD joined")'
    }

)

# ==========================================
# GRAPH API CONFIGURATION
# ==========================================

$GraphBase = "https://graph.microsoft.com/beta"
$FilterUri = "$GraphBase/deviceManagement/assignmentFilters"

# ==========================================
# GET EXISTING FILTERS
# ==========================================

Write-Host "`nLoading existing Assignment Filters..." -ForegroundColor Cyan

$ExistingFilters = @()
$NextUri = $FilterUri

do {
    $Response = Invoke-MgGraphRequest `
        -Method GET `
        -Uri $NextUri `
        -ErrorAction Stop

    $ExistingFilters += @($Response.value)

    $NextUri = $Response.'@odata.nextLink'

} while ($NextUri)

# ==========================================
# CREATE OR UPDATE FILTERS
# ==========================================

$Results = foreach ($Filter in $Filters) {

    Write-Host "`nProcessing: $($Filter.displayName)" -ForegroundColor Cyan

    try {

        $Matches = @(
            $ExistingFilters | Where-Object {
                $_.displayName -eq $Filter.displayName
            }
        )

        if ($Matches.Count -gt 1) {
            throw "Multiple filters with the same name exist."
        }

        $Existing = if ($Matches.Count -eq 1) {
            $Matches[0]
        }
        else {
            $null
        }

        $Body = @{
            "@odata.type" = "#microsoft.graph.deviceAndAppManagementAssignmentFilter"
            displayName   = $Filter.displayName
            description   = $Filter.description
            platform      = $Filter.platform
            rule          = $Filter.rule
        }

        $JsonBody = $Body | ConvertTo-Json -Depth 10

        if ($null -eq $Existing) {

            # CREATE
            $Created = Invoke-MgGraphRequest `
                -Method POST `
                -Uri $FilterUri `
                -Body $JsonBody `
                -ContentType "application/json" `
                -ErrorAction Stop

            Write-Host "CREATED: $($Filter.displayName)" -ForegroundColor Green

            [PSCustomObject]@{
                Name   = $Filter.displayName
                Action = "Created"
                ID     = $Created.id
                Status = "Success"
            }

        }
        else {

            # CHECK FOR CHANGES
            $Changed = (
                $Existing.description -cne $Filter.description -or
                $Existing.platform -cne $Filter.platform -or
                $Existing.rule -cne $Filter.rule
            )

            if (-not $Changed) {

                Write-Host "UNCHANGED: $($Filter.displayName)" -ForegroundColor Gray

                [PSCustomObject]@{
                    Name   = $Filter.displayName
                    Action = "Skipped"
                    ID     = $Existing.id
                    Status = "Success"
                }

            }
            else {

                # UPDATE
                $UpdateUri = "$FilterUri/$($Existing.id)"

                Invoke-MgGraphRequest `
                    -Method PATCH `
                    -Uri $UpdateUri `
                    -Body $JsonBody `
                    -ContentType "application/json" `
                    -ErrorAction Stop | Out-Null

                Write-Host "UPDATED: $($Filter.displayName)" -ForegroundColor Yellow

                [PSCustomObject]@{
                    Name   = $Filter.displayName
                    Action = "Updated"
                    ID     = $Existing.id
                    Status = "Success"
                }
            }
        }
    }
    catch {

        Write-Host "ERROR: $($Filter.displayName)" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red

        [PSCustomObject]@{
            Name   = $Filter.displayName
            Action = "Failed"
            ID     = $null
            Status = $_.Exception.Message
        }
    }
}

# ==========================================
# SUMMARY
# ==========================================

Write-Host "`n========== SUMMARY ==========" -ForegroundColor Cyan

$Results | Format-Table -AutoSize

Write-Host "`nCreated: $( @($Results | Where-Object Action -eq 'Created').Count )"
Write-Host "Updated: $( @($Results | Where-Object Action -eq 'Updated').Count )"
Write-Host "Skipped: $( @($Results | Where-Object Action -eq 'Skipped').Count )"
Write-Host "Failed:  $( @($Results | Where-Object Action -eq 'Failed').Count )"
