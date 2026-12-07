$Sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq "EMSPREMIUM"

Get-MgUser -Filter "startswith(userPrincipalName,'testuser')" |
ForEach-Object {
    Set-MgUserLicense `
        -UserId $_.Id `
        -AddLicenses @{SkuId = $Sku.SkuId} `
        -RemoveLicenses @()
}
