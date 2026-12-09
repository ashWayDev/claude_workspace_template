# env-keys: .env에서 필요한 키만 꺼내 환경변수로 세팅한다.
#
# 사용법 (작업공간 안 어느 폴더에서든):
#   . packages/env-keys/load-env.sh KEY [KEY ...] && <키를 쓰는 명령>
#   . packages/env-keys/load-env.sh --check KEY [KEY ...]    # 값은 세팅하지 않고 상태만 확인
#
# - 반드시 source(.)로 불러야 현재 셸에 환경변수가 남는다.
# - 키 값은 어떤 경우에도 출력하지 않는다. 키 이름과 상태만 stderr에 쓴다.
# - .env.example 목록에 없는 키는 세팅하지 않는다.
# - .env를 셸 스크립트로 실행(source)하지 않고, 요청한 키의 줄만 읽어 값을 꺼낸다.
# - 종료 코드: 0 = 모두 세팅됨, 1 = 하나 이상 없음, 2 = 사용법/경로 오류
# - 작업공간 루트는 현재 폴더에서 위로 올라가며 .env.example이 있는 곳을 찾는다.
#   다른 곳을 쓰려면 ENV_KEYS_ROOT를 지정한다.

_env_keys_main() {
  _ek_check=0
  if [ "${1:-}" = "--check" ]; then
    _ek_check=1
    shift
  fi
  if [ $# -eq 0 ]; then
    echo "[env-keys] 사용법: . packages/env-keys/load-env.sh [--check] KEY [KEY ...]" >&2
    return 2
  fi

  _ek_root="${ENV_KEYS_ROOT:-}"
  if [ -z "$_ek_root" ]; then
    _ek_dir="$PWD"
    while :; do
      if [ -f "$_ek_dir/.env.example" ]; then
        _ek_root="$_ek_dir"
        break
      fi
      [ "$_ek_dir" = "/" ] && break
      _ek_dir=$(dirname "$_ek_dir")
    done
  fi
  if [ -z "$_ek_root" ] || [ ! -f "$_ek_root/.env.example" ]; then
    echo "[env-keys] .env.example을 찾지 못했다. 작업공간 안에서 실행하거나 ENV_KEYS_ROOT를 지정한다." >&2
    return 2
  fi
  _ek_example="$_ek_root/.env.example"
  _ek_env="$_ek_root/.env"

  _ek_status=0
  for _ek_key in "$@"; do
    case "$_ek_key" in
      '' | [0-9]* | *[!A-Za-z0-9_]*)
        echo "[env-keys] '$_ek_key': 키 이름 형식이 아니다 (영문, 숫자, _ 만)" >&2
        _ek_status=1
        continue
        ;;
    esac

    if ! grep -Eq "^[[:space:]]*(export[[:space:]]+)?${_ek_key}[[:space:]]*=" "$_ek_example"; then
      echo "[env-keys] $_ek_key: .env.example 목록에 없음 → 사용자가 .env.example에 추가해야 함" >&2
      _ek_status=1
      continue
    fi

    _ek_val=""
    if [ -f "$_ek_env" ]; then
      _ek_val=$(grep -E "^[[:space:]]*(export[[:space:]]+)?${_ek_key}[[:space:]]*=" "$_ek_env" \
        | tail -n 1 | tr -d '\r' | sed -e 's/^[^=]*=//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
      case "$_ek_val" in
        \"*\") _ek_val=${_ek_val#\"}; _ek_val=${_ek_val%\"} ;;
        \'*\') _ek_val=${_ek_val#\'}; _ek_val=${_ek_val%\'} ;;
      esac
    fi

    if [ -z "$_ek_val" ]; then
      if [ -f "$_ek_env" ]; then
        echo "[env-keys] $_ek_key: .env에 값이 없음 → 사용자가 .env에 값을 적어야 함" >&2
      else
        echo "[env-keys] $_ek_key: .env 파일이 없음 → 사용자가 .env.example을 복사해 .env를 만들고 값을 적어야 함" >&2
      fi
      _ek_status=1
      continue
    fi

    if [ "$_ek_check" -eq 1 ]; then
      echo "[env-keys] $_ek_key: .env에 값 있음" >&2
    else
      export "$_ek_key=$_ek_val"
      echo "[env-keys] $_ek_key: 환경변수로 세팅함" >&2
    fi
  done

  unset _ek_check _ek_root _ek_dir _ek_example _ek_env _ek_key _ek_val
  return $_ek_status
}

_env_keys_main "$@"
