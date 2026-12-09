"""README.md를 브라우저로 바로 열 수 있는 README.html로 바꾼다.

사용법 (작업공간 루트에서):
    python3 packages/readme-html/build_readme_html.py
    python3 packages/readme-html/build_readme_html.py <입력.md> <출력.html>

- 파이썬 표준 라이브러리만 쓴다. 추가 설치가 필요 없다.
- 이 작업공간 README에 쓰는 문법만 지원한다:
  제목(#), 문단, 목록(-, 1.; 들여쓰기로 중첩), 코드 블록(```), 표, 인용(>), 구분선(---),
  인라인 코드(`), 굵게(**), 링크([글](주소)).
- 결과 파일은 CSS를 안에 담은 한 파일이라 인터넷 없이 열린다.
"""

import html
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

LIST_RE = re.compile(r"^(\s*)([-*]|\d+\.)\s+(.*)$")
HEADING_RE = re.compile(r"^(#{1,6})\s+(.*)$")
TABLE_SEP_RE = re.compile(r"^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)*\|?\s*$")


def inline(text):
    # 코드 조각을 먼저 자리표시자로 빼 두어야 굵게(**)가 코드를 감싸도 깨지지 않는다.
    codes = []

    def keep(m):
        codes.append("<code>" + html.escape(m.group(1)) + "</code>")
        return "\x00{}\x00".format(len(codes) - 1)

    s = re.sub(r"`([^`]*)`", keep, text)
    s = html.escape(s, quote=False)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(
        r"\[([^\]]+)\]\(([^)\s]+)\)",
        lambda m: '<a href="{}" target="_blank" rel="noopener">{}</a>'.format(m.group(2), m.group(1)),
        s,
    )
    return re.sub(r"\x00(\d+)\x00", lambda m: codes[int(m.group(1))], s)


def indent_of(line):
    return len(line) - len(line.lstrip(" "))


def is_fence(line):
    return line.strip().startswith("```")


class Renderer:
    def __init__(self):
        self.toc = []
        self.ids = 0

    def heading(self, level, text):
        self.ids += 1
        hid = "s{}".format(self.ids)
        if level in (2, 3):
            self.toc.append((level, hid, text))
        return '<h{0} id="{1}">{2}</h{0}>'.format(level, hid, inline(text))

    def starts_block(self, lines, i):
        line = lines[i]
        s = line.strip()
        return (
            not s
            or is_fence(line)
            or HEADING_RE.match(line)
            or s == "---"
            or s.startswith(">")
            or LIST_RE.match(line)
            or (s.startswith("|") and i + 1 < len(lines) and TABLE_SEP_RE.match(lines[i + 1]))
        )

    def render(self, lines):
        out = []
        i = 0
        n = len(lines)
        while i < n:
            line = lines[i]
            s = line.strip()
            if not s:
                i += 1
                continue

            if is_fence(line):
                ind = indent_of(line)
                lang = s[3:].strip()
                i += 1
                code = []
                while i < n and not (is_fence(lines[i]) and lines[i].strip() == "```"):
                    code.append(lines[i][ind:] if indent_of(lines[i]) >= ind else lines[i].lstrip())
                    i += 1
                i += 1
                cls = ' class="lang-{}"'.format(html.escape(lang)) if lang else ""
                out.append("<pre><code{}>{}</code></pre>".format(cls, html.escape("\n".join(code))))
                continue

            m = HEADING_RE.match(line)
            if m:
                out.append(self.heading(len(m.group(1)), m.group(2).strip()))
                i += 1
                continue

            if s == "---":
                out.append("<hr>")
                i += 1
                continue

            if s.startswith("|") and i + 1 < n and TABLE_SEP_RE.match(lines[i + 1]):
                rows = []
                while i < n and lines[i].strip().startswith("|"):
                    rows.append(lines[i].strip())
                    i += 1
                out.append(self.table(rows))
                continue

            if s.startswith(">"):
                quote = []
                while i < n and lines[i].strip().startswith(">"):
                    quote.append(re.sub(r"^\s*>\s?", "", lines[i]))
                    i += 1
                out.append("<blockquote>" + self.render(quote) + "</blockquote>")
                continue

            if LIST_RE.match(line):
                html_list, i = self.list_block(lines, i)
                out.append(html_list)
                continue

            para = []
            while i < n and lines[i].strip() and not (para and self.starts_block(lines, i)):
                para.append(lines[i].strip())
                i += 1
            out.append("<p>" + inline(" ".join(para)) + "</p>")
        return "\n".join(out)

    def table(self, rows):
        def cells(row):
            row = row.strip()
            if row.startswith("|"):
                row = row[1:]
            if row.endswith("|"):
                row = row[:-1]
            return [c.strip() for c in row.split("|")]

        head = cells(rows[0])
        body = [cells(r) for r in rows[2:]]
        h = "".join("<th>{}</th>".format(inline(c)) for c in head)
        b = "".join(
            "<tr>" + "".join("<td>{}</td>".format(inline(c)) for c in r) + "</tr>" for r in body
        )
        return '<div class="table-wrap"><table><thead><tr>{}</tr></thead><tbody>{}</tbody></table></div>'.format(h, b)

    def list_block(self, lines, i):
        first = LIST_RE.match(lines[i])
        base = len(first.group(1))
        ordered = first.group(2)[0].isdigit()
        items = []
        n = len(lines)
        while i < n:
            m = LIST_RE.match(lines[i])
            if not m or len(m.group(1)) != base or m.group(2)[0].isdigit() != ordered:
                break
            content_col = len(m.group(1)) + len(m.group(2)) + 1
            item = [m.group(3)]
            i += 1
            while i < n:
                line = lines[i]
                if not line.strip():
                    j = i + 1
                    while j < n and not lines[j].strip():
                        j += 1
                    if j < n and indent_of(lines[j]) > base:
                        item.extend([""] * (j - i))
                        i = j
                        continue
                    break
                if indent_of(line) <= base:
                    break
                item.append(line[content_col:] if indent_of(line) >= content_col else line.lstrip())
                i += 1
            items.append(item)

        tag = "ol" if ordered else "ul"
        parts = []
        for item in items:
            text_lines = []
            k = 0
            while k < len(item) and item[k].strip() and not (k and self.starts_block(item, k)):
                text_lines.append(item[k].strip())
                k += 1
            body = inline(" ".join(text_lines))
            rest = item[k:]
            if any(x.strip() for x in rest):
                body += "\n" + self.render(rest)
            parts.append("<li>" + body + "</li>")
        return "<{0}>{1}</{0}>".format(tag, "".join(parts)), i


