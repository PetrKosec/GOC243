#Requires -Version 7.0

# ============================================================
# Microsoft Intune - Remediation Limit Test
# Creates up to 201 test remediation packages
# No assignments are created
# ============================================================

$ErrorActionPreference = "Stop"

# Configuration
$TotalScripts = 201
$Prefix = "TEST-Remediation-Limit"
$Publisher = "Intune Lab"

$GraphBase = "https://graph.microsoft.com/beta"

$OutputFolder = Join-Path $PWD "IntuneRemediationTest"

$DetectionFolder = Join-Path $OutputFolder "Detection"
$RemediationFolder = Join-Path $OutputFolder "Remediation"

$LogFile = Join-Path $OutputFolder "ImportResults.csv"

# ============================================================
# Create folders
# ============================================================

New-Item -ItemType Directory -Force -Path $DetectionFolder | Out-Null
New-Item -ItemType Directory -Force -Path $RemediationFolder | Out-Null

# ============================================================
# Connect to Microsoft Graph
# ============================================================

Import-Module Microsoft.Graph.Authentication

Connect-MgGraph -Scopes "DeviceManagementScripts.ReadWrite.All"

# ============================================================
# Generate scripts
# ============================================================

Write-Host "Generating $TotalScripts remediation packages..."

for ($i = 1; $i -le $TotalScripts; $i++) {

    $Number = "{0:D3}" -f $i

    $DetectionPath = Join-Path $DetectionFolder "Detection-$Number.ps1"
    $RemediationPath = Join-Path $RemediationFolder "Remediation-$Number.ps1"

    $DetectionContent = @"
# Detection script $Number
Write-Output "Compliant"
exit 0
"@

    $RemediationContent = @"
# Remediation script $Number
Write-Output "Remediation test $Number"
exit 0
"@

    [System.IO.File]::WriteAllText(
        $DetectionPath,
        $DetectionContent,
        [System.Text.UTF8Encoding]::new($false)
    )

    [System.IO.File]::WriteAllText(
        $RemediationPath,
        $RemediationContent,
        [System.Text.UTF8Encoding]::new($false)
    )
}

Write-Host "Generated $TotalScripts packages." -ForegroundColor Green

# ============================================================
# Retrieve existing remediation packages
# ============================================================

$ExistingScripts = @()

$Uri = "$GraphBase/deviceManagement/deviceHealthScripts?`$top=100"

do {

    $Response = Invoke-MgGraphRequest `
        -Method GET `
        -Uri $Uri

    $ExistingScripts += @($Response.value)

    $Uri = $Response.'@odata.nextLink'

} while ($Uri)

Write-Host "Existing remediation packages: $($ExistingScripts.Count)"

# ============================================================
# Import packages
# ============================================================

$Results = [System.Collections.Generic.List[object]]::new()

for ($i = 1; $i -le $TotalScripts; $i++) {

    $Number = "{0:D3}" -f $i

    $Name = "$Prefix-$Number"

    Write-Host "Processing $i / $TotalScripts : $Name"

    # Check existing package
    $Existing = $ExistingScripts |
        Where-Object { $_.displayName -eq $Name } |
        Select-Object -First 1

    if ($Existing) {

        Write-Host "Already exists - skipping." -ForegroundColor Yellow

        $Results.Add([PSCustomObject]@{
            Number = $i
            Name   = $Name
            Status = "AlreadyExists"
            Id     = $Existing.id
            Error  = ""
        })

        continue
    }

    $DetectionPath = Join-Path $DetectionFolder "Detection-$Number.ps1"
    $RemediationPath = Join-Path $RemediationFolder "Remediation-$Number.ps1"

    # Convert scripts to Base64
    $DetectionBase64 = [Convert]::ToBase64String(
        [System.IO.File]::ReadAllBytes($DetectionPath)
    )

    $RemediationBase64 = [Convert]::ToBase64String(
        [System.IO.File]::ReadAllBytes($RemediationPath)
    )

    # Graph request body
    $Body = @{
        "@odata.type" = "#microsoft.graph.deviceHealthScript"

        displayName = $Name

        description = "Automated test of Intune remediation package limit"

        publisher = $Publisher

        version = "1.0"

        detectionScriptContent = $DetectionBase64

        remediationScriptContent = $RemediationBase64

        runAsAccount = "system"

        enforceSignatureCheck = $false

        runAs32Bit = $false
    }

    try {

        $Json = $Body | ConvertTo-Json -Depth 10

        $Created = Invoke-MgGraphRequest `
            -Method POST `
            -Uri "$GraphBase/deviceManagement/deviceHealthScripts" `
            -Body $Json `
            -ContentType "application/json"

        Write-Host "CREATED: $Name" -ForegroundColor Green

        $Results.Add([PSCustomObject]@{
            Number = $i
            Name   = $Name
            Status = "Created"
            Id     = $Created.id
            Error  = ""
        })

    }
    catch {

        $ErrorMessage = $_.Exception.Message

        Write-Host "FAILED: $Name" -ForegroundColor Red
        Write-Host $ErrorMessage

        $Results.Add([PSCustomObject]@{
            Number = $i
            Name   = $Name
            Status = "Failed"
            Id     = ""
            Error  = $ErrorMessage
        })

        # Stop on first failure
        break
    }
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

$CreatedCount = @($Results | Where-Object Status -eq "Created").Count
$FailedCount = @($Results | Where-Object Status -eq "Failed").Count
$ExistingCount = @($Results | Where-Object Status -eq "AlreadyExists").Count

Write-Host ""
Write-Host "======================================"
Write-Host "INTUNE REMEDIATION LIMIT TEST RESULTS"
Write-Host "======================================"

Write-Host "Requested:       $TotalScripts"
Write-Host "Created:         $CreatedCount" -ForegroundColor Green
Write-Host "Already existed: $ExistingCount" -ForegroundColor Yellow
Write-Host "Failed:          $FailedCount" -ForegroundColor Red

Write-Host ""
Write-Host "Results exported to:"
Write-Host $LogFile
