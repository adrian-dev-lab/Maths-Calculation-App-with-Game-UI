# MGA Windows Privacy and Direct Distribution

MGA stores profile settings and practice history locally under `%APPDATA%\Maths Genius Academy\MGA`. The Windows installer and uninstaller must not upload this information. The uninstaller should preserve practice data during ordinary upgrades and clearly document this folder so users can remove it when complete deletion is intended.

For professional distribution outside Microsoft Store, ship a branded installer rather than the raw Flutter release folder. The installer should include:

- MGA name, mascot icon, publisher, and version metadata;
- a standard install wizard and license/privacy links;
- Start Menu and optional Desktop shortcuts;
- correct Visual C++ runtime handling;
- a registered Windows uninstaller;
- upgrade support that preserves user history unless the user asks to remove it;
- an optional explicit removal path for retained user data; and
- Authenticode signing and timestamping for public releases.

The Flutter `MGA.exe` cannot run by itself: the adjacent DLLs and `data` directory are part of the application. A professional installer must package the complete release directory.

Without a trusted code-signing certificate, Windows can display **Unknown Publisher** and Microsoft Defender SmartScreen warnings even when the installer is technically correct. A self-signed certificate is suitable only for development or devices where the certificate is manually trusted. Public direct distribution should use a trusted code-signing service or certificate.
