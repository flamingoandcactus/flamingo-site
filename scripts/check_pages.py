#!/usr/bin/env python3
"""Check the built pages in site/ for mistakes that a program can see.

    python3 scripts/check_pages.py

It fails when:
  * a link or an image inside the site points to a file that does not exist;
  * a link to a heading (page.html#name) names an id that the page does not have
    (a page whose own script reads location.hash is skipped: it finds the place itself);
  * an image has no alt attribute (alt="" is correct for a decorative image);
  * a file that git tracks holds something that looks like a private key or an access token.

It uses the Python standard library only, needs no network and changes no file.
Links to other websites are not checked, because the gate must not depend on them.
"""

from __future__ import annotations

import re
import subprocess
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
UPLOADS = ROOT / "assets" / "uploads"  # the build copies this folder to site/uploads, which git ignores

SECRETS = re.compile(
    rb"-----BEGIN [A-Z ]*PRIVATE KEY-----"
    rb"|\bAKIA[0-9A-Z]{16}\b"
    rb"|\bgh[pousr]_[A-Za-z0-9]{36}"
    rb"|\bgithub_pat_[A-Za-z0-9_]{50}"
    rb"|\bsk-[A-Za-z0-9_-]{32}"
    rb"|\bxox[abprs]-[A-Za-z0-9-]{20}"
)


class Page(HTMLParser):
    """The ids, the links and the images with no alt attribute of one page."""

    def __init__(self, text: str) -> None:
        super().__init__(convert_charrefs=True)
        self.ids: set[str] = set()
        self.links: list[tuple[int, str]] = []
        self.no_alt: list[tuple[int, str]] = []
        self.finds_ids_by_script = "location.hash" in text
        self.feed(text)

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = dict(attrs)
        line = self.getpos()[0]
        self.ids.update(value for key in ("id", "name") if (value := values.get(key)))
        self.links += [(line, value) for key in ("href", "src") if (value := values.get(key))]
        if tag == "img" and "alt" not in values:
            self.no_alt.append((line, values.get("src") or "?"))


def target_of(page: Path, path: str) -> Path:
    """The file that a link of the page names."""
    target = SITE / path.lstrip("/") if path.startswith("/") else page.parent / path
    target = target.resolve()
    if target.is_relative_to(SITE / "uploads"):
        target = UPLOADS / target.relative_to(SITE / "uploads")
    return target / "index.html" if target.is_dir() else target


def page_problems(pages: dict[Path, Page]) -> list[str]:
    problems = []
    for path, page in pages.items():
        name = path.relative_to(ROOT)
        problems += [f"{name}:{line}: image has no alt attribute: {src}" for line, src in page.no_alt]
        for line, link in page.links:
            parts = urlsplit(link)
            if parts.scheme or parts.netloc:
                continue
            target = target_of(path, unquote(parts.path)) if parts.path else path
            if not target.is_file():
                problems.append(f"{name}:{line}: link to a missing file: {link}")
            elif parts.fragment and target in pages and not pages[target].finds_ids_by_script:
                if unquote(parts.fragment) not in pages[target].ids | {"top"}:
                    problems.append(f"{name}:{line}: link to a missing id: {link}")
    return problems


def secret_problems() -> list[str]:
    listed = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, stdout=subprocess.PIPE, check=True).stdout
    files = [ROOT / name.decode() for name in listed.split(b"\0") if name]
    return [
        f"{path.relative_to(ROOT)}: looks like it holds a private key or an access token"
        for path in files
        if path.is_file() and SECRETS.search(path.read_bytes())
    ]


def main() -> int:
    pages = {path: Page(path.read_text(encoding="utf-8")) for path in sorted(SITE.rglob("*.html"))}
    if not pages:
        print("FAIL  site/ has no page. Build the site first.")
        return 1

    problems = page_problems(pages) + secret_problems()
    for problem in problems:
        print(problem)
    links = sum(len(page.links) for page in pages.values())
    print(f"{'FAIL' if problems else 'PASS'}  {len(pages)} pages, {links} links, {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
