Program:
```
"VSCodeSetup-x64-1.103.1.exe" /VERYSILENT /NORESTART /MERGETASKS=!runcode
"%ProgramFiles%\Microsoft VS Code\unins000.exe" /VERYSILENT
```
Detection rules:
```
%ProgramFiles%\Microsoft VS Code Code.exe
String (version)
Greater than or equal to: 1.103.1.0
Associated with a 32-bit app on 64-bit clients: No
Report: Yes
```
