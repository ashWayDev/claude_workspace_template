# readme-html

작업공간의 `README.md`를 크롬에서 바로 읽을 수 있는 `README.html`로 바꾸는 스크립트다.
사용자는 `README.html`을 더블클릭해서 읽는다. 내용의 원본은 언제나 `README.md`다.

## 사용법

작업공간 루트에서 실행한다.

**맥**:

```bash
python3 packages/readme-html/build_readme_html.py
```

**윈도우** (PowerShell):

```powershell
py packages\readme-html\build_readme_html.py
```

- 다른 파일을 바꾸려면 입력과 출력 경로를 준다: `build_readme_html.py <입력.md> <출력.html>`
- 파이썬 표준 라이브러리만 쓴다. 추가 설치가 필요 없다.
- 윈도우에 파이썬이 없으면, Claude가 같은 규칙(목차, 한 파일, UTF-8)으로 `README.html`을 직접 다시 쓴다.

## 언제 돌리나

- `README.md`를 고친 직후, 같은 작업 안에서 다시 만든다 (README 7장).
- `README.html`은 직접 고치지 않는다. 다음에 다시 만들 때 덮어써진다.

## 결과물

- 왼쪽에 목차(2·3단계 제목)가 있는 한 파일짜리 HTML. CSS가 파일 안에 있어 인터넷 없이 열린다.
- `<meta charset="utf-8">`이 들어 있어 윈도우에서도 한글이 깨지지 않는다.
- 지원 문법: 제목, 문단, 목록(중첩), 코드 블록, 표, 인용, 인라인 코드, 굵게, 링크. README에 새 문법을 쓰면 이 스크립트도 함께 고친다.
