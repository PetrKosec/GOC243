#### Microsoft Store app (new)
- Company Portal (UWP - per All Users)
- PowerShell
- Visual Studio Code
- Microsoft PC Manager

Varianta 1: Download MSIX Apps
```
https://apps.microsoft.com

https://store.rg-adguard.net
https://msft-store.tplant.com.au/

https://github.com/maxbakhub/winposh/blob/main/WindowsDesktopManagement/Download-AppxPackage.ps1

Download-AppxPackage "https://apps.microsoft.com/detail/9NKSQGP7F2NH" "$ENV:USERPROFILE\Desktop
Add-AppxPackage -Path .\MicrosoftWhiteboard.msixbundle
```
Varianta 2: Winget
```
WinGet --version
WinGet upgrade winget
Winget search --name Calculator

winget download "Company Portal" --source msstore

winget search Whiteboard
winget show 9NKSQGP7F2NH

WinGet install wingetcreate
wingetcreate -?

Winget download --name "Windows Calculator" -s msstore --authentication-mode interactive
Winget download Calculator -s msstore --authentication-mode interactive

winget install Microsoft.Whiteboard
winget download Microsoft.Whiteboard
https://github.com/atom/atom/releases/download/v1.60.0/AtomSetup-x64.exe
```
