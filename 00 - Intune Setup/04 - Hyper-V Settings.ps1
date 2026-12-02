# Set enhanced Session Mode
Get-VMHost | fl -Property EnableEnhancedSessionMode
Set-VMhost -EnableEnhancedSessionMode $True
Set-VMhost -EnableEnhancedSessionMode $False

# Enable nested virtualization in Hyper-V
Set-VMProcessor -VMName GOC243-01 -ExposeVirtualizationExtensions $true 
