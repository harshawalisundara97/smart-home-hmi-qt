; Inno Setup script: builds CompassSmartHome-Setup.exe from the windeployqt output.
#define AppName "Compass Smart Home"
#define AppVersion "1.0"
#define AppExe "SmartHomeHMI.exe"

[Setup]
AppId={{6C3F2B8E-6A43-4C3B-9D5E-3C0A7E1F2B91}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Compass Digital
DefaultDirName={autopf}\Compass Smart Home
DefaultGroupName=Compass Smart Home
OutputDir=..\dist
OutputBaseFilename=CompassSmartHome-Setup
SetupIconFile=app.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "..\deploy\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent
