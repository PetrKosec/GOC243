$Path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU"

if (!(Test-Path $Path)) {
    New-Item -Path $Path -Force | Out-Null
}

# Načtení stávající MRUList
$MRU = (Get-ItemProperty -Path $Path -Name MRUList -ErrorAction SilentlyContinue).MRUList

if (-not $MRU) {
    $MRU = ""
}

# Najdi první volné písmeno
$Letters = "abcdefghijklmnopqrstuvwxyz".ToCharArray()

$Commands = @(
    "ms-settings:workplace"
    "regedit"
    "control"
    "notepad"
)

foreach ($Command in $Commands) {
    $Letter = ($Letters | Where-Object { $MRU -notmatch $_ })[0]

    New-ItemProperty `
        -Path $Path `
        -Name $Letter `
        -Value $Command `
        -PropertyType String `
        -Force | Out-Null

    $MRU = $Letter + $MRU
}

Set-ItemProperty `
    -Path $Path `
    -Name MRUList `
    -Value $MRU
