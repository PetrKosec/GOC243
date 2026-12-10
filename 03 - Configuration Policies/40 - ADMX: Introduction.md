There are some limits:

	• A maximum of 20 ADMX files can be uploaded. Each file must be 1 MB or smaller.
	• For each ADMX file, only one ADML file can be uploaded.
	• Each ADMX file supports one language.
	• Only en-us ADML files are supported.

For example, to import Mozilla Firefox ADMX and ADML files, you:

- Import the mozilla.admx and mozilla.adml files. Make sure the status shows Available.
- Import the firefox.admx and firefox.adml files.
- If you upload firefox.admx before mozilla.adml, then the import fails.

To see if your ADMX has a dependency, open the ADMX file in a text editor, go to the policyNamespaces node, and look for using prefix. Any dependencies are listed.

In the following example, thekerberos.admx file requires the Windows.admx file:
```
<policyNamespaces>
    <target prefix="kerberos" namespace="Microsoft.Policies.Kerberos" />
    <using prefix="windows" namespace="Microsoft.Policies.Windows" />
  </policyNamespaces>
```
ADMX settings that are built into Windows (located in the C:\Windows\PolicyDefinitions folder) are enabled through configuration service providers (CSPs).


Chrome:
```
<using namespace="Microsoft.Policies.Windows" prefix="windows"/>
```
Graph PowerShell
Get-MgDeviceManagementGroupPolicyUploadedDefinitionFile
