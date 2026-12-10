#!/usr/bin/env python3

import os
import struct
import sys
from pathlib import Path

SIT = "libsit-1.so"
GTK = ("libgtk-4.so", "libgtk-3.so")
PT_DYNAMIC = 2
DT_NEEDED = 1
DT_STRTAB = 5
DT_RPATH = 15
DT_RUNPATH = 29
PT_LOAD = 1


def dynamic_entries(data: bytes) -> tuple[list[str], list[str]]:
    if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        return [], []
    phoff = struct.unpack_from("<Q", data, 0x20)[0]
    phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    loads = []
    dynamic = None
    for index in range(phnum):
        kind, _, offset, vaddr, _, filesz, _, _ = struct.unpack_from(
            "<IIQQQQQQ", data, phoff + index * phentsize
        )
        if kind == PT_LOAD:
            loads.append((vaddr, offset, filesz))
        if kind == PT_DYNAMIC:
            dynamic = (offset, filesz)
    if dynamic is None:
        return [], []

    def file_offset(address: int) -> int | None:
        for vaddr, offset, size in loads:
            if vaddr <= address < vaddr + size:
                return offset + address - vaddr
        return None

    entries = []
    strtab = None
    position, end = dynamic[0], dynamic[0] + dynamic[1]
    while position + 16 <= end:
        tag, value = struct.unpack_from("<qQ", data, position)
        position += 16
        if tag == 0:
            break
        if tag == DT_STRTAB:
            strtab = file_offset(value)
        entries.append((tag, value))
    if strtab is None:
        return [], []

    def text(offset: int) -> str:
        stop = data.index(b"\0", strtab + offset)
        return data[strtab + offset:stop].decode(errors="replace")

    needed = [text(value) for tag, value in entries if tag == DT_NEEDED]
    paths = []
    for tag, value in entries:
        if tag in (DT_RPATH, DT_RUNPATH):
            paths.extend(part for part in text(value).split(":") if part)
    return needed, paths


def read_elf(path: Path) -> tuple[list[str], list[str]]:
    try:
        with path.open("rb") as handle:
            if handle.read(4) != b"\x7fELF":
                return [], []
        return dynamic_entries(path.read_bytes())
    except OSError:
        return [], []


def library_dirs(root: Path) -> list[Path]:
    dirs = [root / "usr/lib", root / "lib", root / "usr/lib64", root / "lib64"]
    for base in (root / "usr/lib", root / "lib"):
        if base.is_dir():
            dirs.extend(
                entry for entry in base.iterdir()
                if entry.is_dir() and entry.name.endswith("-linux-gnu")
            )
    return dirs


def resolve(root: Path, name: str, extra: list[str], dirs: list[Path]):
    candidates = [root / path.lstrip("/") / name for path in extra]
    candidates += [directory / name for directory in dirs]
    for candidate in candidates:
        if "$ORIGIN" in str(candidate):
            continue
        if candidate.exists():
            return candidate
    return None


def closure(root: Path, start: Path, dirs: list[Path], cache: dict) -> set:
    seen = set()
    pending = [start]
    while pending:
        current = pending.pop()
        key = str(current)
        if key in seen:
            continue
        seen.add(key)
        if key not in cache:
            cache[key] = read_elf(current)
        needed, paths = cache[key]
        for name in needed:
            seen.add(name)
            found = resolve(root, name, paths, dirs)
            if found is not None:
                pending.append(found)
    return {os.path.basename(entry) for entry in seen}


def candidates(root: Path):
    for folder in ("usr/bin", "usr/sbin", "usr/libexec", "bin", "sbin"):
        base = root / folder
        if base.is_dir():
            for path in base.rglob("*"):
                if path.is_file() and not path.is_symlink():
                    yield path
    for folder in ("usr/lib", "lib"):
        base = root / folder
        if base.is_dir():
            for path in base.rglob("*.so*"):
                if path.is_file() and not path.is_symlink():
                    yield path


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
