# MGA Windows Installer

`MGA.iss` packages the complete Flutter Windows release directory into a branded x64 setup executable with Start Menu integration, optional Desktop shortcut, upgrade support, and a registered uninstaller.

Build order:

1. Run `flutter build windows --release --build-name=1.0.1 --build-number=2`.
2. Compile `installer/MGA.iss` with Inno Setup 6.
3. Sign and timestamp the resulting installer before public distribution.

Output: `installer/output/MGA-Setup-1.0.1-x64.exe`.

The Windows CMake build bundles the Visual C++ runtime from the selected Visual Studio redistributable directory. The installer refuses to compile if the three core runtime DLLs are missing. Supported target: Windows 10 (1809 or later) / 11 x64; this is not a 32-bit Windows build.

Windows uses the Skia renderer instead of Impeller for driver compatibility. Startup displays a loading screen before preferences/database initialization, and reports errors or a 30-second timeout without deleting user data. On initialization failure, diagnostics are written to `%LOCALAPPDATA%/Maths Genius Academy/MGA/logs/startup.log` when writable. This does not catch native crashes or a GPU that cannot render a first frame.

Before broad distribution, verify on a clean Windows PC without development tools: offline installation, launch as a standard user, Number/Beads practice, audio, history, export, upgrade retaining history, and graphics on the affected PC. Local build/tests alone do not prove those machines work.

Do not publish an unsigned installer as a final public release. Inno Setup makes a professional installer, but it cannot remove Windows' **Unknown Publisher** or SmartScreen warnings. Those require a trusted Authenticode code-signing certificate or service. Add the Inno Setup `SignTool` configuration after obtaining the signing credential; never commit private certificate material or passwords.
