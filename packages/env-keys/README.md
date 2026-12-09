# env-keys

`.env`에 적어 둔 API 키 가운데 **지금 필요한 키만** 꺼내 환경변수로 세팅하는 모듈이다.
키 값은 화면에 출력하지 않고, 키 이름과 상태만 알려 준다.

## 파일 역할

| 파일 | 역할 | 누가 쓰나 |
|---|---|---|
| `.env.example` (작업공간 루트) | 키 목록. 이름, 용도, 발급처, 사용처만 적고 값은 비운다. git에 올린다 | 사용자가 관리, AI는 읽기만 |
| `.env` (작업공간 루트) | 실제 키 값. git에 올리지 않는다 | 사용자만 쓴다. AI는 읽지 않는다 |
| `load-env.sh` | 맥/리눅스용 로더 (bash, zsh) | AI, 사용자 |
| `load-env.ps1` | 윈도우 PowerShell용 로더 | AI, 사용자 |

## 키 추가하는 법 (사용자)

1. `.env.example`에 항목을 추가한다.
   ```
   # [용도] ...
   # [발급] ...
   # [사용처] ...
   NEW_KEY=
   ```
2. `.env`에 같은 이름으로 값을 적는다. `.env`가 없으면 `.env.example`을 복사해 만든다.
   ```
   NEW_KEY=실제값
   ```
   - `KEY=값` 형식으로 적는다. 값 뒤에 주석을 붙이지 않는다.
   - 따옴표는 써도 되고 안 써도 된다.

## 사용법

키를 세팅하는 일과 키를 쓰는 명령은 **같은 셸 안에서** 이어서 실행한다.
Claude Code는 명령마다 새 셸을 쓰므로, 세팅한 값이 다음 명령까지 남지 않는다.

**맥/리눅스**

```bash
# 키 세팅 후 사용
. packages/env-keys/load-env.sh API_K_DART && \
  curl -fsS --get 'https://opendart.fss.or.kr/api/company.json' \
    --data-urlencode "crtfc_key=$API_K_DART" \
    --data-urlencode 'corp_code=00126380'

# 여러 키를 한 번에
. packages/env-keys/load-env.sh API_K_DART OTHER_KEY && <명령>

# 값은 세팅하지 않고 있는지만 확인
. packages/env-keys/load-env.sh --check API_K_DART
```

**윈도우 PowerShell**

```powershell
. packages\env-keys\load-env.ps1 API_K_DART; if ($LASTEXITCODE -eq 0) { <명령> }
. packages\env-keys\load-env.ps1 -Check API_K_DART
```

- 작업공간 안이면 어느 폴더에서 실행해도 된다. 루트는 `.env.example`이 있는 곳을 위로 올라가며 찾는다. 하위 폴더에서는 스크립트 경로만 맞춰 쓴다(예: `../packages/env-keys/load-env.sh`).
- 다른 위치의 `.env`를 쓰려면 `ENV_KEYS_ROOT=<폴더>`를 지정한다.

## 결과

| 종료 코드 | 뜻 | 할 일 |
|---|---|---|
| `0` | 요청한 키가 모두 세팅됨 | 이어서 명령 실행 |
| `1` | 하나 이상 세팅 못 함 | 메시지를 보고 사용자에게 알린다 |
| `2` | 사용법 오류, 또는 `.env.example`을 못 찾음 | 실행 위치와 인자를 확인한다 |

`1`일 때 메시지 종류:

- `.env.example 목록에 없음` → `.env.example`에 키 항목을 추가해야 한다
- `.env 파일이 없음` → `.env.example`을 복사해 `.env`를 만들고 값을 적어야 한다
- `.env에 값이 없음` → `.env`의 해당 줄에 값을 적어야 한다

## 안전 장치

- `.env.example`에 없는 키는 `.env`에 값이 있어도 세팅하지 않는다. 키 목록을 한곳에서 관리하기 위해서다.
- `.env`를 셸 스크립트로 실행(source)하지 않는다. 요청한 키의 줄만 골라 값을 꺼낸다.
- 키 값은 표준 출력에도, 오류 출력에도 쓰지 않는다.
- `.claude/settings.json`에서 Claude의 `.env` 읽기와 수정을 막아 두었다.
