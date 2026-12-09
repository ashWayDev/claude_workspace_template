# switchboard

[Switchboard](https://github.com/doctly/switchboard)는 Claude Code·Codex 세션을 한 창에서 찾아보고, 이어서 하고, 관리하는 데스크톱 앱이다.
이 패키지는 GitHub 최신 릴리스를 내려받아 해시를 확인한 뒤 설치한다.

## 설치

작업공간 루트에서 실행한다.

**맥** (터미널):

```bash
bash settings/switchboard/install-mac.sh
```

- CPU(Apple Silicon/Intel)에 맞는 파일을 고른다.
- `/Applications/Switchboard.app`에 설치한다. 이미 있으면 새 버전으로 바꾼다.

**윈도우** (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File settings\switchboard\install-windows.ps1
```

- 설치 프로그램(.exe) 창이 뜨면 안내대로 진행한다.

## 동작

1. 릴리스의 manifest(`latest-mac.yml` / `latest.yml`)에서 최신 버전과 sha512 해시를 읽는다.
2. 설치 파일을 임시 폴더에 내려받는다.
3. 해시가 다르면 설치하지 않고 멈춘다.
4. 설치하고 임시 파일을 지운다.

## 참고

- 설치 뒤에는 앱이 GitHub 릴리스를 보고 스스로 업데이트한다. 스크립트를 다시 돌릴 필요는 없다.
- 리눅스용 패키지(.AppImage, .deb, .pacman)는 [릴리스 페이지](https://github.com/doctly/switchboard/releases/latest)에서 직접 받는다.
