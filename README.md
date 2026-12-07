# OMMV (oh-my-md-viewer)

Windows 전용 Markdown 뷰어. `.md` 파일을 더블클릭하면 바로 렌더링해서 보여준다.
[NSH(Native Shell)](https://nsh.dev/)로 만든 네이티브 앱이라 Electron·Chromium 없이 Win32 + Direct2D 로 그린다.

- 저장소: <https://github.com/demolabskr/oh-my-md-viewer>
- 라이선스: [MIT](LICENSE)

> 🤖 **에이전틱 코딩으로 만든 프로젝트입니다.** 코드와 문서는 사람이 직접 작성한 것이 아니라 AI 에이전트(Claude, Anthropic)가 작성했습니다. 자세한 내용은 [제작 방식](#제작-방식)을 참고하세요.

## 기능

| 구분 | 내용 |
|---|---|
| 렌더링 | GFM(표·작업목록·취소선(`~~두 개~~` 만. `1~2일` 같은 범위의 물결표는 그대로 보인다)·자동링크. 표는 본문 너비에 맞춰 열을 나누고 긴 글은 칸 안에서 줄바꿈), 각주, GitHub 알림(`> [!NOTE]`), YAML front matter, `<details>` — NSH `TextView` 가 네이티브 텍스트로 그린다 |
| 코드 | 약 200개 언어 구문 강조 + 복사 버튼 |
| 다이어그램·수식 | Mermaid(플로우차트·시퀀스·간트 등, 라이트/다크 연동), 블록 수식 `$$..$$` 는 KaTeX, 문장 속 수식 `$..$` 는 유니코드 글자로 근사 (둘 다 WebView2 사용) |
| 탐색 | 왼쪽 목차(스크롤 연동·한글 제목), 문서 간 상대 링크 이동, 뒤로/앞으로, 본문 찾기 |
| 보기·편집 | **보기 모드**와 **편집 모드**(NSH `Editor`, 줄 번호·접기·자동 줄바꿈). 저장 전 내용도 미리보기에 바로 반영된다. 인코딩(UTF-8/BOM/UTF-16)과 줄바꿈(CRLF/LF)은 저장할 때 원래대로 유지하며, EUC-KR 문서는 UTF-8로 변환할지 묻는다. 저장하지 않은 변경은 닫기·이동 전에 확인하고, 파일이 외부에서 바뀌면 내 수정을 지키고 알림 배너로 알려준다 |
| 보기 | 테마 버튼(누르면 지금 보이는 모드의 반대로 한 번에 전환, 오른쪽 버튼으로 라이트·다크·시스템 설정 선택), 본문 너비 4단계(기본은 가로 100%), 확대·축소(Ctrl+휠) |
| 선택·복사 | 문서 전체를 한 번에 드래그해 선택(문단·표·코드 블록을 가로질러), Ctrl+A 전체 선택, 선택 영역 위에 뜨는 복사 아이콘, 툴바의 **문서 전체 복사**(Ctrl+Shift+C, Markdown 원문) |
| 탭 | 창은 하나만 뜨고 문서는 **탭**으로 열린다(툴바의 파일 이름 자리). `.md` 더블클릭·드래그 앤 드롭·열기는 모두 새 탭이고, 이미 열린 파일이면 그 탭으로 옮긴다. 탭을 오른쪽 버튼으로 누르면 **탐색기에서 위치 열기**·파일 경로 복사·탭 닫기 메뉴가 뜬다. 탭마다 보기/편집 상태·스크롤·저장 안 한 변경이 따로 유지되고, 창을 닫을 때 저장 안 한 탭이 있으면 한꺼번에 확인한다 |
| 편의 | 파일 변경 시 자동 새로고침, 드래그 앤 드롭, 최근 파일, 항상 최대화로 열기(듀얼 모니터면 마지막에 있던 모니터에서 열림) |
| 인코딩 | UTF-8(BOM 포함)·UTF-16 자동 인식, UTF-8이 아니면 EUC-KR(CP949)로 해석 |
| 보안 | **Markdown(`.md` 등) 파일만 열며**, 문서 안의 다른 파일·폴더·네트워크(UNC) 경로 링크와 이미지는 열지 않는다 (자세한 내용은 [SECURITY.md](SECURITY.md)) |

### Electron 버전(1.x)에서 달라진 점

| 없어졌거나 바뀐 것 | 이유 |
|---|---|
| PDF 내보내기·인쇄 | NSH 에 인쇄 API 가 없다. 필요하면 Mermaid 등 WebView 부분을 빼고 다른 도구로 인쇄해야 한다 |
| 사용자 CSS | HTML 렌더러가 아니라서 CSS 를 적용할 곳이 없다. 색은 [assets/theme.json](assets/theme.json) 으로 바꾼다 |
| 메뉴 막대 | NSH Rust API 에 메뉴 설정이 없어서 툴바와 단축키만 쓴다 |
| 확장 문법 | `==형광펜==`, `H~2~O`, `x^2^`, `:tada:`, 정의 목록은 렌더링되지 않고 그대로 보인다 |
| 본문 찾기 | 보기 모드에서는 일치 항목이 있는 부분으로 이동만 하고 강조 표시는 하지 않는다 (편집 모드는 에디터 검색) |

### 단축키

| 키 | 동작 | 키 | 동작 |
|---|---|---|---|
| Ctrl+O | 열기 | Ctrl+F | 찾기 (Enter 로 다음, Esc 로 닫기) |
| Ctrl+A / Ctrl+C | 전체 선택 / 선택한 글 복사 | Ctrl+Shift+C | 문서 전체 복사 (Markdown 원문) |
| Ctrl+T | 파일을 새 탭으로 열기 | Ctrl+B | 목차 토글 |
| Ctrl+W | 탭 닫기 | Ctrl+Tab / Ctrl+Shift+Tab | 다음 / 이전 탭 |
| F5 / Ctrl+R | 다시 불러오기 | Alt+← / Alt+→ | 뒤로 / 앞으로 |
| Ctrl+S | 저장 (편집 모드) | Ctrl+Shift+S | 다른 이름으로 저장 |
| Ctrl + `=` / `-` / `0` | 확대 / 축소 / 원래 크기 | Ctrl+휠 | 확대·축소 |
| Shift+Alt+V | 보기 모드로 | Shift+Alt+E | 편집 모드 ↔ 보기 모드 토글 |
| F11 | 전체 화면 | | |

## 설치 방법

Windows 10 1809 이상 / Windows 11 (x64). Mermaid·수식을 그리려면 WebView2 런타임이 필요하다(Windows 11 에 기본 포함, Windows 10 은 Edge 와 함께 설치됨).

### 설치 파일로 설치

`OMMV-Setup-<버전>.exe` 를 실행한다. 사용자 단위 설치라 관리자 권한이 필요 없고, 설치 경로는 바꿀 수 있다. `.md` 연결 프로그램 목록과 시작 메뉴 바로가기가 등록되고, 제거는 **Windows 설정 → 앱 → 설치된 앱 → OMMV** 에서 한다.
1.x(Electron) 버전이 설치돼 있으면 설치 중에 먼저 제거할지 묻는다. 실행 파일에 코드 서명이 없어서 SmartScreen 경고가 뜰 수 있다(**추가 정보 → 실행**).

### 소스에서 빌드

필요한 것: [Git](https://git-scm.com/), [Rust](https://rustup.rs)(최신 stable, 1.99 에서 확인), Visual Studio Build Tools(C++ 데스크톱 개발 + Windows SDK), [NSH CLI](https://nsh.dev/docs/installation), 설치 파일을 만들려면 [Inno Setup 6](https://jrsoftware.org/isinfo.php).

```powershell
irm https://nsh.dev/install.ps1 | iex      # NSH CLI 설치 (새 터미널을 열어야 PATH 반영)
winget install JRSoftware.InnoSetup --scope user   # 설치 파일을 만들 때만

git clone https://github.com/demolabskr/oh-my-md-viewer.git
cd oh-my-md-viewer
nsh package --target windows               # .nsh\out\OMMV 와 .nsh\out\OMMV.zip 생성
& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" scripts\OMMV.iss   # release\OMMV-Setup-2.0.0.exe 생성
```

설치 파일 없이 쓰려면 `.nsh\out\OMMV` 폴더(또는 zip)를 원하는 곳에 두고 `OMMV.exe` 를 실행하면 된다.
설치 파일 대신 PowerShell 스크립트로 설치할 수도 있다: `powershell -ExecutionPolicy Bypass -File scripts\install.ps1` (`-Target <폴더>`, 제거는 `-Uninstall`). 같은 폴더에 1.x(Electron) 버전이 있으면 지우지 않고 멈추니, 먼저 Windows 설정 → 앱 에서 제거하거나 `-Target` 을 쓴다.

### 개발 모드로 실행

```powershell
cargo run -- sample\sample.md       # 샘플 문서로 실행
cargo test --lib                    # 문서 처리 단위 테스트
```

실행 중인 OMMV 와 따로 시험하려면(단일 인스턴스와 설정을 분리) 환경 변수를 준다:

```powershell
$env:OMMV_NO_SINGLE = "1"; $env:OMMV_DATA_DIR = "$env:TEMP\ommv-dev"   # 설정 폴더를 따로 둔다
cargo run -- sample\sample.md
```

## `.md` 기본 앱으로 지정

설치하면 `.md .markdown .mdown .mkd .mkdn .mdwn` 연결 프로그램이 등록된다. Windows 정책상 기본 앱 지정은 사용자가 직접 해야 한다.

1. 아무 `.md` 파일 우클릭 → **연결 프로그램 → 다른 앱 선택**
2. **OMMV** 선택 → **항상** 클릭

## 구조

```
src/main.rs        실행 파일: 실행 인자(열 파일)를 읽고 NSH 앱을 띄운다
src/lib.rs         앱 상수, 실행 인자, 테마 토큰
src/app.rs         화면(툴바·목차·본문·편집기·찾기)과 동작(열기·이동·저장·감시)
src/doc.rs         파일 읽기/저장(인코딩·줄바꿈), Markdown 해석·조각 나누기, 링크·이미지 경로 처리
src/prefs.rs       환경설정 (%APPDATA%\OMMV\prefs.json)
src/win.rs         Win32: 창 제목·최대화·닫기 방지·Ctrl+휠, 대화상자
src/copybtn.rs     드래그 선택 때 선택 영역 위에 뜨는 복사 단추 (NSH 밖의 작은 Win32 창)
src/single.rs      뷰어를 하나만 띄우기: 이미 떠 있으면 열 파일을 그 창에 넘기고 끝낸다 (뮤텍스 + WM_COPYDATA)
src/web.rs         Mermaid·KaTeX 를 내주는 로컬 서버와 WebView 주소
src/table.rs       표를 본문 너비에 맞춰 그리기
src/tex.rs         문장 속 수식 → 유니코드 근사
assets/            theme.json (색), web/ (diagram.html, Mermaid, KaTeX)
scripts/OMMV.iss      설치 파일(Inno Setup) 스크립트
scripts/install.ps1  설치 파일 없이 쓰는 사용자 단위 설치/제거
sample/            동작 확인용 문서
```

문서는 제목마다 조각으로 나눠 `TextView` 여러 개로 그리고, 조각의 위치를 기억해 목차 이동과 스크롤 연동에 쓴다.

## 참고

- 설정은 `%APPDATA%\OMMV\prefs.json` 에 저장된다(1.x 와 같은 파일이라 테마·너비·최근 파일이 이어진다).
- 이 프로젝트는 NSH 0.3.0 으로 만들었다. NSH 는 아직 초기 버전이라 API 가 바뀔 수 있다.
- Mermaid 번들(약 5MB)이 실행 파일에 들어 있어서 용량이 커진다.

## 제작 방식

이 프로젝트는 **에이전틱 코딩(agentic coding)** 으로 만들었다.

- 코드, 빌드 스크립트, 이 README는 사람이 직접 짠 것이 아니라 AI 에이전트(Claude, Anthropic)가 작성했다.
- 사람(demolabskr)은 요구사항과 방향을 정하고, 에이전트가 구현·자동 점검·수정을 반복했다.
- 렌더링과 주요 동작(열기, 편집·저장, 닫기 방지, 테마)은 실제 창에서 확인했지만, 설치 스크립트와 파일 연결은 실제 Windows 환경에서 더 검증이 필요하다. 문제가 있으면 [이슈](https://github.com/demolabskr/oh-my-md-viewer/issues)로 알려 달라.

## 라이선스

[MIT](LICENSE) © 2026 demolabskr
