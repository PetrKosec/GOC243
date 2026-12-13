# Connect to Microsoft Graph
Connect-MgGraph -Scopes @(
    "Group.ReadWrite.All"
    "User.Read.All"
    "Domain.Read.All"
) -NoWelcome

$GraphBase = "https://graph.microsoft.com/v1.0"

# Tenant domain prompt
do {
    $TenantName = (Read-Host "Enter tenant name (without .onmicrosoft.com)").Trim()
} until ($TenantName -match '^[a-zA-Z0-9-]+$')

$Domain = "$TenantName.onmicrosoft.com"

# Verify domain
$VerifiedDomain = Get-MgDomain -DomainId $Domain -ErrorAction Stop

if (-not $VerifiedDomain.IsVerified) {
    throw "Domain '$Domain' is not verified."
}

# Group configuration
$GroupName = "SG-DYN-Users-1-3"
$Description = "Dynamic security group for User1, User2 and User3"
$MailNickname = "SG-DYN-Users-1-3"

# Dynamic membership rule
$MembershipRule = @"
(user.userPrincipalName -in [
    "User-1@$Domain",
    "User-2@$Domain",
    "User-3@$Domain"
])
"@

# Check existing group
$ExistingGroups = @(
    Get-MgGroup -All -Property Id,DisplayName,GroupTypes,MembershipRule |
    Where-Object { $_.DisplayName -eq $GroupName }
)

if ($ExistingGroups.Count -gt 1) {
    throw "Multiple groups found with name '$GroupName'."
}

if ($ExistingGroups.Count -eq 1) {

    $Group = $ExistingGroups[0]

    if ("DynamicMembership" -notin $Group.GroupTypes) {
        throw "Existing group '$GroupName' is not dynamic."
    }

    # Update existing group
    Update-MgGroup `
        -GroupId $Group.Id `
        -Description $Description `
        -MembershipRule $MembershipRule `
        -MembershipRuleProcessingState "On" `
        -ErrorAction Stop

    Write-Host "UPDATED: $GroupName" -ForegroundColor Yellow

}
else {

    # Create dynamic security group
    $Group = New-MgGroup `
        -DisplayName $GroupName `
        -Description $Description `
        -MailEnabled:$false `
        -MailNickname $MailNickname `
        -SecurityEnabled:$true `
        -GroupTypes @("DynamicMembership") `
        -MembershipRule $MembershipRule `
        -MembershipRuleProcessingState "On" `
        -ErrorAction Stop

    Write-Host "CREATED: $GroupName" -ForegroundColor Green
}

# Verify group
$Result = Get-MgGroup `
    -GroupId $Group.Id `
    -Property Id,DisplayName,MembershipRule,MembershipRuleProcessingState

$Result |
    Select-Object Id, DisplayName, MembershipRule, MembershipRuleProcessingState |
    Format-List
