; Instalador de Nexo Remote (Windows x64) - Inno Setup
; Empaqueta la carpeta portable compilada en un unico Setup.exe con marca Nexo.

#define MyAppName "Nexo Remote"
#ifndef MyAppVersion
  #define MyAppVersion "1.5.5"
#endif
#define MyAppPublisher "Nexo Media Group"
#define MyAppExeName "NexoRemote.exe"
; Carpeta con los archivos compilados (se pasa con /DSourceDir=... o usa el valor por defecto)
#ifndef SourceDir
  #define SourceDir "..\..\..\NexoRemote"
#endif

[Setup]
AppId={{35542301-6316-4CF1-A9DE-5B14C298F495}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\Nexo Remote
DefaultGroupName=Nexo Remote
DisableProgramGroupPage=yes
DisableDirPage=auto
OutputBaseFilename=NexoRemote-Setup-x64
OutputDir=.
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=setup.ico
WizardImageFile=banner.bmp
WizardSmallImageFile=small.bmp
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
PrivilegesRequired=admin

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "Crear un acceso directo en el escritorio"; GroupDescription: "Accesos directos adicionales:"

[Files]
; El ejecutable principal se instala renombrado a NexoRemote.exe
Source: "{#SourceDir}\rustdesk.exe"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Flags: ignoreversion
; El resto de la carpeta portable (dll, data, etc.), excepto el exe ya copiado
Source: "{#SourceDir}\*"; DestDir: "{app}"; Excludes: "rustdesk.exe"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Nexo Remote"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Desinstalar Nexo Remote"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Nexo Remote"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Ejecutar Nexo Remote ahora"; Flags: nowait postinstall skipifsilent
