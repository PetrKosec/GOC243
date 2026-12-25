Microsoft PowerShell Core

	- Automatically update
		- Program (system)
		- Scope tags
		- Supersedence
			- Windows catalog app (Win32)
			- Windows Auto Update Catalog app
		- Assignment
	
	- Update with supersedence (10+1) = Windows catalog app (Win32)
		- Program
		- Requirements
		- Detection rules
		- Scope tags
		- Supersedence
	
		○ "%SystemRoot%\System32\msiexec.exe" /i "PowerShell-7.6.6-win-x64.msi" /qn
		○ "%SystemRoot%\System32\msiexec.exe" /X {B1A9B37E-00B6-4BFD-A439-3120FE4F766E} /qn
		
		○ %ProgramFiles%\PowerShell\7¨
			§ pwsh.exe
			§ String Equals 7.6.6.500
		○ HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{B1A9B37E-00B6-4BFD-A439-3120FE4F766E}
			§ DisplayVersion (String comparison) = 7.6.6.0

Citrix Workspace app 26.3.11.10

Update method
	- Automatically update
	- Update with supersedence

/silent /noreboot



IntuneWinAppUtil.exe -c TestApp -s Chrome.msi -o Output
