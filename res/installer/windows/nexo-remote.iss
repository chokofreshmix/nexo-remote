; Instalador de Nexo Remote (Windows x64) - Inno Setup
; Empaqueta la carpeta portable compilada en un unico Setup.exe con marca Nexo
; e instala el servicio de Windows para que el equipo quede en linea y
; disponible de forma desatendida (tambien tras reiniciar).

#define MyAppName "Nexo Remote"
#ifndef MyAppVersion
  #define MyAppVersion "1.5.5"
#endif
#define MyAppPublisher "Nexo Media Group"
#define MyAppExeName "NexoRemote.exe"
; Contrasena que se pide para desinstalar (protege contra que un tercero la quite).
; Se puede cambiar al compilar con /DUninstallPassword=...
#ifndef UninstallPassword
  #define UninstallPassword "NexoAdmin"
#endif
; Carpeta con los archivos compilados (se pasa con /DSourceDir=... o usa el valor por defecto)
#ifndef SourceDir
  #define SourceDir "..\..\..\NexoRemote"
#endif

[Setup]
AppId={{35542301-6316-4CF1-A9DE-5B14C298F495}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
; La carpeta interna se llama "NexoRemote" (sin espacio) para que coincida con la
; ruta que espera el propio programa al registrar el servicio de Windows. Todo lo
; que ve el usuario (accesos directos, menu, Agregar o quitar programas) dice
; "Nexo Remote".
DefaultDirName={autopf}\NexoRemote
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
CloseApplications=yes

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
; Instala y arranca el servicio de Windows: el equipo queda en linea solo y con
; acceso desatendido, sin tener que activarlo a mano en Ajustes. Se ejecuta
; elevado (el instalador ya corre como administrador) y se espera a que termine.
Filename: "{app}\{#MyAppExeName}"; Parameters: "--install-service"; StatusMsg: "Instalando el servicio de Nexo Remote..."; Flags: runhidden waituntilterminated
; El servicio se reinicia solo si alguien lo detiene o falla (acceso desatendido robusto).
Filename: "{sys}\sc.exe"; Parameters: "failure NexoRemote reset= 0 actions= restart/5000/restart/5000/restart/5000"; Flags: runhidden waituntilterminated
; Abrir Nexo Remote al terminar (opcional, solo en instalacion interactiva)
Filename: "{app}\{#MyAppExeName}"; Description: "Ejecutar Nexo Remote ahora"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Detiene y elimina el servicio antes de borrar los archivos.
Filename: "{app}\{#MyAppExeName}"; Parameters: "--uninstall-service"; Flags: runhidden waituntilterminated; RunOnceId: "NexoUninstallService"

[Code]
// Protege la desinstalacion: pide una contrasena de administrador antes de
// continuar. (La desinstalacion ya requiere permisos de administrador por UAC.)
// Nota: no es a prueba de un administrador decidido del equipo, pero evita que
// un tercero la quite "asi por asi".
// Inno Setup no tiene InputQuery; se arma un dialogo propio con un campo
// de contrasena.
function AskUninstallPassword(var Pwd: String): Boolean;
var
  Form: TSetupForm;
  Lbl: TNewStaticText;
  Edit: TPasswordEdit;
  OkBtn, CancelBtn: TNewButton;
begin
  Result := False;
  Form := CreateCustomForm();
  try
    Form.Caption := 'Nexo Remote';
    Form.ClientWidth := ScaleX(360);
    Form.ClientHeight := ScaleY(132);
    Form.Position := poScreenCenter;

    Lbl := TNewStaticText.Create(Form);
    Lbl.Parent := Form;
    Lbl.Left := ScaleX(12);
    Lbl.Top := ScaleY(12);
    Lbl.Width := ScaleX(336);
    Lbl.AutoSize := False;
    Lbl.WordWrap := True;
    Lbl.Height := ScaleY(40);
    Lbl.Caption := 'Introduce la contrasena de administrador para desinstalar Nexo Remote:';

    Edit := TPasswordEdit.Create(Form);
    Edit.Parent := Form;
    Edit.Left := ScaleX(12);
    Edit.Top := ScaleY(58);
    Edit.Width := ScaleX(336);

    OkBtn := TNewButton.Create(Form);
    OkBtn.Parent := Form;
    OkBtn.Caption := 'Aceptar';
    OkBtn.ModalResult := mrOk;
    OkBtn.Default := True;
    OkBtn.Left := ScaleX(192);
    OkBtn.Top := ScaleY(94);
    OkBtn.Width := ScaleX(75);

    CancelBtn := TNewButton.Create(Form);
    CancelBtn.Parent := Form;
    CancelBtn.Caption := 'Cancelar';
    CancelBtn.ModalResult := mrCancel;
    CancelBtn.Cancel := True;
    CancelBtn.Left := ScaleX(273);
    CancelBtn.Top := ScaleY(94);
    CancelBtn.Width := ScaleX(75);

    if Form.ShowModal() = mrOk then
    begin
      Pwd := Edit.Text;
      Result := True;
    end;
  finally
    Form.Free();
  end;
end;

function InitializeUninstall(): Boolean;
var
  Pwd: String;
begin
  Result := False;
  if AskUninstallPassword(Pwd) then
  begin
    if Pwd = '{#UninstallPassword}' then
      Result := True
    else
      MsgBox('Contrasena incorrecta. Se cancela la desinstalacion.', mbError, MB_OK);
  end;
end;
