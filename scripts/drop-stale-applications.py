#!/usr/bin/env python3
"""Removes the build trees of the applications linked to a toolkit that is not in the target."""
import re
import shutil
import sys
from pathlib import Path

from elfdyn import dynamic_entries

TOOLKIT = re.compile(r"^lib(foundation-runtime|sit|sinty)[a-z0-9.]*\.so\.[0-9a-f]{64}$")


def main():
    output = Path(sys.argv[1])
    present = {p.name for p in (output / "target/usr/lib").iterdir()}
    for programs in sorted((output / "build").glob("*/build-foundation")):
        for program in sorted(p for p in programs.iterdir() if p.is_file()):
            needed, _ = dynamic_entries(program.read_bytes())
            missing = [n for n in needed if TOOLKIT.match(n) and n not in present]
            if missing:
                print(f"{program.name} needs {missing[0][:40]}: building {programs.parent.name} again")
                shutil.rmtree(programs.parent)
                break


if __name__ == "__main__":
    main()
