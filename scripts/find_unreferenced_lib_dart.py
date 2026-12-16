#!/usr/bin/env python3
"""List lib/*.dart files not reachable from lib/main.dart via import/export/part edges.

Excludes lib/flutter_gen/. Does not evaluate conditional (dart.library) exports;
siblings like flutter_test_detect_io.dart may appear unreachable while still
shipped via conditional export from flutter_test_detect.dart.

Usage (from repo root):
  python3 scripts/find_unreferenced_lib_dart.py
"""

from __future__ import annotations

import re
import sys
from collections import deque
from pathlib import Path

LIB = Path(__file__).resolve().parent.parent / "lib"
EXCLUDE_PARTS = {"flutter_gen"}
IMPORT_RE = re.compile(r"^import\s+['\"]([^'\"]+)['\"]", re.M)
EXPORT_RE = re.compile(r"^export\s+['\"]([^'\"]+)['\"]", re.M)
PART_RE = re.compile(r"^part\s+['\"]([^'\"]+)['\"]", re.M)


def dart_files() -> set[Path]:
    out: set[Path] = set()
    for p in LIB.rglob("*.dart"):
        if any(x in p.parts for x in EXCLUDE_PARTS):
            continue
        out.add(p.resolve())
    return out


def resolve_import(from_file: Path, spec: str, files: set[Path]) -> Path | None:
    if spec.startswith("package:nonna_app/"):
        rel = spec[len("package:nonna_app/") :]
        target = (LIB / rel).resolve()
        if not str(target).endswith(".dart"):
            target = Path(str(target) + ".dart")
        return target if target in files else None
    if spec.startswith("dart:") or (
        spec.startswith("package:") and not spec.startswith("package:nonna_app/")
    ):
        return None
    target = (from_file.parent / spec).resolve()
    return target if target in files else None


def deps_of(path: Path, files: set[Path]) -> set[Path]:
    text = path.read_text(encoding="utf-8", errors="ignore")
    specs = (
        IMPORT_RE.findall(text)
        + EXPORT_RE.findall(text)
        + PART_RE.findall(text)
    )
    found: set[Path] = set()
    for spec in specs:
        t = resolve_import(path, spec, files)
        if t:
            found.add(t)
    return found


def unreachable_from_main(files: set[Path]) -> list[Path]:
    start = (LIB / "main.dart").resolve()
    if start not in files:
        print("main.dart not found", file=sys.stderr)
        sys.exit(1)
    reachable: set[Path] = set()
    q: deque[Path] = deque([start])
    while q:
        n = q.popleft()
        if n in reachable:
            continue
        reachable.add(n)
        for d in deps_of(n, files):
            if d not in reachable:
                q.append(d)
    return sorted(files - reachable, key=lambda p: str(p.relative_to(LIB)))


def main() -> None:
    files = dart_files()
    dead = unreachable_from_main(files)
    print(f"lib dart files (excl. flutter_gen): {len(files)}")
    print(f"unreachable from main.dart: {len(dead)}")
    for p in dead:
        print(p.relative_to(LIB))


if __name__ == "__main__":
    main()
