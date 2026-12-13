$Sku = Get-MgSubscribedSku | Where-Object SkuPartNumber -eq "EMSPREMIUM"

Get-MgUser -Filter "startswith(userPrincipalName,'User')" |
ForEach-Object {
    Set-MgUserLicense `
        -UserId $_.Id `
        -AddLicenses @{SkuId = $Sku.SkuId} `
        -RemoveLicenses @()
}
