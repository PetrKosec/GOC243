$Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit\Favorites"

if (!(Test-Path $Path)) {
    New-Item -Path $Path -Force
}

New-ItemProperty `
    -Path $Path `
    -Name "Edge Policies" `
    -Value "Computer\HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge" `
    -PropertyType String `
    -Force
