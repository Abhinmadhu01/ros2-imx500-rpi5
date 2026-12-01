#!/usr/bin/env python3
"""Check local relative links, HTML asset paths, and heading anchors in Markdown files."""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path
from urllib.parse import unquote

HEADING_RE = re.compile(r"^\s{0,3}(#{1,6})\s+(.+?)\s*#*\s*$")
FENCE_RE = re.compile(r"^\s*(`{3,}|~{3,})")
HTML_ATTR_RE = re.compile(r"""<(?:img|a)\b[^>]*?\b(?:src|href)\s*=\s*["']([^"']*)["']""", re.IGNORECASE)
INLINE_CODE_RE = re.compile(r"`[^`]*`")


def github_slug(heading: str) -> str:
    """Convert a Markdown heading into a GitHub-style anchor slug."""
    text = re.sub(r"<[^>]+>", "", heading)
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = text.strip().lower()
    out = []
    for ch in text:
        if ch.isalnum() or ch in (" ", "-", "_"):
            out.append("-" if ch == " " else ch)
    return "".join(out)


def collect_headings(md_path: Path) -> set[str]:
    """Return all GitHub-style heading anchors present in a Markdown file."""
    anchors: set[str] = set()
    counts: dict[str, int] = {}
    in_fence = False
    fence_char = ""
    for line in md_path.read_text(encoding="utf-8").splitlines():
        fence = FENCE_RE.match(line)
        if fence:
            marker = fence.group(1)
            if not in_fence:
                in_fence = True
                fence_char = marker[0]
            elif marker[0] == fence_char:
                in_fence = False
            continue
        if in_fence:
            continue
        m = HEADING_RE.match(line)
        if m:
            base = github_slug(m.group(2))
            if base in counts:
                counts[base] += 1
                anchors.add(f"{base}-{counts[base]}")
            else:
                counts[base] = 0
                anchors.add(base)
    return anchors


def extract_md_links(line: str) -> list[str]:
    """Extract link targets from [text](target) outside inline code spans."""
    cleaned = INLINE_CODE_RE.sub("", line)
    targets: list[str] = []
    i = 0
    n = len(cleaned)
    while i < n:
        if cleaned[i] == "]" and i + 1 < n and cleaned[i + 1] == "(":
            j = i + 2
            depth = 1
            while j < n and depth > 0:
                if cleaned[j] == "(":
                    depth += 1
                elif cleaned[j] == ")":
                    depth -= 1
                j += 1
            if depth == 0:
                raw = cleaned[i + 2 : j - 1].strip()
                # Strip optional title: url "title"
                if raw and not raw.startswith("<"):
                    raw = raw.split()[0]
                elif raw.startswith("<") and ">" in raw:
                    raw = raw[1 : raw.index(">")]
                targets.append(raw)
                i = j
                continue
        i += 1
    return targets


def check_repo(root: Path) -> list[str]:
    """Validate all Markdown files under root and return a list of error strings."""
    errors: list[str] = []
    md_files = sorted(
        p for p in root.rglob("*.md")
        if ".git" not in p.parts
    )
    heading_cache: dict[Path, set[str]] = {}

    def get_anchors(path: Path) -> set[str]:
        if path not in heading_cache:
            heading_cache[path] = collect_headings(path)
        return heading_cache[path]

    for md_file in md_files:
        rel_file = md_file.relative_to(root)
        in_fence = False
        fence_char = ""
        for lineno, line in enumerate(md_file.read_text(encoding="utf-8").splitlines(), 1):
            fence = FENCE_RE.match(line)
            if fence:
                marker = fence.group(1)
                if not in_fence:
                    in_fence = True
                    fence_char = marker[0]
                elif marker[0] == fence_char:
                    in_fence = False
                continue
            if in_fence:
                continue

            targets = extract_md_links(line)
            for html_match in HTML_ATTR_RE.finditer(INLINE_CODE_RE.sub("", line)):
                targets.append(html_match.group(1).strip())

            for target in targets:
                if target == "":
                    errors.append(f"{rel_file}:{lineno}: empty link target")
                    continue
                if target.startswith(("http://", "https://", "mailto:", "data:")):
                    continue
                path_part, _, frag = target.partition("#")
                path_part = unquote(path_part)
                frag = unquote(frag)

                if path_part == "":
                    target_path = md_file
                else:
                    target_path = (md_file.parent / path_part).resolve()
                    if not target_path.exists():
                        errors.append(f"{rel_file}:{lineno}: missing target '{target}'")
                        continue

                if frag and target_path.is_file() and target_path.suffix.lower() == ".md":
                    anchors = get_anchors(target_path)
                    if frag.lower() not in anchors:
                        errors.append(
                            f"{rel_file}:{lineno}: missing anchor '#{frag}' in {target_path.relative_to(root)}"
                        )
    return errors


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    os.chdir(root)
    errors = check_repo(root)
    if errors:
        print("Broken Markdown links found:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    md_count = len([p for p in root.rglob("*.md") if ".git" not in p.parts])
    print(f"OK: checked {md_count} Markdown files, no broken local links or anchors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
