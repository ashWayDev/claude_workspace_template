# Claude 분석 작업공간

Claude를 활용한 분석 작업용 작업공간이다.
이 문서는 작업공간의 사용법과 규약을 정의하며, **이 공간에서 작업하는 Claude는 작업 전에 반드시 숙지하고 따라야 한다.**

> 사용자는 같은 폴더의 `README.html`을 더블클릭하면 이 문서를 크롬에서 목차와 함께 읽을 수 있다. 크롬으로 열리지 않으면 2-4절을 본다.

---

## 0. Claude 세팅

이 작업공간을 처음 쓰는 사람은 아래 순서대로 Claude Code를 준비한다.

### 0-1. Claude Code 설치

**맥** (터미널에서):

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

**윈도우** (PowerShell에서, 관리자 권한은 필요 없다):

```powershell
irm https://claude.ai/install.ps1 | iex
```

설치가 끝나면 새 터미널을 열고 아래 명령으로 설치를 확인한다.

```bash
claude --version
```

`2.1.346 (Claude Code)`처럼 버전이 나오면 성공이다.

#### `claude --version`이 안 될 때

설치는 됐는데 터미널이 `claude`의 위치를 모르는 경우가 가장 흔하다. 아래 순서대로 해 본다.

**1) 터미널을 새로 열기**

설치할 때 쓴 창을 완전히 닫고(맥은 `Cmd` + `Q`) 새로 연 다음 `claude --version`을 다시 입력한다.

**2) 그래도 안 되면 위치 등록하기**

