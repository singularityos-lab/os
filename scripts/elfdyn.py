import os
import struct
from pathlib import Path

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


def resolve(root: Path, name: str, extra: list[str], dirs: list[Path],
            origin: Path | None = None):
    found = []
    for path in extra:
        if "$ORIGIN" in path or "${ORIGIN}" in path:
            if origin is None:
                continue
            path = path.replace("${ORIGIN}", str(origin))
            path = path.replace("$ORIGIN", str(origin))
            found.append(Path(path) / name)
            continue
        found.append(root / path.lstrip("/") / name)
    found += [directory / name for directory in dirs]
    for candidate in found:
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
            found = resolve(root, name, paths, dirs, current.parent)
            if found is not None:
                pending.append(found)
    return {os.path.basename(entry) for entry in seen}


def candidates(root: Path):
    for folder in ("usr/bin", "usr/sbin", "usr/libexec", "bin", "sbin"):
        base = root / folder
        if base.is_dir() and not base.is_symlink():
            for path in base.rglob("*"):
                if path.is_file() and not path.is_symlink():
                    yield path
    for folder in ("usr/lib", "lib"):
        base = root / folder
        if base.is_dir() and not base.is_symlink():
            for path in base.rglob("*.so*"):
                if path.is_file() and not path.is_symlink():
                    yield path