CSS = """
:root { --fg:#1f2328; --muted:#59636e; --line:#d1d9e0; --bg:#ffffff; --soft:#f6f8fa; --accent:#0969da; }
* { box-sizing:border-box; }
body { margin:0; color:var(--fg); background:var(--bg); font:16px/1.7 -apple-system,BlinkMacSystemFont,"Apple SD Gothic Neo","Malgun Gothic","맑은 고딕",sans-serif; }
.layout { display:flex; max-width:1240px; margin:0 auto; }
nav { position:sticky; top:0; align-self:flex-start; width:270px; max-height:100vh; overflow-y:auto; padding:28px 16px 28px 24px; border-right:1px solid var(--line); font-size:14px; }
nav .title { font-weight:700; margin-bottom:10px; }
nav a { display:block; color:var(--muted); text-decoration:none; padding:3px 0; }
nav a:hover { color:var(--accent); }
nav a.l3 { padding-left:14px; font-size:13px; }
main { flex:1; min-width:0; padding:28px 40px 80px; }
.notice { background:var(--soft); border:1px solid var(--line); border-radius:6px; padding:10px 14px; color:var(--muted); font-size:14px; }
h1 { font-size:30px; border-bottom:1px solid var(--line); padding-bottom:8px; }
h2 { font-size:23px; margin-top:44px; border-bottom:1px solid var(--line); padding-bottom:6px; }
h3 { font-size:18px; margin-top:30px; }
a { color:var(--accent); }
code { font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace; font-size:0.88em; background:var(--soft); border:1px solid var(--line); border-radius:4px; padding:1px 5px; }
pre { background:var(--soft); border:1px solid var(--line); border-radius:6px; padding:12px 14px; overflow-x:auto; line-height:1.5; }
pre code { background:none; border:0; padding:0; font-size:14px; }
.table-wrap { overflow-x:auto; margin:12px 0; }
table { border-collapse:collapse; width:100%; font-size:15px; }
th, td { border:1px solid var(--line); padding:7px 10px; text-align:left; vertical-align:top; }
th { background:var(--soft); }
blockquote { margin:12px 0; padding:4px 14px; border-left:4px solid var(--line); color:var(--muted); }
hr { display:none; }
li { margin:3px 0; }
li > ul, li > ol, li > pre { margin-top:4px; }
@media (max-width:860px) { nav { display:none; } main { padding:20px; } }
@media print { nav, .notice { display:none; } main { padding:0; } }
"""


def build(src, dst):
    text = src.read_text(encoding="utf-8")
    r = Renderer()
    body = r.render(text.splitlines())
    title = next((l[2:].strip() for l in text.splitlines() if l.startswith("# ")), "README")
    toc = "".join(
        '<a class="l{}" href="#{}">{}</a>'.format(level, hid, html.escape(re.sub(r"[`*]", "", t)))
        for level, hid, t in r.toc
    )
    page = """<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>{css}</style>
</head>
<body>
<div class="layout">
<nav><div class="title">목차</div>{toc}</nav>
<main>
<p class="notice">이 파일은 <code>{src}</code>에서 자동으로 만든 읽기용 문서다. 내용을 고칠 때는 <code>{src}</code>를 고친 뒤 다시 만든다.</p>
{body}
</main>
</div>
</body>
</html>
""".format(title=html.escape(title), css=CSS, toc=toc, src=html.escape(src.name), body=body)
    dst.write_text(page, encoding="utf-8")
    print("[readme-html] {} -> {}".format(src.name, dst))


if __name__ == "__main__":
    if len(sys.argv) == 3:
        build(Path(sys.argv[1]), Path(sys.argv[2]))
    elif len(sys.argv) == 1:
        build(ROOT / "README.md", ROOT / "README.html")
    else:
        print(__doc__)
        sys.exit(2)
