# PS
$Filename = Get-WmiObject win32_bios | select Serialnumber -ExpandProperty Serialnumber
Install-PackageProvider -Name NuGet -Force
Set-ExecutionPolicy -ExecutionPolicy Unrestricted
Install-Script get-windowsautopilotinfo -Force -Confirm:$false
Get-WindowsAutoPilotInfo.ps1 -OutputFile ((Get-WmiObject win32_bios).SerialNumber+".csv")

### CMD
powershell.exe -executionpolicy unrestricted -file getap.ps1

### Autopilot Dynamic Groups
(device.devicePhysicalIds -any ( _ -contains "[ZTDID]" ))
(device.devicePhysicalIds -any ( _ -eq "[OrderID]:office Praha" ))
