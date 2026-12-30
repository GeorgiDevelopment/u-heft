#!/usr/bin/env python3
"""Baut die Projektseite (GitHub Pages) nach site/public/.

    python3 site/build.py

Quellen: site/src/*.html (Seiteninhalt, erste Kommentare = Titel und Beschreibung), site/src/style.css, site/src/img/
und die Datenschutzerklärung site/datenschutz.md (privates Projekt). Nur Standardbibliothek, keine Abhängigkeiten.
"""

from __future__ import annotations

import html
import re
import shutil
from pathlib import Path

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
SRC = SITE / "src"
OUT = SITE / "public"

LAYOUT = """<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{description}">
<meta name="referrer" content="no-referrer">
<meta property="og:type" content="website">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{description}">
<meta property="og:image" content="https://georgidevelopment.github.io/u-heft/img/social-preview.png">
<meta property="og:image:width" content="1280">
<meta property="og:image:height" content="640">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="{base}img/icon.png">
<link rel="stylesheet" href="{base}style.css">
</head>
<body>
<a class="skip" href="#inhalt">Zum Inhalt</a>
<header class="top"><div class="wrap">
  <a class="brand" href="{base}"><img src="{base}img/icon.png" alt="" width="32" height="32">U-Heft</a>
  <nav aria-label="Seiten"><a href="{base}#iphone">App laden</a><a href="{base}#hilfe">Hilfe</a><a href="{base}datenschutz/">Datenschutz</a></nav>
</div></header>
<main id="inhalt"><div class="wrap">
{body}
</div></main>
<footer class="bottom"><div class="wrap">
  <p>U-Heft – ein privates, nicht kommerzielles Projekt von Julius Georgi.</p>
  <p><a href="{base}impressum/">Impressum</a> · <a href="{base}datenschutz/">Datenschutz</a></p>
</div></footer>
</body>
</html>
"""


def meta(source: str, key: str) -> str:
    match = re.search(rf"<!--\s*{key}:\s*(.*?)\s*-->", source)
    if not match:
        raise SystemExit(f"Kommentar '{key}:' fehlt")
    return match.group(1)


def page(source: str, base: str) -> str:
    body = re.sub(r"^\s*(<!--.*?-->\s*)+", "", source, flags=re.S)
    return LAYOUT.format(
        title=html.escape(meta(source, "title")),
        description=html.escape(meta(source, "description")),
        base=base,
        body=body.strip(),
    )


def inline(text: str) -> str:
    text = html.escape(text, quote=False)
    text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2" rel="noopener noreferrer">\1</a>', text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"`([^`]+)`", r"<code>\1</code>", text)
    return re.sub(r"\b([\w.+-]+@[\w-]+\.[\w.-]+\w)\b", r'<a href="mailto:\1">\1</a>', text)


def markdown(text: str) -> str:
    """Kleiner Umsetzer für die Datenschutzerklärung: Überschriften, Absätze, Listen, fett, Code, Links."""
    out: list[str] = []
    para: list[str] = []
    items: list[str] = []

    def flush() -> None:
        if para:
            out.append(f"<p>{inline(' '.join(para))}</p>")
            para.clear()
        if items:
            out.append("<ul>" + "".join(f"<li>{inline(i)}</li>" for i in items) + "</ul>")
            items.clear()

    for line in text.splitlines():
        if not line.strip():
            flush()
        elif line.startswith("#"):
            flush()
            level = len(line) - len(line.lstrip("#"))
            out.append(f"<h{level}>{inline(line[level:].strip())}</h{level}>")
        elif line.startswith("- "):
            if para:
                flush()
            items.append(line[2:].strip())
        elif items and line.startswith("  "):
            items[-1] += " " + line.strip()
        else:
            para.append(line.strip())
    flush()
    return "\n".join(out)


def privacy() -> str:
    text = (ROOT / "site" / "datenschutz.md").read_text(encoding="utf-8")
    text = re.sub(r"^(> .*\n)+\n?", "", text, flags=re.M)  # Hinweis für Entwickler entfällt
    if re.search(r"\[[^\]\n]+\](?!\()", text):
        raise SystemExit("Platzhalter in site/datenschutz.md – nicht veröffentlichen")
    return (
        "<!-- title: Datenschutzerklärung – U-Heft -->\n"
        "<!-- description: Datenschutzerklärung der App U-Heft und dieser Seite. -->\n"
        f'<article class="text">\n{markdown(text)}\n</article>'
    )


def main() -> None:
    if OUT.exists():
        shutil.rmtree(OUT)
    shutil.copytree(SRC / "img", OUT / "img")
    shutil.copy(SRC / "style.css", OUT / "style.css")
    (OUT / ".nojekyll").write_text("")
    pages = {
        "index.html": ((SRC / "index.html").read_text(encoding="utf-8"), ""),
        "impressum/index.html": ((SRC / "impressum.html").read_text(encoding="utf-8"), "../"),
        "datenschutz/index.html": (privacy(), "../"),
    }
    for name, (source, base) in pages.items():
        target = OUT / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(page(source, base), encoding="utf-8")
        print(f"geschrieben: {target.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
