### Intune App Control (Endpoint Security)
- Windows Application Contol CSP
- App Control Wizard (WDAC)

- Default policies: C:\Windows\schemas\CodeIntegrity\ExamplePolicies

```
$Template = "$env:windir\schemas\CodeIntegrity\ExamplePolicies\DefaultWindows_Audit.xml"
$PolicyXML = "C:\Temp\MojePolitika.xml"
New-Item -ItemType Directory -Path "C:\Temp" -Force
Copy-Item -Path $Template -Destination $PolicyXML
```
```
Set-CIPolicyIdInfo -FilePath $PolicyXML -PolicyName "Firemni Base Policy" -ResetPolicyID
Set-RuleOption -FilePath $PolicyXML -Option 13 # Povolí Managed Installer
Set-RuleOption -FilePath $PolicyXML -Option 3  # Ponechá Audit Mode (pro ostrý provoz odeberte pomocí -Delete)
```
