#### Exercise 1: Install the Microsoft Graph PowerShell (CLOUD01)
Task 1: Install the Microsoft Graph PowerShell SDK
```
Install-Module Microsoft.Graph -Scope AllUsers -Force
Install-Module Microsoft.Graph.Beta -Scope AllUsers -Force
```
Verify the installation
```
Get-Module -Name Microsoft.Graph.* -ListAvailable
```
Task 2: Register an application for unattended automation
- App registrations: New Registration
- Support account types: Single tenant only
- Redirect URI: Leave blank

- Application (client) ID: copy this value
- Directory (tenant) ID: copy this value

Task 3: Grant API permissions to the application
- API permissions: Add a permission
- Request API: Microsoft Graph
  - DeviceManagementManagedDevices.Read.All (read device information)
  - DeviceManagementRBAC.Read.All (read Intune role-based access control data)
  - DeviceManagementConfiguration.ReadWrite.All (read/write configuration policies)
  - DeviceManagementApps.ReadWrite.All (read/write applications)
  - Group.Read.All (read directory groups — required by Get-MgGroup)
- Grant admin consent for...

Task 4: Create a client secret
- Certificates & secrets: New client secret
  - Description: Automation secret for PowerShell scripts
  - Expires: 6 months
  - Save the secret securely: Azure Key Vault
 
Task 5: Authenticate with Microsoft Graph using application credentials (CLOUD01)
- Create a folder for automation scripts
````
New-Item -Path "C:\LabScripts" -ItemType Directory -Force
````
- Create and save the authentication script to C:\LabScripts\Connect-GraphApp.ps1. First replace <Your Tenant ID>, <Your Application (client) ID>, and <Your Client Secret> between the single quotes with the values you copied earlier, then run the following to write the file:
```
@'
$tenantId = "<Your Tenant ID>"
$clientId = "<Your Application (client) ID>"
$clientSecret = "<Your Client Secret>"

# Convert client secret to secure string
$secureSecret = ConvertTo-SecureString $clientSecret -AsPlainText -Force

# Create credential object
$credential = New-Object System.Management.Automation.PSCredential ($clientId, $secureSecret)

# Connect to Microsoft Graph
Connect-MgGraph -TenantId $tenantId -ClientSecretCredential $credential

# Verify connection
Get-MgContext
'@ | Out-File -FilePath "C:\LabScripts\Connect-GraphApp.ps1" -Encoding UTF8
```
