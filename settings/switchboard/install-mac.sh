#!/usr/bin/env bash
# Switchboard (github.com/doctly/switchboard) 최신 릴리스를 맥에 설치한다.
# 릴리스의 latest-mac.yml에 적힌 sha512로 내려받은 파일을 검증한 뒤 /Applications에 넣는다.
set -euo pipefail

REPO="doctly/switchboard"
BASE="https://github.com/${REPO}/releases/latest/download"
DEST="/Applications"

case "$(uname -m)" in
  arm64)  ARCH="arm64" ;;
  x86_64) ARCH="x64" ;;
  *) echo "지원하지 않는 CPU: $(uname -m)" >&2; exit 1 ;;
esac

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "릴리스 정보 확인 중..."
curl -fsSL "${BASE}/latest-mac.yml" -o "$WORK/latest-mac.yml"
VERSION="$(awk '/^version:/ {print $2; exit}' "$WORK/latest-mac.yml")"
ZIP="Switchboard-${VERSION}-${ARCH}.zip"
EXPECTED="$(awk -v f="$ZIP" '$0 ~ "url: "f"$" {getline; print $2; exit}' "$WORK/latest-mac.yml")"
[ -n "$EXPECTED" ] || { echo "manifest에서 ${ZIP}의 해시를 찾지 못했다" >&2; exit 1; }

echo "Switchboard ${VERSION} (${ARCH}) 내려받는 중..."
curl -fL --progress-bar "${BASE}/${ZIP}" -o "$WORK/$ZIP"

ACTUAL="$(openssl dgst -sha512 -binary "$WORK/$ZIP" | base64)"
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "해시가 맞지 않는다. 설치를 중단한다." >&2
  exit 1
fi
echo "해시 확인 완료"

ditto -x -k "$WORK/$ZIP" "$WORK/app"
if [ -d "$DEST/Switchboard.app" ]; then
  echo "기존 Switchboard.app을 교체한다"
  rm -rf "$DEST/Switchboard.app"
fi
ditto "$WORK/app/Switchboard.app" "$DEST/Switchboard.app"

echo "설치 완료: $DEST/Switchboard.app"
echo "실행: open -a Switchboard"
