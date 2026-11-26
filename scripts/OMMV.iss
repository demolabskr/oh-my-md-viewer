; OMMV 설치 파일 (Inno Setup 6).
;
; 만드는 법:
;   1) nsh package --target windows            (.nsh\out\OMMV 생성)
;   2) ISCC.exe scripts\OMMV.iss               (release\OMMV-Setup-<버전>.exe 생성)
;
; 사용자 단위 설치라 관리자 권한이 필요 없다. .md 연결 프로그램 목록에 OMMV 를 추가하고
; (다른 프로그램의 항목은 건드리지 않는다), 시작 메뉴 바로가기와 '설치된 앱' 제거 항목을 만든다.

#define AppName "OMMV"
#define AppVersion "2.0.0"
#define Root SourcePath + ".."
#define ProgId "OMMV.Markdown"

[Setup]
AppId={{6F1B0C52-8E0B-4D0B-9C3E-4F6C1A7B2D91}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=demolabskr
AppPublisherURL=https://github.com/demolabskr/oh-my-md-viewer
AppSupportURL=https://github.com/demolabskr/oh-my-md-viewer/issues
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputDir={#Root}\release
OutputBaseFilename={#AppName}-Setup-{#AppVersion}
SetupIconFile={#Root}\build\icon.ico
UninstallDisplayIcon={app}\OMMV.exe
LicenseFile={#Root}\LICENSE
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ChangesAssociations=yes
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"

[Tasks]
Name: "desktopicon"; Description: "바탕화면에 바로가기 만들기"; GroupDescription: "추가 작업:"; Flags: unchecked

[Files]
Source: "{#Root}\.nsh\out\OMMV\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\OMMV.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\OMMV.exe"; Tasks: desktopicon

[Registry]
; 파일 형식과 열기 명령
Root: HKCU; Subkey: "Software\Classes\{#ProgId}"; ValueType: string; ValueName: ""; ValueData: "Markdown Document"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\{#ProgId}\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: """{app}\OMMV.exe"",0"
Root: HKCU; Subkey: "Software\Classes\{#ProgId}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\OMMV.exe"" ""%1"""
; 응용 프로그램 이름 (연결 프로그램 목록에 'OMMV' 로 보이게)
Root: HKCU; Subkey: "Software\Classes\Applications\OMMV.exe"; ValueType: string; ValueName: "FriendlyAppName"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\Applications\OMMV.exe\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\OMMV.exe"" ""%1"""
; 연결 프로그램 목록에 추가 (다른 프로그램의 항목은 그대로 두고 값만 더한다. 'none' 형식은 이름 있는 값을 만들지 않아 빈 문자열 값으로 둔다)
Root: HKCU; Subkey: "Software\Classes\.md\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.markdown\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.mdown\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.mkd\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.mkdn\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.mdwn\OpenWithProgids"; ValueType: string; ValueName: "{#ProgId}"; ValueData: ""; Flags: uninsdeletevalue

[Run]
Filename: "{app}\OMMV.exe"; Description: "OMMV 실행"; Flags: nowait postinstall skipifsilent

[Code]
{ 1.x(Electron, NSIS) 버전이 설치돼 있으면 먼저 제거할지 묻는다. 조용한 설치(/SILENT)에서는 묻지 않고 건드리지 않는다. }
function OldUninstaller(var Path: String): Boolean;
var
  Keys: TArrayOfString;
  I: Integer;
  Name, Cmd: String;
begin
  Result := False;
  if not RegGetSubkeyNames(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall', Keys) then Exit;
  for I := 0 to GetArrayLength(Keys) - 1 do
  begin
    if Keys[I] = '{6F1B0C52-8E0B-4D0B-9C3E-4F6C1A7B2D91}_is1' then Continue;
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\' + Keys[I], 'DisplayName', Name) and
       (Name = 'OMMV') and
       RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\' + Keys[I], 'UninstallString', Cmd) then
    begin
      Path := Cmd;
      Result := True;
      Exit;
    end;
  end;
end;

function InitializeSetup(): Boolean;
var
  Old: String;
  Code: Integer;
begin
  Result := True;
  if WizardSilent then Exit;
  if OldUninstaller(Old) then
  begin
    if MsgBox('이전 버전(1.x, Electron)의 OMMV 가 설치돼 있어요.' + #13#10 + #13#10 +
              '같이 두면 시작 메뉴 바로가기가 겹칠 수 있어서 먼저 제거하는 것을 권해요.' + #13#10 +
              '이전 버전을 제거할까요?', mbConfirmation, MB_YESNO) = IDYES then
    begin
      Exec(RemoveQuotes(Old), '', '', SW_SHOW, ewWaitUntilTerminated, Code);
    end;
  end;
end;
