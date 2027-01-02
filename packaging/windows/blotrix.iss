; Inno Setup script for the Blotrix Blood port (Windows x64).
; Build the binaries first (in blood/: blood build ...) into a .\dist\win folder, then:
;   iscc /DAppVersion=<version> packaging\windows\blotrix.iss
#ifndef AppVersion
#define AppVersion "0.1.4"
#endif
#define AppName "Blotrix"
#define AppPublisher "Coobyk"
#define AppExe "blotrix-ui.exe"

[Setup]
AppId={{6E2F4E2C-6C63-4C0B-8C28-4B9B0E5C1D77}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
OutputDir=..\..\dist
OutputBaseFilename=Blotrix-{#AppVersion}-windows-x64-setup
Compression=lzma
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"
Name: "addpath"; Description: "Add Blotrix to PATH"; GroupDescription: "Other:"

[Files]
Source: "..\..\dist\win\blotrix-ui.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\win\blotrix.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\win\blotrix-bt.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\win\blotrix-bt-seed.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\win\aria2c.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; WorkingDir: "{app}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Classes\magnet"; ValueType: string; ValueName: ""; ValueData: "URL:Magnet link"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\magnet"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\Classes\magnet\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKCU; Subkey: "Software\Classes\blotrix"; ValueType: string; ValueName: ""; ValueData: "URL:Blotrix link"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\blotrix"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\Classes\blotrix\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKCU; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}"; Check: NeedsAddPath(ExpandConstant('{app}')); Tasks: addpath

[Run]
Filename: "{app}\{#AppExe}"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent

[Code]
function NeedsAddPath(Param: string): boolean;
var
  OrigPath: string;
begin
  if not RegQueryStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', OrigPath) then
    Result := true
  else
    Result := Pos(';' + Param + ';', ';' + OrigPath + ';') = 0;
end;
