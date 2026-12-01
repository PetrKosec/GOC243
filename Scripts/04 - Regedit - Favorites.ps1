$Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit\Favorites"

if (!(Test-Path $Path)) {
    New-Item -Path $Path -Force | Out-Null
}

$Favorites = @{
    "Edge Policies" = "Computer\HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Edge"
    "BitLocker"     = "Computer\HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\FVE"
    "SearchBox Taskbar Mode"= "Computer\HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Search"
}

foreach ($Name in $Favorites.Keys) {
    New-ItemProperty `
        -Path $Path `
        -Name $Name `
        -Value $Favorites[$Name] `
        -PropertyType String `
        -Force | Out-Null
}
