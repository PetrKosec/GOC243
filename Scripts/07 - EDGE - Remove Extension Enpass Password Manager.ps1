# Remove Installed Extension: Enpass Password Manager
 $ExtensionId = "mliehcloacfoicbanjhhnlimealolgoi"

$UserDataPath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data"

if (Test-Path $UserDataPath) {

    Get-ChildItem $UserDataPath -Directory | Where-Object {
        $_.Name -eq "Default" -or $_.Name -like "Profile*"
    } | ForEach-Object {

        $ExtensionPath = Join-Path $_.FullName "Extensions\$ExtensionId"

        if (Test-Path $ExtensionPath) {
            Write-Output "Removing Enpass from profile $($_.Name)"
            Remove-Item $ExtensionPath -Recurse -Force
        }
    }
} 
