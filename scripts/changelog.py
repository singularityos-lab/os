#!/usr/bin/env python3
"""Write the changelog of a release to the update feed and its notes in Markdown.

usage: changelog.py CHANGES FOLDER VERSION PRODUCT BUILD NOTES

CHANGES is release/changelog.json: the changes of the system and the releases of the desktop
that the build brings. A release without changes, or with those of another release, is refused.
"""
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

KINDS = {"added": "New", "improved": "Improved", "fixed": "Fixed", "removed": "Removed"}


def refuse(reason):
    raise SystemExit(f"release/changelog.json: {reason}")


def main():
    source, folder, version, product, build, notes = sys.argv[1:]
    written = json.loads(Path(source).read_text())
    changes, desktop = written.get("changes", []), written.get("desktop", [])
    if not changes and not desktop:
        refuse("says nothing about this release")
    for change in changes:
        if change.keys() != {"kind", "area", "text"} or change["kind"] not in KINDS or not change["text"].strip():
            refuse(f"has an incomplete change: {change}")
    for name in desktop:
        if not re.fullmatch(r"\d{4}\.\d{1,2}\.\d+(-\d+)?", name):
            refuse(f"names the desktop {name}")
    folder = Path(folder)
    target = folder / f"{version}.json"
    for other in folder.glob("v*.json"):
        known = json.loads(other.read_text())
        if other != target and (known["changes"], known.get("desktop", [])) == (changes, desktop):
            refuse(f"still has the changes of {other.stem}")
    release = {"version": version, "product": product, "build": build,
               "date": datetime.now(timezone.utc).strftime("%Y-%m-%d")}
    if desktop:
        release["desktop"] = desktop
    release["changes"] = changes
    folder.mkdir(exist_ok=True)
    if not target.exists():
        target.write_text(json.dumps(release, indent=2, ensure_ascii=False) + "\n")
    lines = []
    for kind, title in KINDS.items():
        texts = [f"- **{change['area']}**: {change['text']}" for change in changes if change["kind"] == kind]
        if texts:
            lines += [f"### {title}", "", *texts, ""]
    if desktop:
        lines += [f"Includes Sinty Desktop {desktop[0]}: https://sinty.dev/desktop/releases/#{desktop[0]}", ""]
    lines.append(f"Full changelog: https://sinty.dev/builds/#{version}")
    Path(notes).write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
