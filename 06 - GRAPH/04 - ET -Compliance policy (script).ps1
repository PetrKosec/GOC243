$compliancePolicyJson = @"
{
  "@odata.type": "#microsoft.graph.windows10CompliancePolicy",
  "displayName": "GOC243 - Graph API - Windows Compliance Policy",
  "description": "Compliance policy created via Microsoft Graph PowerShell",
  "passwordRequired": true,
  "passwordBlockSimple": true,
  "passwordMinimumLength": 8,
  "passwordRequiredType": "alphanumeric",
  "osMinimumVersion": "10.0.26100",
  "bitLockerEnabled": true,
  "secureBootEnabled": true,
  "codeIntegrityEnabled": true,
  "storageRequireEncryption": true,
  "scheduledActionsForRule": [
    {
      "ruleName": "PasswordRequired",
      "scheduledActionConfigurations": [
        {
          "actionType": "block",
          "gracePeriodHours": 0,
          "notificationTemplateId": "",
          "notificationMessageCCList": []
        }
      ]
    }
  ]
}
"@

# Create the policy using the Graph API
Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/deviceManagement/deviceCompliancePolicies" -Body $compliancePolicyJson -ContentType "application/json"

# Verify the policy was created
Get-MgDeviceManagementDeviceCompliancePolicy | Where-Object { $_.DisplayName -eq "GOC243 - Graph API - Windows Compliance Policy" } | Select-Object DisplayName, Description, Id
