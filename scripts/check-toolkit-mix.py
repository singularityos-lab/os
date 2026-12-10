#!/usr/bin/env python3

import sys
from pathlib import Path

from elfdyn import candidates, closure, library_dirs

SIT = "libsit-1.so"
GTK = ("libgtk-4.so", "libgtk-3.so")


def main() -> int:
    root = Path(sys.argv[1])
    dirs = library_dirs(root)
    cache: dict = {}
    mixed = []
    for path in candidates(root):
        if path.name.startswith((SIT,) + GTK):
            continue
        names = closure(root, path, dirs, cache)
        has_sit = any(name.startswith(SIT) for name in names)
        has_gtk = any(name.startswith(GTK) for name in names)
        if has_sit and has_gtk:
            mixed.append(str(path.relative_to(root)))
    for entry in sorted(mixed):
        print(f"check-toolkit-mix: /{entry} loads both SIT and GTK")
    return 1 if mixed else 0


if __name__ == "__main__":
    sys.exit(main())
