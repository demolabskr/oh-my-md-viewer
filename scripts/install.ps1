<#
  OMMV 사용자 단위 설치 / 제거 (관리자 권한 불필요).

  설치:   powershell -ExecutionPolicy Bypass -File scripts\install.ps1
          (먼저 `nsh package --target windows` 로 .nsh\out\OMMV 를 만들어 둔다.
           다른 폴더의 패키지를 쓰려면 -Source <폴더>)
  제거:   powershell -ExecutionPolicy Bypass -File scripts\install.ps1 -Uninstall

  하는 일
    - %LOCALAPPDATA%\Programs\OMMV 에 복사
    - .md 등 확장자의 "연결 프로그램" 목록에 OMMV 등록 (기본 앱 지정은 Windows 정책상 사용자가 직접)
    - 시작 메뉴 바로가기 만들기 (같은 이름의 다른 바로가기가 이미 있으면 건드리지 않는다)

  1.x(Electron) 버전이 같은 폴더에 설치돼 있으면 지우지 않고 멈춘다.
  Windows 설정 → 앱 에서 먼저 제거하거나, -Target 으로 다른 폴더를 지정한다.
#>
param(
    [string]$Source = (Join-Path (Split-Path -Parent $PSScriptRoot) '.nsh\out\OMMV'),
    [string]$Target = (Join-Path $env:LOCALAPPDATA 'Programs\OMMV'),
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$name = 'OMMV'
$progId = 'OMMV.Markdown'
$exts = '.md', '.markdown', '.mdown', '.mkd', '.mkdn', '.mdwn'
$target = $Target
$exe = Join-Path $target "$name.exe"
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) "$name.lnk"
$classes = 'HKCU:\Software\Classes'

function Is-OurShortcut {
    if (-not (Test-Path $shortcut)) { return $false }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
    return ($link.TargetPath -eq $exe)
}

function Remove-Registration {
    foreach ($e in $exts) {
        Remove-ItemProperty -Path "$classes\$e\OpenWithProgids" -Name $progId -ErrorAction SilentlyContinue
    }
    Remove-Item -Path "$classes\$progId" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "$classes\Applications\$name.exe" -Recurse -Force -ErrorAction SilentlyContinue
    if (Is-OurShortcut) { Remove-Item -Path $shortcut -Force -ErrorAction SilentlyContinue }
}

if ($Uninstall) {
    Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force
    Remove-Registration
    if ((Test-Path (Join-Path $target 'resources\app.asar')) -or (Test-Path (Join-Path $target 'chrome_100_percent.pak'))) {
        Write-Host "$target 는 1.x(Electron) 버전이라 지우지 않았어요."
    } elseif (Test-Path $target) {
        Remove-Item -Path $target -Recurse -Force
    }
    Write-Host "$name 을(를) 제거했어요. (설정은 %APPDATA%\$name 에 남아 있어요)"
    return
}

if (-not (Test-Path (Join-Path $Source "$name.exe"))) {
    throw "패키지를 찾을 수 없어요: $Source`n먼저 'nsh package --target windows' 를 실행하세요."
}

if ((Test-Path (Join-Path $target 'resources\app.asar')) -or (Test-Path (Join-Path $target 'chrome_100_percent.pak'))) {
    throw "$target 에 1.x(Electron) 버전이 설치돼 있어요. Windows 설정 → 앱 에서 먼저 제거하거나 -Target 으로 다른 폴더를 지정하세요."
}
Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force
if (Test-Path $target) { Remove-Item -Path $target -Recurse -Force }
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $Source '*') -Destination $target -Recurse -Force

# 파일 형식 + 열기 명령
New-Item -Path "$classes\$progId" -Force | Out-Null
Set-ItemProperty -Path "$classes\$progId" -Name '(default)' -Value 'Markdown Document'
New-Item -Path "$classes\$progId\DefaultIcon" -Force | Out-Null
Set-ItemProperty -Path "$classes\$progId\DefaultIcon" -Name '(default)' -Value "`"$exe`",0"
New-Item -Path "$classes\$progId\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path "$classes\$progId\shell\open\command" -Name '(default)' -Value "`"$exe`" `"%1`""

# 응용 프로그램 이름 (연결 프로그램 목록에 'OMMV' 로 보이게)
New-Item -Path "$classes\Applications\$name.exe" -Force | Out-Null
Set-ItemProperty -Path "$classes\Applications\$name.exe" -Name 'FriendlyAppName' -Value $name
New-Item -Path "$classes\Applications\$name.exe\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path "$classes\Applications\$name.exe\shell\open\command" -Name '(default)' -Value "`"$exe`" `"%1`""

foreach ($e in $exts) {
    # 이미 있는 키를 -Force 로 다시 만들면 다른 프로그램의 연결 항목이 지워지므로, 없을 때만 만든다
    if (-not (Test-Path "$classes\$e\OpenWithProgids")) { New-Item -Path "$classes\$e\OpenWithProgids" -Force | Out-Null }
    New-ItemProperty -Path "$classes\$e\OpenWithProgids" -Name $progId -Value ([byte[]]@()) -PropertyType None -Force | Out-Null
}

if ((-not (Test-Path $shortcut)) -or (Is-OurShortcut)) {
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
    $link.TargetPath = $exe
    $link.WorkingDirectory = $target
    $link.Description = 'Markdown 뷰어'
    $link.Save()
} else {
    Write-Host "시작 메뉴에 '$name' 바로가기가 이미 있어서 만들지 않았어요: $shortcut"
}

# 탐색기가 연결 정보를 다시 읽게 한다
Add-Type -Namespace Win32 -Name Shell -MemberDefinition '[DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, uint f, IntPtr a, IntPtr b);'
[Win32.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)

Write-Host "$name 을(를) 설치했어요: $target"
Write-Host ".md 기본 앱 지정: 파일 우클릭 → 연결 프로그램 → 다른 앱 선택 → OMMV → 항상"
