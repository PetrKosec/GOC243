Connect-MgGraph -Scopes User.ReadWrite.All

$PasswordProfile = @{
    Password = "Skola.123"
    ForceChangePasswordNextSignIn = $true
}

$Users = @(
    @{
        DisplayName = "User-1"
        UserPrincipalName = "User1@firma.onmicrosoft.com"
        MailNickname = "User-1"
    },
    @{
        DisplayName = "User-2"
        UserPrincipalName = "User-2@firma.onmicrosoft.com"
        MailNickname = "User-2"
    },
    @{
        DisplayName = "User-3"
        UserPrincipalName = "User-3@firma.onmicrosoft.com"
        MailNickname = "User-3"
    },
    @{
        DisplayName = "Tier-1"
        UserPrincipalName = "Tier-1@firma.onmicrosoft.com"
        MailNickname = "Tier-1"
    },
    @{
        DisplayName = "Tier-2"
        UserPrincipalName = "Tier-2@firma.onmicrosoft.com"
        MailNickname = "Tier-2"
    },
    @{
        DisplayName = "L1"
        UserPrincipalName = "L1@firma.onmicrosoft.com"
        MailNickname = "L1"
    },
    @{
        DisplayName = "L2"
        UserPrincipalName = "L2@firma.onmicrosoft.com"
        MailNickname = "L2"
    },
    @{
        DisplayName = "DEM-1"
        UserPrincipalName = "DEM-1@firma.onmicrosoft.com"
        MailNickname = "DEM-1"
    }
)

foreach ($User in $Users) {
    New-MgUser `
        -DisplayName $User.DisplayName `
        -UserPrincipalName $User.UserPrincipalName `
        -MailNickname $User.MailNickname `
        -AccountEnabled `
        -PasswordProfile $PasswordProfile
}
