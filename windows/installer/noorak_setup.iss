; Inno Setup Script for Noorak Desktop Beta (Windows x64)
; Parameters passed by CI (.github/workflows/windows-release.yml):
;   /DAppVersion=0.1.0-beta.1
;   /DBuildDir=build\windows\x64\runner\Release
;   /DOutputDir=.
;   /DOutputBaseFilename=Noorak-Desktop-desktop-v0.1.0-beta.1-setup-x64

#ifndef AppVersion
  #define AppVersion "0.1.0-beta.1"
#endif
#ifndef BuildDir
  #define BuildDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\build\windows\installer"
#endif
#ifndef OutputBaseFilename
  #define OutputBaseFilename "Noorak-Desktop-v" + AppVersion + "-setup-x64"
#endif

#define MyAppName "Noorak Beta"
#define MyAppPublisher "Ibrahim Nasser"
#define MyAppURL "https://noorak.vercel.app/"
#define MyAppExeName "islamic_app.exe"

[Setup]
AppId={{B7A2C1D4-8E3F-4B9A-9D5E-1C6F2A84E301}
AppName={#MyAppName}
AppVersion={#AppVersion}
AppVerName={#MyAppName} {#AppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={localappdata}\Programs\Noorak
DefaultGroupName=Noorak
DisableProgramGroupPage=yes
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseFilename}
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Excludes: "*.pdb,*.lib,*.exp"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
