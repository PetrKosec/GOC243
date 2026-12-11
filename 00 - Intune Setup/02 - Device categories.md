https://learn.microsoft.com/en-us/intune/device-management/create-device-categories

Platforms: Android, iOS/iPadOS, macOS, Windows
Role: Intune Administrator

Step 1: Create device category in Intune
```
US-NYC
CZ-PRG
Wave-1
Wave-2
Wave-3
LAB
Pilot
Production
VIP
Tear-1
Tear-2
Tear-3
```
Step 2: Create Microsoft Entra security groups
```
device.deviceCategory -eq "US-NYC"
device.deviceCategory -eq "CZ-PRG"
device.deviceCategory -eq "Wave-1"
device.deviceCategory -eq "Wave-2"
device.deviceCategory -eq "Wave-3"
device.deviceCategory -eq "LAB"
device.deviceCategory -eq "Pilot"
device.deviceCategory -eq "Production"
device.deviceCategory -eq "VIP"
device.deviceCategory -eq "Tear-1"
device.deviceCategory -eq "Tear-2"
device.deviceCategory -eq "Tear-3"
```
Tip: Assignment filter - deviceCategory (Device category)
```
(device.deviceCategory -eq "Tear-1")
(device.deviceCategory -eq "Tear-2")
(device.deviceCategory -eq "Tear-3")
```
