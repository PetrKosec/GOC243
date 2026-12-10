EnableAgilityPostEnrollment je nastavení Windows Autopilot / Enrollment Status Page (ESP), které po dokončení registrace zařízení do Intune povolí tzv. Enrollment Agility.

Prakticky to znamená, že:

- Uživatel se může dostat na plochu dříve.
- Některé aplikace, skripty a politiky se mohou dokončit až po přihlášení na pozadí.
- Snižuje se počet případů, kdy zařízení zůstane dlouho viset na ESP obrazovce.

Microsoft toto používá jako součást modernizace Autopilotu pro rychlejší onboarding nových zařízení.

Kdy je vhodné zapnout
```
✅ Zařízení nepotřebuje mít všechno nainstalováno před prvním přihlášením.
✅ Máš velké množství Win32 aplikací a ESP bývá pomalé.
✅ Chceš zkrátit dobu nasazení zařízení.
```
Kdy může být problém
```
❌ Pokud vyžaduješ, aby byly určité aplikace nebo konfigurace 100 % hotové před prvním přihlášením uživatele.
❌ Pokud máš skripty nebo aplikace, na kterých závisí první spuštění uživatelského prostředí.
```
Ověření na zařízení

Po aplikaci politiky můžeš zkontrolovat registr:

HKLM\SOFTWARE\Microsoft\Enrollments

a logy:

Applications and Services Logs
 └ Microsoft
    └ Windows
       └ DeviceManagement-Enterprise-Diagnostics-Provider
