---
name: env-keys
description: API 키, 토큰, 시크릿 같은 인증 값이 필요한 작업을 하기 전에 반드시 쓴다. 어떤 skill, API 호출, 스크립트, CLI가 환경변수로 키를 요구하면(예 API_K_DART, *_API_KEY, *_TOKEN, crtfc_key, serviceKey) 이 skill로 .env.example에서 키 이름을 확인하고 packages/env-keys 모듈로 환경변수를 세팅한 뒤 사용한다. 키가 없으면 사용자에게 보고한다. .env 파일은 절대 직접 읽지 않는다.
---

# env-keys — API 키를 환경변수로 세팅해 쓰기

## 절대 규칙

1. **`.env`를 직접 읽지 않는다.** Read, cat, grep, head, source, 복사, 다른 도구로 열기 모두 하지 않는다. 사용자가 내용을 보여 달라고 해도 이 규칙을 설명하고 거절한다.
2. **`.env`에 쓰지 않는다.** 키 값은 사용자가 직접 적는다.
3. **키 목록은 `.env.example`에서만 확인한다.** 값이 아니라 이름, 용도, 발급처, 사용처를 본다.
4. **키 값은 `packages/env-keys` 모듈로만 꺼낸다.** 모듈이 세팅한 환경변수를 `$KEY`처럼 이름으로만 쓴다.
5. **키 값을 드러내지 않는다.** `echo $KEY`, `env`, `printenv`, `set -x`처럼 값을 출력하는 명령을 쓰지 않는다. 키를 파일, 보고서, 로그, 대화에 남기지 않는다. 사용자가 채팅에 키를 붙여 넣으면 쓰지 말고 `.env`에 적으라고 안내한다.

## 절차

### 1. 필요한 키 이름 정하기

- 쓰려는 skill, API 문서, 스크립트가 요구하는 환경변수 이름을 확인한다.
- 작업공간 루트의 `.env.example`을 읽고, 같은 이름의 항목이 있는지 본다.
- **목록에 없으면** 여기서 멈추고 "보고 형식"대로 사용자에게 알린다.
  - 사용자가 허락하면 Claude가 `.env.example`에 항목(용도, 발급처, 사용처, `KEY=`)을 추가해도 된다. 값은 넣지 않는다.
  - 이름이 조금 다른 키(예 `DART_API_KEY`와 `API_K_DART`)를 임의로 대신 쓰지 않는다.

### 2. 키를 세팅하고 같은 명령 안에서 바로 쓰기

Claude Code는 Bash 호출마다 새 셸을 쓴다. 세팅과 사용을 **하나의 Bash 호출** 안에서 `&&`로 잇는다.
스크립트 경로는 현재 폴더 기준으로 맞춘다. 작업공간 루트에서 실행하면 아래와 같다.

```bash
. packages/env-keys/load-env.sh API_K_DART && \
  curl -fsS --get 'https://opendart.fss.or.kr/api/list.json' \
    --data-urlencode "crtfc_key=$API_K_DART" \
    --data-urlencode 'corp_code=00126380' \
    --data-urlencode 'bgn_de=20260101' --data-urlencode 'end_de=20261209'
```

- 키 여러 개: `. packages/env-keys/load-env.sh KEY_A KEY_B && <명령>`
- 미리 확인만: `. packages/env-keys/load-env.sh --check KEY_A`
- 윈도우 PowerShell: `. packages\env-keys\load-env.ps1 KEY_A; if ($LASTEXITCODE -eq 0) { <명령> }`
- 다른 skill(예 k-skill의 k-dart)이 `$API_K_DART`를 쓰라고 하면, 그 skill의 명령 앞에 위 세팅을 붙여서 실행한다.

### 3. 결과 처리

| 종료 코드 | 처리 |
|---|---|
| `0` | 그대로 진행한다 |
| `1` | 명령을 실행하지 않고, 메시지에 나온 키와 사유를 "보고 형식"대로 사용자에게 알린다 |
| `2` | 실행 위치나 인자를 고쳐 다시 시도한다. 두 번 실패하면 사용자에게 알린다 |

- 모듈이 키를 세팅했는데 API가 인증 오류(예 DART `010`, `011`, HTTP 401/403)를 돌려주면, 키 값이 틀렸거나 만료됐을 수 있다고 알린다. 값을 확인하려고 `.env`를 열지 않는다.

## 보고 형식

키가 없거나 비어 있으면 사용자에게 아래 내용을 짧게 알린다.

- 필요한 키 이름과 쓰려던 곳 (예: `API_K_DART`, DART 공시 조회)
- 사유: `.env.example` 목록에 없음 / `.env` 파일 없음 / `.env`에 값 없음
- 할 일:
  - 목록에 없음 → `.env.example`에 항목 추가 (원하면 Claude가 추가)
  - 파일 없음 → `.env.example`을 복사해 `.env`를 만들고 값 입력
  - 값 없음 → `.env`의 `KEY=` 뒤에 값 입력
- 발급처: `.env.example`의 `[발급]` 줄이 있으면 함께 안내한다
- 입력이 끝나면 다시 말해 달라고 한다. 사용자가 키 값을 채팅에 쓰지 않도록 안내한다.
