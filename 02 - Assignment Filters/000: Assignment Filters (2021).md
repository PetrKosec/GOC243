https://learn.microsoft.com/cs-cz/intune/fundamentals/filters/overview

#### Property (11 items)
- deviceName (Device name) = 1...3072 characters
  - StartsWith CLOUD
  
- manufacturer (Manufacturer)
  - (device.manufacturer -contains "Microsoft") -and (device.deviceCategory -notContains "Kiosk")
  - Equals Microsoft Corporation (device.manufacturer -eq „Microsoft Corporation“)

- model (Model)
  
- deviceCategory (Device category)
  - (device.deviceCategory -eq "Warehouse")

- osVersion (OS version)

- operatingSystemVersion (Operating System version)
  
- deviceOwnership (Ownership)
  - Personal
  - Corporate
  - Unknown
    
- enrollmentProfileName (Enrollment profile name)
- deviceTrustType (Microsoft Entra Join Type)
  - Azure AD joined - (device.deviceTrustType -eq "Azure AD joined")
  - Azure AD registered (device.deviceTrustType -eq "Azure AD registered")
  - Hybrid Azure AD joined (device.deviceTrustType -eq "Hybrid Azure AD joined")
  - Unknown - (device.deviceTrustType -eq "Unknown")
    
- operatingSystemSKU (Operating System SKU)
  - EnterpriseEval (Windows 10/11 Enterprise Evaluation (72))
  - Professional (Windows 10/11 Professional (48))
```
Get-WmiObject -Class Win32_OperatingSystem |select operatingsystemSKU
```

- cpuArchitecture (CPU Architecture)
  - amd64 (x64)
  - arm64
  - x86
  - Unknown

https://learn.microsoft.com/en-us/intune/fundamentals/filters/ref-device-properties?tabs=managed-device

#### Restrictions
- You can have up to 200 assignment filters for each tenant.
- Each assignment filter is limited to 3,072 characters.
- For managed devices, the devices must be enrolled in Intune.
- For managed apps, assignment filters apply to app protection policies and app configuration policies.
- They don't apply to other policies, like compliance or device configuration profiles.

#### Prerequisites
- Sign in as an Intune Administrator
