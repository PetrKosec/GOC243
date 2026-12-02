# Task 1: Create detection and remediation scripts

# On CLOUD01, create a folder for remediation scripts
New-Item -Path "C:\LabScripts\Remediations" -ItemType Directory -Force

# Create the detection script (Detect-StaleWindowsUpdateCache.ps1):
@"
# Detection script: Check for Windows Update cache files older than 30 days
`$updateCachePath = "C:\Windows\SoftwareDistribution\Download"
`$oldFiles = Get-ChildItem -Path `$updateCachePath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { `$_.LastWriteTime -lt (Get-Date).AddDays(-30) }

if (`$oldFiles.Count -gt 0) {
    Write-Output "Found `$(`$oldFiles.Count) stale Windows Update cache files"
    exit 1  # Issue detected
} else {
    Write-Output "Windows Update cache is clean"
    exit 0  # Compliant
}
"@ | Out-File -FilePath "C:\LabScripts\Remediations\Detect-StaleWindowsUpdateCache.ps1" -Encoding UTF8

# Create the remediation script (Remediate-StaleWindowsUpdateCache.ps1):
@"
# Remediation script: Clear stale Windows Update cache files
`$updateCachePath = "C:\Windows\SoftwareDistribution\Download"
try {
    Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path `$updateCachePath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { `$_.LastWriteTime -lt (Get-Date).AddDays(-30) } | Remove-Item -Force -ErrorAction SilentlyContinue
    Start-Service -Name wuauserv -ErrorAction SilentlyContinue
    Write-Output "Stale Windows Update cache cleared"
    exit 0  # Success
} catch {
    Write-Error "Failed to clear Windows Update cache: `$_"
    exit 1  # Failure
}
"@ | Out-File -FilePath "C:\LabScripts\Remediations\Remediate-StaleWindowsUpdateCache.ps1" -Encoding UTF8

