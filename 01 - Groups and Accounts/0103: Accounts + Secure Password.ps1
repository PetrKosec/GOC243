# Connect to Microsoft Graph
Connect-MgGraph -Scopes @(
    "User.ReadWrite.All"
    "Domain.Read.All"
) -NoWelcome

# Tenant domain prompt
do {
    $TenantName = (Read-Host "Enter tenant name (without .onmicrosoft.com)").Trim()

    if ($TenantName -notmatch '^[a-zA-Z0-9-]+$') {
        Write-Host "ERROR: Invalid tenant name." -ForegroundColor Red
        $TenantName = $null
    }
} until ($TenantName)

$Domain = "$TenantName.onmicrosoft.com"

# Verify domain
$VerifiedDomain = Get-MgDomain -DomainId $Domain -ErrorAction Stop

if (-not $VerifiedDomain.IsVerified) {
    throw "Domain '$Domain' is not verified."
}

Write-Host "Selected domain: $Domain" -ForegroundColor Cyan

# Secure password generator
function New-SecurePassword {

    param(
        [int]$Length = 20
    )

    if ($Length -lt 12) {
        throw "Password length must be at least 12 characters."
    }

    $Upper   = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    $Lower   = "abcdefghijkmnopqrstuvwxyz"
    $Numbers = "23456789"
    $Special = "!@#%*-_"

    $All = $Upper + $Lower + $Numbers + $Special

    $PasswordChars = @(
        $Upper[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($Upper.Length)]
        $Lower[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($Lower.Length)]
        $Numbers[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($Numbers.Length)]
        $Special[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($Special.Length)]
    )

    for ($i = $PasswordChars.Count; $i -lt $Length; $i++) {
        $Index = [System.Security.Cryptography.RandomNumberGenerator]::GetInt32($All.Length)
        $PasswordChars += $All[$Index]
    }

    # Cryptographically secure shuffle
    for ($i = $PasswordChars.Count - 1; $i -gt 0; $i--) {
        $j = [System.Security.Cryptography.RandomNumberGenerator]::GetInt32($i + 1)

        $Temp = $PasswordChars[$i]
        $PasswordChars[$i] = $PasswordChars[$j]
        $PasswordChars[$j] = $Temp
    }

    return -join $PasswordChars
}

# Users configuration
$Users = @(
    @{
        DisplayName = "User-1"
        UserName = "User1"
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

# Store newly created credentials in memory
$CreatedUsers = @()

# Create users
foreach ($User in $Users) {

    $UPN = "$($User.UserName)@$Domain"

    try {

        # Check whether user exists
        $ExistingUser = Get-MgUser `
            -UserId $UPN `
            -ErrorAction Stop

        Write-Host "SKIPPED: $UPN already exists." -ForegroundColor Yellow
        continue

    }
    catch {

        if ($_.Exception.Message -notmatch '404|Request_ResourceNotFound') {
            Write-Host "ERROR checking ${UPN}: $($_.Exception.Message)" -ForegroundColor Red
            continue
        }
    }

    # Generate unique password
    $Password = New-SecurePassword -Length 20

    $PasswordProfile = @{
        Password = $Password
        ForceChangePasswordNextSignIn = $true
    }

    try {

        $NewUser = New-MgUser `
            -DisplayName $User.DisplayName `
            -UserPrincipalName $UPN `
            -MailNickname $User.MailNickname `
            -AccountEnabled:$true `
            -PasswordProfile $PasswordProfile `
            -ErrorAction Stop

        $CreatedUsers += [PSCustomObject]@{
            DisplayName = $User.DisplayName
            UserPrincipalName = $UPN
            Password = $Password
            ObjectId = $NewUser.Id
        }

        Write-Host "CREATED: $UPN" -ForegroundColor Green

    }
    catch {

        Write-Host "ERROR creating ${UPN}: $($_.Exception.Message)" -ForegroundColor Red

    }
    finally {
        $Password = $null
        $PasswordProfile = $null
    }
}

# Display newly created credentials
if ($CreatedUsers.Count -gt 0) {

    Write-Host "`nNewly created user credentials:" -ForegroundColor Cyan

    $CreatedUsers |
        Format-Table DisplayName, UserPrincipalName, Password -AutoSize

}
else {
    Write-Host "No new users were created." -ForegroundColor Yellow
}
