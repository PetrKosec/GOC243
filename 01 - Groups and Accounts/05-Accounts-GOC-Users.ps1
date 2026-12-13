# Connect to Microsoft Graph
Connect-MgGraph -Scopes "User.ReadWrite.All"

# Tenant domain prompt
do {
    $TenantName = (Read-Host "Enter tenant name (without .onmicrosoft.com)").Trim()

    if ($TenantName -notmatch '^[a-zA-Z0-9-]+$') {
        Write-Host "ERROR: Invalid tenant name." -ForegroundColor Red
        $TenantName = $null
    }
} until ($TenantName)

$Domain = "$TenantName.onmicrosoft.com"

Write-Host "Selected domain: $Domain" -ForegroundColor Cyan

# Password configuration
$PasswordProfile = @{
    Password = "Skola.123"
    ForceChangePasswordNextSignIn = $true
}

# Users configuration
$Users = @(
    @{
        DisplayName = "User-1"
        UserName = "User-1"
        MailNickname = "User-1"
    },
    @{
        DisplayName = "User-2"
        UserName = "User-2"
        MailNickname = "User-2"
    },
    @{
        DisplayName = "User-3"
        UserName = "User-3"
        MailNickname = "User-3"
    },
    @{
        DisplayName = "Tier-1"
        UserName = "Tier-1"
        MailNickname = "Tier-1"
    },
    @{
        DisplayName = "Tier-2"
        UserName = "Tier-2"
        MailNickname = "Tier-2"
    },
    @{
        DisplayName = "L1"
        UserName = "L1"
        MailNickname = "L1"
    },
    @{
        DisplayName = "L2"
        UserName = "L2"
        MailNickname = "L2"
    },
    @{
        DisplayName = "DEM-1"
        UserName = "DEM-1"
        MailNickname = "DEM-1"
    }
)

# Create users
foreach ($User in $Users) {

    $UPN = "$($User.UserName)@$Domain"

    try {

        # Check whether user already exists
        $ExistingUser = Get-MgUser `
            -UserId $UPN `
            -ErrorAction Stop

        Write-Host "SKIPPED: $UPN already exists." -ForegroundColor Yellow
        continue

    }
    catch {
        # Continue only when user was not found
        if ($_.Exception.Message -notmatch '404|Request_ResourceNotFound') {
            Write-Host "ERROR checking $UPN : $($_.Exception.Message)" -ForegroundColor Red
            continue
        }
    }

    try {

        # Create user
        $NewUser = New-MgUser `
            -DisplayName $User.DisplayName `
            -UserPrincipalName $UPN `
            -MailNickname $User.MailNickname `
            -AccountEnabled:$true `
            -PasswordProfile $PasswordProfile `
            -ErrorAction Stop

        Write-Host "CREATED: $UPN (ID: $($NewUser.Id))" -ForegroundColor Green

    }
    catch {
        Write-Host "ERROR creating $UPN : $($_.Exception.Message)" -ForegroundColor Red
    }
}
