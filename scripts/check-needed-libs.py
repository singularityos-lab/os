#!/usr/bin/env python3

import sys
from pathlib import Path

from elfdyn import candidates, library_dirs, read_elf, resolve


def main() -> int:
    root = Path(sys.argv[1])
    dirs = library_dirs(root)
    dirs += [root / extra.lstrip("/") for extra in sys.argv[2:]]
    missing = []
    for path in candidates(root):
        needed, paths = read_elf(path)
        for name in needed:
            if resolve(root, name, paths, dirs, path.parent) is None:
                missing.append((str(path.relative_to(root)), name))
    for entry, name in sorted(missing):
        print(f"check-needed-libs: /{entry} needs {name}, not in the image")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
