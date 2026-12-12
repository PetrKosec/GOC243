# Intune Custom Compliance - TPM and Firewall
$ErrorActionPreference = 'Stop'
try {
    $tpm = Get-Tpm
    $tpmReady = [bool]($tpm.TpmPresent -and $tpm.TpmReady)
} catch { $tpmReady = $false }
try {
    $profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop)
    $firewallEnabled = [bool]($profiles.Count -eq 3 -and @($profiles | Where-Object { $_.Enabled -ne $true }).Count -eq 0)
} catch { $firewallEnabled = $false }
@{ TPMReady = $tpmReady; FirewallEnabled = $firewallEnabled } | ConvertTo-Json -Compress
