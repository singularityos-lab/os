#!/usr/bin/env python3

import os
import re
import shlex
import sys
from pathlib import Path

UNIT_DIRS = ("etc/systemd/system", "usr/lib/systemd/system", "lib/systemd/system")
EXEC_KEYS = (
    "ExecCondition",
    "ExecStartPre",
    "ExecStart",
    "ExecStartPost",
    "ExecReload",
    "ExecStop",
    "ExecStopPost",
)
LOGIN_PROGRAMS = ("usr/libexec/sinty-logind",)
PROGRAM_PATH = re.compile(rb"^/(?:usr/)?(?:s?bin|libexec)/[A-Za-z0-9_.+-]+$")
CONFIG_PATH = re.compile(r"(?<![\w/.-])/(?:usr/)?(?:s?bin|libexec)/[A-Za-z0-9_.+-]+")


def resolve(root: Path, path: str, depth: int = 0) -> Path | None:
    if depth > 40:
        return None
    current = root
    parts = [part for part in path.split("/") if part]
    for index, part in enumerate(parts):
        candidate = current / part
        if candidate.is_symlink():
            link = os.readlink(candidate)
            rest = "/".join(parts[index + 1:])
            target = link
            if not link.startswith("/"):
                target = "/" + str(current.relative_to(root)) + "/" + link
            return resolve(root, os.path.normpath(target + "/" + rest), depth + 1)
        if not candidate.exists():
            return None
        current = candidate
    return current


def first_word(command: str) -> str:
    try:
        words = shlex.split(command)
    except ValueError:
        words = command.split()
    return words[0] if words else ""


def unit_file(root: Path, name: str) -> Path | None:
    for directory in UNIT_DIRS:
        candidate = root / directory / name
        if candidate.exists() or candidate.is_symlink():
            found = resolve(root, "/" + directory + "/" + name)
            if found is not None:
                return found
    if "@" in name:
        template = re.sub(r"@[^.]*\.", "@.", name)
        if template != name:
            return unit_file(root, template)
    return None


def enabled_units(root: Path) -> set[str]:
    names: set[str] = set()
    for directory in UNIT_DIRS:
        base = root / directory
        if not base.is_dir():
            continue
        for wants in base.glob("*.wants"):
            for entry in wants.iterdir():
                names.add(entry.name)
        for wants in base.glob("*.requires"):
            for entry in wants.iterdir():
                names.add(entry.name)
    return names


def unit_commands(root: Path) -> list[tuple[str, str]]:
    found: list[tuple[str, str]] = []
    for name in sorted(enabled_units(root)):
        path = unit_file(root, name)
        if path is None:
            continue
        for line in path.read_text(errors="replace").splitlines():
            key, _, value = line.partition("=")
            if key.strip() not in EXEC_KEYS:
                continue
            program = first_word(value.strip().lstrip("-@+!:"))
            found.append((program, "unit " + name))
    return found


def entry_commands(root: Path) -> list[tuple[str, str]]:
    found: list[tuple[str, str]] = []
    globs = (
        "usr/share/wayland-sessions/*.desktop",
        "usr/share/dbus-1/services/*.service",
        "usr/share/dbus-1/system-services/*.service",
    )
    for pattern in globs:
        for path in sorted(root.glob(pattern)):
            for line in path.read_text(errors="replace").splitlines():
                key, _, value = line.partition("=")
                if key.strip() not in ("Exec", "TryExec"):
                    continue
                found.append((first_word(value.strip()), str(path.relative_to(root))))
    return found


def greeter_commands(root: Path) -> list[tuple[str, str]]:
    found: list[tuple[str, str]] = []
    for relative in ("usr/share/sinty/greetd.toml", "etc/greetd/config.toml"):
        path = root / relative
        if not path.is_file():
            continue
        for match in re.finditer(r'^\s*command\s*=\s*"([^"]*)"', path.read_text(), re.M):
            found.append((first_word(match.group(1)), relative))
    return found


def compositor_commands(root: Path) -> list[tuple[str, str]]:
    found: list[tuple[str, str]] = []
    base = root / "usr/share/singularity"
    if not base.is_dir():
        return found
    for path in sorted(base.rglob("*")):
        if path.suffix not in (".xml", "") or not path.is_file():
            continue
        if path.suffix == "" and path.name != "autostart":
            continue
        for program in CONFIG_PATH.findall(path.read_text(errors="replace")):
            found.append((program, str(path.relative_to(root))))
    return found


def login_programs(root: Path) -> list[tuple[str, str]]:
    found: list[tuple[str, str]] = []
    for relative in LOGIN_PROGRAMS:
        path = root / relative
        if not path.is_file():
            continue
        for chunk in path.read_bytes().split(b"\0"):
            if PROGRAM_PATH.match(chunk):
                found.append((chunk.decode(), relative))
    return found


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: check-exec-paths.py TARGET_DIR", file=sys.stderr)
        return 2

    root = Path(sys.argv[1])
    commands = (
        unit_commands(root)
        + entry_commands(root)
        + greeter_commands(root)
        + compositor_commands(root)
        + login_programs(root)
    )
    missing: dict[str, set[str]] = {}
    for program, origin in commands:
        if not program.startswith("/"):
            continue
        target = resolve(root, program)
        if target is not None and target.is_file() and os.access(target, os.X_OK):
            continue
        missing.setdefault(program, set()).add(origin)

    for program in sorted(missing):
        origins = ", ".join(sorted(missing[program]))
        print(f"check-exec-paths: {program} is run by {origins} but is not "
              "an executable in the image", file=sys.stderr)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
