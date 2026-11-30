[Setup]
AppId=Guila.Relay
AppName=Relay
AppVersion={#AppVersion}
AppPublisher=Guila
DefaultDirName={autopf}\Relay
DefaultGroupName=Relay
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
MinVersion=10.0
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Files]
Source: "{#PayloadDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Relay"; Filename: "{app}\Open-Relay.cmd"; WorkingDir: "{app}"

[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -NonInteractive -Command ""$camera = '{autopf}\RelayCamera\relay-camera.exe'; if (Test-Path -LiteralPath $camera) {{ $p = Start-Process -FilePath $camera -ArgumentList '--remove' -WindowStyle Hidden -PassThru; if (!$p.WaitForExit(10000)) {{ Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }"""; Flags: runhidden waituntilterminated; RunOnceId: "RemoveRelayCameraForUser"
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File ""{app}\install.ps1"" -Uninstall"; Flags: runhidden waituntilterminated; RunOnceId: "UninstallRelayCameraProvider"

[Code]
function InitializeSetup(): Boolean;
var
  WindowsVersion: TWindowsVersion;
begin
  GetWindowsVersionEx(WindowsVersion);
  Result := (WindowsVersion.ProductType <> VER_NT_WORKSTATION) or
    (WindowsVersion.Build >= 22000);
  if not Result then
    SuppressibleMsgBox('Relay Camera requires Windows 11 x64.', mbError, MB_OK, IDOK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ExitCode: Integer;
begin
  if CurStep <> ssPostInstall then
    Exit;
  if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "' + ExpandConstant('{app}\install.ps1') + '"',
    ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, ExitCode) then
    RaiseException('Unable to start the Relay Camera setup.');
  if ExitCode <> 0 then
    RaiseException('Relay Camera setup failed with exit code ' + IntToStr(ExitCode) + '.');
end;
