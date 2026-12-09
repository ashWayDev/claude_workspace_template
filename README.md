# Claude 분석 작업공간

Claude를 활용한 분석 작업용 작업공간이다.
이 문서는 작업공간의 사용법과 규약을 정의하며, **이 공간에서 작업하는 Claude는 작업 전에 반드시 숙지하고 따라야 한다.**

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
- 파일 이름 앞에 작성 순서를 나타내는 **3자리 숫자 prefix**를 붙인다.
  - 반드시 `001_`부터 시작하고, 작업 폴더 안에서 1씩 늘린다.
  - 새 보고서를 쓰기 전에 `02_report/`의 가장 큰 번호를 확인하고 그다음 번호를 쓴다.
- 형식: `NNN_보고서명.html`
  - 예: `001_데이터 현황 파악.html`, `002_이탈 요인 분석.html`
- `template/`에 보고서 양식이 있으면 그 양식을 따른다.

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

---

## 7. Claude 작업 규칙 요약

1. 작업 전에 이 README와 해당 작업 폴더의 `00_context/`를 먼저 확인한다.
2. 작업은 `draft/yyyymmdd 작업명/` 안에서만 진행한다.
3. 지시마다 `02_report/`에 `NNN_`(001부터 시작) prefix를 붙인 HTML 보고서를 작성한다.
4. 중간 자료는 `01_datas/`, 최종 산출물은 `99_final/`에 둔다.
5. `template/`에 해당 양식이 있으면 따른다.
6. 반복 작업은 `packages/`에 있는 패키지를 먼저 찾아보고, 없으면 만들지 검토한다.
7. 아카이빙은 사용자가 지시할 때 3장의 규칙에 따라 진행한다.
8. `.claude/settings.json`의 `outputStyle` 항목은 항상 남겨 둔다 (1-3절).
9. API 키가 필요하면 `env-keys` skill을 따른다. `.env`는 읽지 않고, `.env.example`과 `packages/env-keys`만 쓴다 (6장).
