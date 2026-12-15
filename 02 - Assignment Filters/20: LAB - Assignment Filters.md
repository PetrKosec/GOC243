### Use case: Assignment Filters (20 minutes)

- All Virtual Machines (Microsoft)
  -   Filter Name: All Virtual Machunes
  -   Description: GOC243
  -   Platform: Windows 10 and later
  -   Rule syntax: (device.model -contains "Virtual Machine")
  -   Scope tags: Tear 1, Default

- All Windows 11 25H2 (10.0.26200)
```
(device.osVersion -contains "10.0.26200")
```
- All Windows 11 26H2 (10.0.26300)
```
(device.osVersion -contains "10.0.26300")
```
- All Corporate Devices
- EntraID joined devices

### Practice: Common rules

```
(device.deviceOwnership -eq "Corporate")

(device.trustType -eq "Azure AD Joined") and (device.deviceOwnership -eq "Corporate")

(device.deviceCategory -eq "IT")

(device.deviceCategory -eq "Finance")

(device.enrollmentProfileName -eq "Autopilot-Standard")

(device.manufacturer -eq "Dell Inc.")

(device.model -contains "Latitude")
```
