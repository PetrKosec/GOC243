# Task 1: Query managed devices using Graph PowerShell
Get-MgDeviceManagementManagedDevice | Select-Object DeviceName, OperatingSystem, ComplianceState, LastSyncDateTime

# Get devices running Windows
Get-MgDeviceManagementManagedDevice -Filter "operatingSystem eq 'Windows'" | Select-Object DeviceName, OperatingSystem

# Get non-compliant devices
Get-MgDeviceManagementManagedDevice -Filter "complianceState eq 'noncompliant'" | Select-Object DeviceName, ComplianceState

# Resolve the Pharmacy scope tag's numeric ID via the beta version
Get-MgBetaDeviceManagementRoleScopeTag
$GOCTag = Get-MgBetaDeviceManagementRoleScopeTag -Filter "displayName eq 'GOC243'"
if ($GOCTag) {
    Write-Output "GOC scope tag ID: $($GOCTag.id)"
} else {
    Write-Output "GOC scope tag not found - confirm it was created in Lab 01 Exercise 2 Task 6"
}

# List all device configuration profiles that include the GOC scope tag
Get-MgBetaDeviceManagementDeviceConfiguration -All |
    Where-Object { $_.roleScopeTagIds -contains $GOCTag.id } |
    Select-Object DisplayName, Id

# List all Settings Catalog configuration policies that include the GOC scope tag
Get-MgBetaDeviceManagementConfigurationPolicy -All |
    Where-Object { $_.roleScopeTagIds -contains $GOCTag.id } |
    Select-Object Name, Id

# List all compliance policies tagged Pharmacy
Get-MgBetaDeviceManagementDeviceCompliancePolicy -All |
    Where-Object { $_.roleScopeTagIds -contains $GOCTag.id } |
    Select-Object DisplayName, Id
