Connect-MgGraph -Scopes User.ReadWrite.All

$PasswordProfile = @{
    Password = "P@ssw0rd123!"
    ForceChangePasswordNextSignIn = $true
}

$Users = @(
    @{
        DisplayName = "GOC243-User-1"
        UserPrincipalName = "GOC2431-User1@firma.onmicrosoft.com"
        MailNickname = "GOC243-User-1"
    },
    @{
        DisplayName = "GOC243-User-2"
        UserPrincipalName = "GOC243-User-2@firma.onmicrosoft.com"
        MailNickname = "GOC243-User-2"
    },
    @{
        DisplayName = "GOC243-User-3"
        UserPrincipalName = "GOC243-User-3@firma.onmicrosoft.com"
        MailNickname = "GOC243-User-3"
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