맥 (터미널):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
claude --version
```

윈도우 (PowerShell):

```powershell
$p = "$env:USERPROFILE\.local\bin"
[Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path","User") + ";$p", "User")
$env:Path += ";$p"
claude --version
```

**3) 아직도 안 되면 설치됐는지 확인하기**

맥 (터미널):

```bash
ls -l ~/.local/bin/claude
```

윈도우 (PowerShell):

```powershell
Test-Path "$env:USERPROFILE\.local\bin\claude.exe"
```

- 맥에서 `No such file`, 윈도우에서 `False`가 나오면 설치가 실패한 것이다. 위의 설치 명령을 다시 실행하고, 그때 나오는 메시지를 확인한다.
- 윈도우에서 `irm`을 찾을 수 없다고 나오면 PowerShell이 아니라 명령 프롬프트(cmd)를 연 것이다. 시작 메뉴에서 **PowerShell**을 찾아 열고 다시 설치한다.
- 그래도 안 되면 맥인지 윈도우인지와 화면에 나온 오류 문구를 그대로 적어 작업공간을 공유해 준 사람에게 물어본다.

### 0-2. Switchboard 설치 (선택)

[Switchboard](https://github.com/doctly/switchboard)는 Claude Code 세션을 한 창에서 찾아보고 이어서 할 수 있게 해 주는 데스크톱 앱이다.
작업공간 루트에서 아래 명령으로 설치한다. 자세한 내용은 `settings/switchboard/README.md`를 본다.

**맥**:

```bash
bash settings/switchboard/install-mac.sh
```

**윈도우** (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File settings\switchboard\install-windows.ps1
```

### 0-3. 숨김 파일 보이게 하기

이 작업공간의 설정 파일(`.claude/`, `.env.example`, `.env`, `.mcp.json`)은 이름이 점(`.`)으로 시작한다.
맥은 이런 파일을 기본으로 숨긴다. 설정 파일을 보거나 고치려면 먼저 숨김 파일이 보이게 한다.

**맥 (Finder)**

- Finder 창에서 `Cmd` + `Shift` + `.`(마침표)를 누른다. 숨김 파일이 흐리게 나타난다. 다시 누르면 숨겨진다.
- 단축키 없이 특정 폴더만 열려면 메뉴 막대에서 **이동 → 폴더로 이동…**(`Cmd` + `Shift` + `G`)을 누르고, 작업공간 경로 뒤에 `/.claude`를 붙여 넣는다.
- 항상 보이게 하려면 터미널에서 아래 명령을 실행한다. 되돌릴 때는 `true`를 `false`로 바꾼다.
  ```bash
  defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder
  ```

**윈도우 (파일 탐색기)**

윈도우는 점으로 시작하는 파일도 대개 그냥 보인다. 대신 **확장명이 숨겨져 있으면 `.env.example`이 `.env`처럼 보여서** 실제 `.env`와 헷갈린다. 아래 두 가지를 켠다.

- 윈도우 11: 탐색기 위쪽 **보기 → 표시**에서 **파일 확장명**과 **숨긴 항목**을 체크한다.
- 윈도우 10: 탐색기 위쪽 **보기** 탭에서 **파일 확장명**과 **숨긴 항목**을 체크한다.

**함께 보이는 파일 중 신경 쓰지 않아도 되는 것**

- `.gitignore`, `.gitkeep`: 공유·버전 관리용 파일이다. 건드리지 않는다.
- `.DS_Store`: 맥이 자동으로 만드는 파일이다. 무시한다.

### 0-4. 작업공간 폴더에서 터미널 열기

설치 명령이나 `.env` 만들기는 터미널을 **작업공간 폴더(이 README가 있는 폴더)에서** 열고 실행한다.

- **맥**: 터미널 앱을 열고 `cd `(뒤에 한 칸 띄움)를 입력한 다음, Finder에서 작업공간 폴더를 터미널 창으로 끌어다 놓고 `Enter`를 누른다.
- **윈도우 11**: 탐색기에서 작업공간 폴더를 열고 빈 곳을 오른쪽 클릭 → **터미널에서 열기**.
- **윈도우 10**: 탐색기 주소창에 `powershell`을 입력하고 `Enter`를 누른다.

Claude Code도 이 터미널에서 `claude`를 입력해 시작한다. 그래야 이 작업공간의 설정이 적용된다.

---

## 1. 디렉토리 구조

```
.
├── .claude/          # 이 작업공간 전용 Claude 설정
├── .mcp.json         # 이 작업공간 전용 MCP 서버 설정
├── .env.example      # API 키 목록 (값 없음, git에 올림)
├── .env              # API 키 실제 값 (git에 올리지 않음, Claude는 읽지 않음)
├── CLAUDE.md         # Claude 진입점 (README.md를 불러옴)
├── README.md         # 작업공간 사용법 및 규약 (이 문서)
├── README.html       # 이 문서의 읽기용 HTML (README.md에서 자동 생성)
├── archive/          # 종료된 작업 보관
├── draft/            # 진행 중인 작업
├── template/         # 반복적으로 지켜야 하는 문서 양식
├── packages/         # 작업 간 재사용하는 자동화 스크립트/패키지
└── settings/         # 작업 환경 세팅용 설치 스크립트 (0장)
```

| 경로 | 용도 |
|---|---|
| `.claude/` | 이 작업공간에서만 적용되는 Claude 설정 (`settings.json`, 커스텀 skill·명령어 등) |
| `.mcp.json` | 이 작업공간에서만 사용하는 MCP 서버 정의 |
| `.env.example` | 작업에 쓰는 API 키 목록. 이름·용도·발급처·사용처만 적는다 (6장) |
| `.env` | API 키 실제 값. 사용자만 적고, git에 올리지 않는다 (6장) |
| `archive/` | 현재 작업 중이 아닌, 아카이빙된 작업 |
| `draft/` | 현재 진행 중인 작업 |
| `template/` | 보고서·문서 등 반복적으로 지켜야 하는 양식 |
| `packages/` | 여러 작업에서 반복되는 작업 방법을 자동화한 스크립트/패키지 |
| `settings/` | 작업공간을 쓰기 전에 설치할 도구의 설치 스크립트. 도구마다 폴더를 따로 두고 `README.md`를 함께 둔다 |

### 1-1. `.claude/` 구성

```
.claude/
├── settings.json   # 작업공간 공통 설정 (플러그인, hook, 권한 등)
├── skills/         # Skill: skills/<이름>/SKILL.md
├── agents/         # Subagent: agents/<이름>.md
└── commands/       # Slash command: commands/<이름>.md
```

| 종류 | 위치 | 비고 |
|---|---|---|
| Skill | `.claude/skills/<이름>/SKILL.md` | 보조 스크립트·참고 파일은 같은 폴더에 둔다 |
| Subagent | `.claude/agents/<이름>.md` | |
| Slash command | `.claude/commands/<이름>.md` | `/<이름>`으로 호출 |
| Plugin | `.claude/settings.json`의 `enabledPlugins`, `extraKnownMarketplaces` | `/plugin install <이름>@<marketplace> --scope project`로 설치하면 자동 기록 |
| MCP | `.mcp.json` | |
| 개인 설정 | `.claude/settings.local.json` | git에 올리지 않음 |

### 1-2. 적용된 플러그인

| 플러그인 | 출처 | 용도 | 사용법 |
|---|---|---|---|
| `fluent-korean` | [snflkd/fluent-korean](https://github.com/snflkd/fluent-korean) | 의미가 명확한 한국어로 답하게 하는 output-style (현재 기본값 아님) | `/config` → Output style에서 직접 선택 |
| `plain-korean-reply` | [wilgon456/claude_xuck](https://github.com/wilgon456/claude_xuck) | 한국어 답변을 짧고 평범하게 쓰게 하는 output-style `한국어 평문` + 한국어 글을 다듬는 `korean-polish` skill | `.claude/settings.json`의 `outputStyle`로 기본 적용된다. 글 다듬기를 요청하면 skill이 쓰인다 |

> output-style은 한 번에 하나만 적용된다. 이 작업공간의 기본 output-style은 `plain-korean-reply`의 `한국어 평문`이다.

### 1-3. output-style 설정 유지 규칙 (필수)

- `.claude/settings.json`에는 **항상 `outputStyle` 항목이 있어야 한다.**
  - 현재 값: `"outputStyle": "plain-korean-reply:한국어 평문"`
- 플러그인이 스스로 스타일을 적용하더라도, 어떤 스타일을 쓰는지 설정 파일에서 바로 보이도록 이 항목을 지우지 않는다.
- Claude는 사용자가 지시하지 않는 한 이 항목을 지우거나 값을 바꾸지 않는다.
- 사용자가 output-style을 바꾸라고 하면, 이 항목의 값을 새 스타일로 고치고 이 절의 "현재 값"도 함께 고친다.
- `/config`로 스타일을 바꾸면 값이 `.claude/settings.local.json`에 저장된다. 이 경우에도 같은 값을 `.claude/settings.json`에 옮겨 적는다.

### 1-4. 설정 파일 안내

작업공간에 있는 설정 파일과, 사용자가 손대야 하는지를 정리한다. 숨김 파일을 보는 법은 0-3절을 본다.
설정을 바꾸고 싶으면 파일을 직접 고치기보다 Claude에게 "○○ 설정 바꿔 줘"라고 요청하는 편이 안전하다.

| 파일 | 하는 일 | 사용자가 할 일 |
|---|---|---|
| `CLAUDE.md` | Claude가 세션을 시작할 때 가장 먼저 읽는 파일. 이 README를 불러오는 한 줄만 있다 | 없음 |
| `README.md` | 작업공간 사용법과 규약 전체 (이 문서). Claude도 이 문서를 따른다 | 규칙을 바꾸고 싶을 때 Claude에게 요청 |
| `README.html` | `README.md`를 크롬에서 읽기 좋게 바꾼 파일. `packages/readme-html`로 자동 생성한다 | 더블클릭해서 읽는다. 직접 고치지 않는다 |
| `.claude/settings.json` | 이 작업공간의 Claude 설정. 아래 표 참고 | 없음. 바꿀 때는 Claude에게 요청 |
| `.claude/settings.local.json` | 내 컴퓨터에서만 쓰는 개인 설정. `/config`로 바꾼 값이 여기 저장된다. 처음엔 없을 수 있다 | 없음 |
| `.claude/skills/` | 이 작업공간 전용 skill. 지금은 `env-keys`(API 키 사용 절차)가 있다 | 없음 |
| `.claude/agents/`, `.claude/commands/` | 전용 subagent, 슬래시 명령을 두는 곳. 지금은 비어 있다 | 없음 |
| `.mcp.json` | Claude에 붙일 외부 도구(MCP 서버) 목록. 지금은 비어 있다 | 없음. 추가할 때는 Claude에게 요청 |
| `.env.example` | 작업에 쓰는 API 키 **목록**. 이름·용도·발급처·사용처만 있고 값은 없다 | 새 키가 필요하면 Claude에게 추가 요청 |
| `.env` | API 키의 **실제 값**. Claude는 읽지 못한다 | 직접 만들고 값을 적는다 (6-1절) |
| `settings/` | 처음 세팅할 때 쓰는 설치 스크립트 (0장) | 0장대로 한 번 실행 |
| `packages/` | 반복 작업용 스크립트. 폴더마다 `README.md`가 있다 | 없음. Claude가 쓴다 |

**`.claude/settings.json` 항목**

| 항목 | 뜻 |
|---|---|
| `outputStyle` | Claude의 답변 말투. 지우지 않는다 (1-3절) |
| `enabledPlugins` | 이 작업공간에서 켜 둔 플러그인 (1-2절) |
| `extraKnownMarketplaces` | 위 플러그인을 내려받는 출처 |
| `permissions.deny` | Claude가 하지 못하게 막아 둔 일. 지금은 `.env` 읽기·수정·쓰기를 막아 두었다 (6장) |
| `enableAllProjectMcpServers` | `.mcp.json`에 적힌 외부 도구를 묻지 않고 켠다 |

---

## 2. 진행 중인 작업 — `draft/`

### 2-1. 작업 폴더 이름

```
draft/yyyymmdd 작업명/
```

- `yyyymmdd`: 작업 시작일
- 예: `draft/20261201 고객 이탈 분석/`

### 2-2. 작업 폴더 기본 구조

새 작업을 시작하면 아래 하위 디렉토리를 기본으로 만든다.

```
draft/yyyymmdd 작업명/
├── 00_context/    # 작업 전 미리 참고할 자료
├── 01_datas/      # 중간 리서치 자료, 중간 산출물, 새로 확보한 자료
├── 02_report/     # 지시별 작업 보고서 (HTML)
└── 99_final/      # 최종 산출물
```

| 폴더 | 용도 |
|---|---|
| `00_context/` | 작업을 시작하기 전에 미리 참고하면 좋은 파일 (배경 자료, 요구사항, 기존 문서 등) |
| `01_datas/` | 작업하면서 모은 리서치 자료, 중간 산출물, 새로 확보한 자료 |
| `02_report/` | 사용자 지시마다 Claude가 작성하는 작업 보고서 |
| `99_final/` | Claude와 함께 만든 최종 산출물 |

### 2-3. 보고서 규칙 — `02_report/`

- 사용자가 지시한 작업마다 **반드시 HTML 보고서를 작성**한다.
- **보고서는 항상 `.html` 파일 하나로 만든다. 예외는 없다.**
  - `.md`, `.txt`, `.docx`, `.pdf`로 쓰거나 채팅 답변만으로 끝내지 않는다. 사용자가 다른 형식을 따로 요청해도 HTML 보고서는 함께 만든다.
  - 더블클릭만으로 크롬에서 바로 열리게 만든다.
    - 첫 줄은 `<!DOCTYPE html>`, `<head>`에 `<meta charset="utf-8">`을 넣는다. 이게 없으면 윈도우에서 한글이 깨질 수 있다.
    - CSS는 파일 안에 넣는다. 그림은 파일 안에 넣거나(SVG, base64) `01_datas/` 등의 파일을 상대 경로로 연결한다.
    - 인터넷 연결이나 로그인 없이도 내용이 보여야 한다.
- 보고서를 쓰고 나면 사용자에게 파일 위치를 알리고, 바로 열어 줄지 묻는다. 여는 방법은 2-4절을 따른다.
- 파일 이름 앞에 작성 순서를 나타내는 **3자리 숫자 prefix**를 붙인다.
  - 반드시 `001_`부터 시작하고, 작업 폴더 안에서 1씩 늘린다.
  - 새 보고서를 쓰기 전에 `02_report/`의 가장 큰 번호를 확인하고 그다음 번호를 쓴다.
- 형식: `NNN_보고서명.html`
  - 예: `001_데이터 현황 파악.html`, `002_이탈 요인 분석.html`
- `template/`에 보고서 양식이 있으면 그 양식을 따른다.

### 2-4. 보고서 열어 보기 — 크롬으로 열기

보고서(`.html`)는 파일을 더블클릭하면 기본 브라우저로 열린다. 크롬이 아닌 다른 앱(사파리, 엣지, 메모장 등)으로 열려 불편하면, 처음 한 번 아래처럼 **HTML 파일은 항상 크롬으로 열리게** 지정한다.

**맥**

1. Finder에서 보고서 파일을 오른쪽 클릭 → **정보 가져오기**(`Cmd` + `I`).
2. **다음으로 열기**에서 **Google Chrome**을 고른다.
3. 바로 아래 **모두 변경…**을 누르고 **계속**을 누른다. 이제 모든 `.html` 파일이 크롬으로 열린다.

**윈도우 11**

1. 탐색기에서 보고서 파일을 오른쪽 클릭 → **연결 프로그램** → **다른 앱 선택**.
2. **Google Chrome**을 고르고 **항상**을 누른다.

**윈도우 10**

1. 보고서 파일을 오른쪽 클릭 → **연결 프로그램** → **다른 앱 선택**.
2. **Google Chrome**을 고르고 **항상 이 앱을 사용하여 .html 파일 열기**를 체크한 뒤 **확인**을 누른다.

목록에 크롬이 없으면 크롬이 설치되지 않은 것이다. [크롬 다운로드](https://www.google.com/chrome/)에서 설치한 뒤 다시 한다.

**Claude에게 열어 달라고 하기**

"보고서 열어 줘"라고 하면 Claude가 아래 명령으로 크롬에서 연다.

- 맥: `open -a "Google Chrome" "<보고서 경로>"`
- 윈도우: `start chrome "<보고서 경로>"` (PowerShell은 `Start-Process chrome "<보고서 경로>"`)

크롬이 없거나 명령이 실패하면, Claude는 기본 브라우저로 열고(맥 `open`, 윈도우 `start ""`) 위의 연결 프로그램 지정 방법을 안내한다.

---

## 3. 아카이빙 — `archive/`

작업이 끝나면 `draft/`에서 `archive/`로 옮긴다.

### 3-1. 아카이브 구조

```
archive/
└── yyyy/
    └── nQ/
        └── mmdd 작업명/
```

- `yyyy`: 작업 시작 연도
- `nQ`: 작업 시작일이 속한 분기 (`1Q`~`4Q`)
  - 1Q: 01–03월 / 2Q: 04–06월 / 3Q: 07–09월 / 4Q: 10–12월
- `mmdd 작업명`: 작업 폴더 이름에서 `yyyy`만 뗀 이름

### 3-2. 옮기는 예시

```
draft/20261201 고객 이탈 분석/
  → archive/2026/4Q/1201 고객 이탈 분석/
```

- 작업 폴더 내부 구조(`00_context/`, `01_datas/` 등)는 그대로 유지한다.
- 아카이빙은 사용자가 지시했을 때만 진행한다.

---

## 4. 템플릿 — `template/`

- 반복적으로 지켜야 하는 문서 양식(보고서 HTML 양식 등)을 보관한다.
- 산출물을 만들 때 해당하는 양식이 있으면 반드시 그 양식을 따른다.

---

## 5. 패키지 — `packages/`

- 여러 작업에서 반복되는 작업 방법 가운데 자동화 스크립트로 만드는 편이 나은 것을 보관한다.
- 같은 종류의 작업이 반복된다고 판단되면 Claude가 직접 패키지를 만들어 여기에 저장하고, 이후 작업에서 재사용한다.
- 패키지마다 폴더를 따로 두고, 사용법을 적은 `README.md`를 함께 둔다.

---

## 6. API 키 관리 — `.env.example` / `.env`

| 파일 | 내용 | 관리 |
|---|---|---|
| `.env.example` | 키 이름, 용도, 발급처, 사용처. 값은 비운다 | git에 올린다. Claude가 읽는다 |
| `.env` | 키 실제 값 (`KEY=값`) | git에 올리지 않는다. 사용자만 적는다 |

- 새 키는 `.env.example`에 항목을 먼저 추가하고, `.env`에 같은 이름으로 값을 적는다.
- **Claude는 `.env`를 절대 직접 읽거나 고치지 않는다.** `.claude/settings.json`의 `permissions.deny`로도 막아 두었다.
- 키가 필요한 작업에서 Claude는 `env-keys` skill(`.claude/skills/env-keys/`)을 따른다.
  1. `.env.example`에서 필요한 키 이름을 확인한다.
  2. `packages/env-keys/load-env.sh`(윈도우는 `load-env.ps1`)로 그 키만 환경변수로 세팅하고, 같은 명령 안에서 바로 쓴다.
     ```bash
     . packages/env-keys/load-env.sh API_K_DART && <키를 쓰는 명령>
     ```
  3. 키가 목록에 없거나 값이 비어 있으면 작업을 멈추고 사용자에게 보고한다.
- 키 값은 출력, 파일, 보고서, 대화 어디에도 남기지 않는다. 사용자도 채팅에 키를 붙여 넣지 않고 `.env`에 적는다.
- 자세한 사용법은 `packages/env-keys/README.md`를 본다.

### 6-1. `.env` 만들고 키 적기 (사용자)

`.env`는 Claude가 만들거나 고치지 않으므로 사용자가 직접 만든다. 한 번만 하면 된다.

1. 작업공간 폴더에서 터미널을 연다 (0-4절).
2. `.env.example`을 복사해 `.env`를 만들고 메모장으로 연다.
   - **맥**:
     ```bash
     cp -n .env.example .env && open -e .env
     ```
   - **윈도우** (PowerShell):
     ```powershell
     if (-not (Test-Path .env)) { Copy-Item .env.example .env }; notepad .env
     ```
   - 이미 `.env`가 있으면 덮어쓰지 않고 그대로 연다.
3. 필요한 키의 `=` 뒤에 값을 붙여 넣고 저장한다. 예: `API_K_DART=발급받은값`
4. Claude에게 "키 넣었어"라고 말한다.

주의할 점:

- Finder나 탐색기에서 파일 이름을 `.env`로 직접 바꾸면 거부되거나 `.env.txt`로 저장되는 경우가 있다. 위 명령을 쓰는 편이 확실하다.
- 키 값은 채팅에 붙여 넣지 않는다.
- `.env` 파일은 다른 사람에게 보내거나 공유 폴더에 올리지 않는다.

---

## 7. 사용자 질문에 답하는 규칙 (Claude용)

이 작업공간의 사용자는 개발자가 아니다. git, VS Code 같은 개발 도구를 쓰지 않는다고 가정한다.
사용자가 작업공간 사용법, 폴더, 설정, 설치, API 키에 대해 물으면 Claude는 아래 순서로 답한다.

1. 이 README에서 해당하는 절을 찾아 그 내용을 근거로 답한다.
2. 더 자세한 내용이 필요하면 아래 "문서 지도"의 파일을 읽는다.
3. 답할 때 지킬 것:
   - 파일 위치는 Finder·탐색기에서 찾아가는 경로로 설명한다. 숨김 파일이면 0-3절 방법을 함께 안내한다.
   - 사용자가 직접 실행해야 하는 명령은 맥·윈도우를 나눠 복사해 붙여 넣을 수 있는 형태로 준다. 실행 위치(0-4절)도 알려 준다.
   - git, 개발 도구, 개발 용어를 전제로 설명하지 않는다. 꼭 필요한 용어는 한 줄로 풀어 쓴다.
   - 설정 변경은 사용자가 직접 고치게 하기보다 Claude가 대신 고치겠다고 제안한다. 단 `.env`는 예외로 사용자가 직접 적는다 (6-1절).
4. README에 없는 내용이거나 README와 실제 파일이 다르면, 실제 파일을 확인해 답하고 README를 고칠지 사용자에게 묻는다.

**문서 지도**

| 질문 주제 | 볼 곳 |
|---|---|
| 처음 설치, Claude Code 실행 | 0장 |
| 설치했는데 `claude`가 안 열림, `claude --version` 오류 | 0-1절 |
| 숨김 파일, 터미널 여는 법 | 0-3절, 0-4절 |
| Switchboard | `settings/switchboard/README.md` |
| 폴더 구조, 설정 파일의 뜻 | 1장, 1-4절 |
| 답변 말투(output-style), 플러그인 | 1-2절, 1-3절, `.claude/settings.json` |
| 새 작업 시작, 보고서 | 2장 |
| 보고서가 안 열림, 크롬으로 열기, 한글 깨짐 | 2-3절, 2-4절 |
| 작업 끝난 뒤 정리 | 3장 |
| 문서 양식 | 4장, `template/` |
| 재사용 스크립트 | 5장, `packages/<이름>/README.md` |
| 이 문서를 HTML로 보기, `README.html` | `packages/readme-html/README.md` |
| API 키 | 6장, `.env.example`, `packages/env-keys/README.md`, `.claude/skills/env-keys/SKILL.md` |

**설정이나 구조를 바꿀 때**: 폴더, 설정 파일, 패키지, skill을 추가하거나 바꾸면 같은 작업 안에서 이 README의 해당 절(1장 표, 1-4절, 문서 지도)도 함께 고친다.

**README.md를 고쳤을 때**: 같은 작업 안에서 `README.html`을 다시 만든다. 방법은 `packages/readme-html/README.md`를 본다. `README.html`은 직접 고치지 않는다.

---

## 8. Claude 작업 규칙 요약

1. 작업 전에 이 README와 해당 작업 폴더의 `00_context/`를 먼저 확인한다.
2. 작업은 `draft/yyyymmdd 작업명/` 안에서만 진행한다.
3. 지시마다 `02_report/`에 `NNN_`(001부터 시작) prefix를 붙인 보고서를 **반드시 `.html` 파일 하나로** 작성한다. 다른 형식으로 대신하지 않는다. 다 쓰면 위치를 알리고 크롬으로 열어 줄지 묻는다 (2-3절, 2-4절).
4. 중간 자료는 `01_datas/`, 최종 산출물은 `99_final/`에 둔다.
5. `template/`에 해당 양식이 있으면 따른다.
6. 반복 작업은 `packages/`에 있는 패키지를 먼저 찾아보고, 없으면 만들지 검토한다.
7. 아카이빙은 사용자가 지시할 때 3장의 규칙에 따라 진행한다.
8. `.claude/settings.json`의 `outputStyle` 항목은 항상 남겨 둔다 (1-3절).
9. API 키가 필요하면 `env-keys` skill을 따른다. `.env`는 읽지 않고, `.env.example`과 `packages/env-keys`만 쓴다 (6장).
10. 사용법 질문에는 7장의 순서와 문서 지도대로, 개발자가 아닌 사용자 눈높이로 답한다. 구조나 설정을 바꾸면 README도 함께 고치고, README.md를 고치면 `README.html`을 다시 만든다.
