#define MyAppName "MGA"
#define MyAppFullName "Maths Genius Academy"
#define MyAppVersion "1.0.1"
#define MyAppPublisher "Maths Genius Academy"
#define MyAppExeName "MGA.exe"

#if !FileExists("..\build\windows\x64\runner\Release\msvcp140.dll") || !FileExists("..\build\windows\x64\runner\Release\vcruntime140.dll") || !FileExists("..\build\windows\x64\runner\Release\vcruntime140_1.dll")
  #error Build the Windows release with its Visual C++ runtime DLLs before packaging.
#endif

[Setup]
AppId={{E2573E12-EF8E-4B7F-B188-7541092101F2}
AppName={#MyAppFullName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppFullName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\Maths Genius Academy\MGA
DefaultGroupName={#MyAppFullName}
DisableProgramGroupPage=yes
OutputDir=output
OutputBaseFilename=MGA-Setup-{#MyAppVersion}-x64
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
WizardImageFile=assets\wizard-large.bmp
WizardSmallImageFile=assets\wizard-small.bmp
WizardImageStretch=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
MinVersion=10.0.17763
VersionInfoVersion={#MyAppVersion}.0
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppFullName} Installer
VersionInfoProductName={#MyAppFullName}
VersionInfoProductVersion={#MyAppVersion}
ChangesAssociations=no
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppFullName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppFullName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppFullName}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Deliberately keep %APPDATA%\Maths Genius Academy\MGA so upgrades and
; reinstalls preserve practice history. The Privacy Policy documents how a
; user can remove this folder when complete deletion is intended.
Type: filesandordirs; Name: "{app}"
