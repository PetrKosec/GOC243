#Requires -Version 7.0

<#
.SYNOPSIS
    Cleanup test remediation packages from Microsoft Intune.

.DESCRIPTION
    Removes remediation packages created by the
    TEST-Remediation-Limit import script.

.EXAMPLE
    .\Remove-TestRemediations.ps1 -WhatIf

.EXAMPLE
    .\Remove-TestRemediations.ps1

.EXAMPLE
    .\Remove-TestRemediations.ps1 -Confirm:$false
#>

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param()

$ErrorActionPreference = "Stop"

# ============================================================
# Configuration
# ============================================================

$Prefix = "TEST-Remediation-Limit"
$Publisher = "Intune Lab"
$TotalScripts = 201

$GraphBase = "https://graph.microsoft.com/beta"

$OutputFolder = Join-Path $PWD "IntuneRemediationTest"

$LogFile = Join-Path $OutputFolder "CleanupResults.csv"

# ============================================================
# Create output folder
# ============================================================

New-Item `
    -ItemType Directory `
    -Force `
    -Path $OutputFolder | Out-Null

# ============================================================
# Connect to Microsoft Graph
# ============================================================

Import-Module Microsoft.Graph.Authentication

Connect-MgGraph `
    -Scopes "DeviceManagementScripts.ReadWrite.All" `
    -NoWelcome

# ============================================================
# Retrieve remediation packages
# ============================================================

Write-Host ""
Write-Host "Retrieving Intune remediation packages..." `
    -ForegroundColor Cyan

$ExistingScripts = @()

$Uri = "$GraphBase/deviceManagement/deviceHealthScripts?`$top=100"

do {

    $Response = Invoke-MgGraphRequest `
        -Method GET `
        -Uri $Uri

    $ExistingScripts += @($Response.value)

    $Uri = $Response.'@odata.nextLink'

} while ($Uri)

Write-Host "Total remediation packages: $($ExistingScripts.Count)"

# ============================================================
# Identify test packages
# ============================================================

$Pattern = '^' +
    [regex]::Escape($Prefix) +
    '-(\d{3})$'

$TestScripts = @(

    $ExistingScripts | Where-Object {

        $Script = $_

        if ($Script.displayName -cnotmatch $Pattern) {
            return $false
        }

        $Number = [int]$Matches[1]

        if ($Number -lt 1 -or $Number -gt $TotalScripts) {
            return $false
        }

        if ($Script.publisher -cne $Publisher) {
            return $false
        }

        return $true
    } | Sort-Object displayName

)

# ============================================================
# Display packages
# ============================================================

Write-Host ""
Write-Host "======================================"
Write-Host "INTUNE REMEDIATION CLEANUP"
Write-Host "======================================"

Write-Host "Prefix: $Prefix"
Write-Host "Publisher: $Publisher"
Write-Host "Matching packages: $($TestScripts.Count)"

Write-Host ""

if ($TestScripts.Count -eq 0) {

    Write-Host "No matching test packages found." `
        -ForegroundColor Yellow

    return
}

$TestScripts |
    Select-Object displayName, publisher, id |
    Format-Table -AutoSize

# ============================================================
# Delete packages
# ============================================================

$Results = [System.Collections.Generic.List[object]]::new()

$Counter = 0

foreach ($Script in $TestScripts) {

    $Counter++

    $Name = $Script.displayName
    $Id = $Script.id

    Write-Host ""
    Write-Host "Processing $Counter / $($TestScripts.Count): $Name"

    $Status = "Skipped"
    $ErrorMessage = ""

    $Target = "Intune remediation '$Name' (ID: $Id)"

    if ($PSCmdlet.ShouldProcess($Target, "Delete")) {

        try {

            $Uri = "$GraphBase/deviceManagement/deviceHealthScripts/$Id"

            Invoke-MgGraphRequest `
                -Method DELETE `
                -Uri $Uri | Out-Null

            $Status = "Deleted"

            Write-Host "DELETED: $Name" `
                -ForegroundColor Green

        }
        catch {

            $Status = "Failed"

            $ErrorMessage = $_.Exception.Message

            Write-Host "FAILED: $Name" `
                -ForegroundColor Red

            Write-Host $ErrorMessage
        }
    }
    else {

        Write-Host "SKIPPED: $Name" `
            -ForegroundColor Yellow
    }

    $Results.Add([PSCustomObject]@{

        Name = $Name
        Id = $Id
        Status = $Status
        Error = $ErrorMessage
        Timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")

    })
}

# ============================================================
# Export results
# ============================================================

$Results | Export-Csv `
    -Path $LogFile `
    -NoTypeInformation `
    -Encoding UTF8

# ============================================================
# Summary
# ============================================================

$DeletedCount = @(
    $Results | Where-Object Status -eq "Deleted"
).Count

$FailedCount = @(
    $Results | Where-Object Status -eq "Failed"
).Count

$SkippedCount = @(
    $Results | Where-Object Status -eq "Skipped"
).Count

Write-Host ""
Write-Host "======================================"
Write-Host "INTUNE REMEDIATION CLEANUP RESULTS"
Write-Host "======================================"

Write-Host "Found: $($TestScripts.Count)"

Write-Host "Deleted: $DeletedCount" `
    -ForegroundColor Green

Write-Host "Skipped: $SkippedCount" `
    -ForegroundColor Yellow

Write-Host "Failed: $FailedCount" `
    -ForegroundColor Red

Write-Host ""
Write-Host "Results exported to:"
Write-Host $LogFile
