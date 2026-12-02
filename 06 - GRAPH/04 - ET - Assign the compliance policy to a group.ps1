# Assign the compliance policy

# Get the policy ID
$policy = Get-MgDeviceManagementDeviceCompliancePolicy | Where-Object { $_.DisplayName -eq "GOC243 - Graph API - Windows Compliance Policy" }
$policyId = $policy.Id

# Get the target group ID
$group = Get-MgGroup -Filter "displayName eq 'dyn-Windows-Devices'"
$groupId = $group.Id

# Create the assignment JSON payload
$assignmentJson = @"
{
  "assignments": [
    {
      "target": {
        "@odata.type": "#microsoft.graph.groupAssignmentTarget",
        "groupId": "$groupId"
      }
    }
  ]
}
"@

# Assign the policy to the group
Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/deviceManagement/deviceCompliancePolicies/$policyId/assign" -Body $assignmentJson -ContentType "application/json"
