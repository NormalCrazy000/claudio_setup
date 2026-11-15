#!/usr/bin/env python3
"""Validate every skill in skills/ against the Agent Skills spec and repo conventions.

Usage: python3 scripts/validate.py [skill-dir ...]
Exit code 0 if no errors (warnings allowed), 1 otherwise. No dependencies.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / "skills"
README = ROOT / "README.md"

# Limits from the Agent Skills spec (agentskills.io/specification) and
# Anthropic's authoring best practices.
NAME_MAX = 64
DESCRIPTION_MAX = 1024
COMPATIBILITY_MAX = 500
BODY_MAX_LINES = 500  # hard limit recommended by the spec
BODY_WARN_LINES = 300  # repo convention: keep skills short
REFERENCE_TOC_LINES = 100  # longer reference files need a "Contents" section
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
RESERVED_WORDS = ("anthropic", "claude")
XML_TAG_RE = re.compile(r"<[A-Za-z/][^>]*>")
LINK_RE = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
FENCE_RE = re.compile(r"^```.*?^```", re.MULTILINE | re.DOTALL)


def links(markdown: str) -> list[str]:
    """Link targets outside fenced code blocks (those are examples, not links)."""
    return LINK_RE.findall(FENCE_RE.sub("", markdown))


def parse_frontmatter(text: str) -> tuple[dict[str, str], str] | None:
    """Parse a minimal YAML frontmatter: top-level `key: value` pairs.

    Indented lines (e.g. under `metadata:`) are attached to their parent key
    as raw text; that is enough for the checks done here.
    """
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end == -1:
        return None
    raw, body = text[4:end], text[end + 4 :].lstrip("\n")
    fields: dict[str, str] = {}
    key = None
    for line in raw.splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line[0] in " \t" and key:
            fields[key] += "\n" + line
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        key = key.strip()
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        fields[key] = value
    return fields, body


def check_skill(skill_dir: Path) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        return ["missing SKILL.md"], warnings

    text = skill_md.read_text(encoding="utf-8")
    parsed = parse_frontmatter(text)
    if parsed is None:
        return ["SKILL.md must start with a `---` YAML frontmatter block closed by `---`"], warnings
    fields, body = parsed

    # name
    name = fields.get("name", "")
    if not name:
        errors.append("frontmatter: `name` is required")
    else:
        if len(name) > NAME_MAX:
            errors.append(f"name: {len(name)} chars, max {NAME_MAX}")
        if not NAME_RE.match(name):
            errors.append(f"name `{name}`: only a-z, 0-9 and single hyphens, no leading/trailing hyphen")
        if name != skill_dir.name:
            errors.append(f"name `{name}` must match folder name `{skill_dir.name}`")
        if any(w in name for w in RESERVED_WORDS):
            errors.append(f"name `{name}` must not contain reserved words {RESERVED_WORDS}")

    # description
    desc = fields.get("description", "")
    if not desc:
        errors.append("frontmatter: `description` is required")
    else:
        if len(desc) > DESCRIPTION_MAX:
            errors.append(f"description: {len(desc)} chars, max {DESCRIPTION_MAX}")
        if XML_TAG_RE.search(desc):
            errors.append("description must not contain XML/HTML tags")
        if not re.search(r"\buse (when|whenever|before|for|if)\b", desc, re.IGNORECASE):
            warnings.append("description should say when to use the skill (e.g. 'Use when ...')")
        if re.match(r"^(I|You)\b", desc):
            warnings.append("description should be in third person (not 'I ...' / 'You ...')")

    comp = fields.get("compatibility")
    if comp is not None and not (1 <= len(comp) <= COMPATIBILITY_MAX):
        errors.append(f"compatibility: must be 1-{COMPATIBILITY_MAX} chars")

    # body
    if "<!--" in body and "HOW TO USE THIS TEMPLATE" in body:
        errors.append("template instructions comment still present in body")
    n_lines = len(body.splitlines())
    if n_lines > BODY_MAX_LINES:
        errors.append(f"body: {n_lines} lines, max {BODY_MAX_LINES}; move detail to references/")
    elif n_lines > BODY_WARN_LINES:
        warnings.append(f"body: {n_lines} lines; consider moving detail to references/")

    # links from SKILL.md must exist and stay inside the skill folder
    for target in links(body):
        if re.match(r"^[a-z]+://|^#|^mailto:", target):
            continue
        path = (skill_dir / target.split("#")[0]).resolve()
        if not path.exists():
            errors.append(f"broken link: {target}")
        elif skill_dir.resolve() not in path.parents:
            warnings.append(f"link leaves the skill folder (not portable): {target}")

    # reference files: one level deep, TOC when long
    for ref in skill_dir.rglob("*.md"):
        if ref == skill_md:
            continue
        ref_text = ref.read_text(encoding="utf-8")
        rel = ref.relative_to(skill_dir)
        if ref.name not in body and str(rel) not in body:
            warnings.append(f"{rel} is never referenced from SKILL.md")
        if len(ref_text.splitlines()) > REFERENCE_TOC_LINES and "## Contents" not in ref_text:
            warnings.append(f"{rel}: over {REFERENCE_TOC_LINES} lines, add a '## Contents' section")
        if rel.parts[0] == "assets":
            continue  # assets are templates/data, their links are content
        for target in links(ref_text):
            if target.endswith(".md") and not re.match(r"^[a-z]+://", target):
                warnings.append(f"{rel} links to {target}: keep references one level deep from SKILL.md")

    if "\\" in "".join(links(body)):
        errors.append("use forward slashes in file paths")

    return errors, warnings


def main(argv: list[str]) -> int:
    if argv:
        dirs = [Path(a).resolve() for a in argv]
    else:
        dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir() and not p.name.startswith((".", "_")))

    readme = README.read_text(encoding="utf-8") if README.is_file() else ""
    total_errors = 0
    for d in dirs:
        errors, warnings = check_skill(d)
        if readme and f"skills/{d.name}/" not in readme:
            warnings.append("not listed in README.md")
        status = "FAIL" if errors else ("WARN" if warnings else "OK")
        print(f"[{status}] {d.name}")
        for e in errors:
            print(f"    error:   {e}")
        for w in warnings:
            print(f"    warning: {w}")
        total_errors += len(errors)

    print(f"\n{len(dirs)} skill(s) checked, {total_errors} error(s)")
    return 1 if total_errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
