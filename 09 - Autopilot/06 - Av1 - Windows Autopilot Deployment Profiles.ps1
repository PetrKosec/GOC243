# Připojení k Microsoft Graph
Install-Module Microsoft.Graph -Scope CurrentUser

Connect-MgGraph -Scopes `
    DeviceManagementServiceConfig.ReadWrite.All, `
    DeviceManagementManagedDevices.ReadWrite.All

# Vytvoření Autopilot profilu

$ProfileName = "Autopilot User Driven"

$Body = @{
    "@odata.type" = "#microsoft.graph.azureADWindowsAutopilotDeploymentProfile"
    displayName = $ProfileName
    description = "Kosec Solutions, s.r.o."
    language = "cs-CZ"
    extractHardwareHash = $true

    outOfBoxExperienceSettings = @{
        "@odata.type" = "microsoft.graph.outOfBoxExperienceSettings"
        hidePrivacySettings = $true
        hideEULA = $true
        userType = "standard"
        deviceUsageType = "singleUser"
        skipKeyboardSelectionPage = $true
        hideEscapeLink = $true
    }

    enrollmentStatusScreenSettings = @{
        "@odata.type" = "microsoft.graph.windowsEnrollmentStatusScreenSettings"
        hideInstallationProgress = $false
        allowDeviceUseBeforeProfileAndAppInstallComplete = $false
        blockDeviceSetupRetryByUser = $false
        allowLogCollectionOnInstallFailure = $true
        installProgressTimeoutInMinutes = 60
    }
} | ConvertTo-Json -Depth 10

Invoke-MgGraphRequest `
    -Method POST `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeploymentProfiles" `
    -Body $Body `
    -ContentType "application/json"


# Ověření profilu
Invoke-MgGraphRequest `
    -Method GET `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeploymentProfiles"


#  Přiřazení profilu skupině


$ProfileId = "<ID_PROFILU>"
$GroupId   = "<ID_SKUPINY>"

$Assignment = @{
    target = @{
        "@odata.type" = "#microsoft.graph.groupAssignmentTarget"
        groupId = $GroupId
    }
} | ConvertTo-Json

Invoke-MgGraphRequest `
    -Method POST `
    -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeploymentProfiles/$ProfileId/assignments" `
    -Body $Assignment `
    -ContentType "application/json"


