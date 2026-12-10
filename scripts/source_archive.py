#!/usr/bin/env python3
"""Create a source-only archive from an explicit, auditable project allowlist."""
import hashlib
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ROOT_FILES = {"Native.swift", "Integration.swift", "FinanceVault.swift", "Export.swift",
              "build.sh", "VERSION", "README.md", "CHANGELOG.md", "CONTRIBUTING.md",
              "SECURITY.md", "LICENSE", ".gitignore"}
SOURCE_DIRS = {"web", "tests", "scripts", "docs", "assets", ".github"}
PRIVATE_NAMES = {"state.json", "calendar-cache.json", "finance-vault.json", ".env"}
SECRET = re.compile(r"ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{50,}|sk-[A-Za-z0-9]{24,}|-----BEGIN [A-Z ]*PRIVATE KEY-----")
TEXT_SUFFIXES = {".swift", ".js", ".cjs", ".css", ".html", ".md", ".yml", ".yaml", ".py", ".sh", ".json", ".txt"}


def source_files():
    candidates = [ROOT / name for name in ROOT_FILES]
    for directory in SOURCE_DIRS:
        candidates.extend(p for p in (ROOT / directory).rglob("*") if p.is_file())
    result = []
    for path in sorted(candidates):
        if not path.is_file():
            raise ValueError("Missing required source: " + path.name)
        relative = path.relative_to(ROOT)
        if path.is_symlink() or path.resolve().is_relative_to(ROOT) is False:
            raise ValueError("Source links are not included: " + str(relative))
        if any(part in {"__pycache__", ".DS_Store", ".build", "node_modules"} for part in relative.parts):
            continue
        if path.name in PRIVATE_NAMES or path.name.startswith(".env") or path.suffix in {".key", ".pem", ".p12", ".log", ".pyc", ".zip", ".dmg"}:
            raise ValueError("Private or generated file in source tree: " + str(relative))
        if path.suffix in TEXT_SUFFIXES or path.name in ROOT_FILES:
            if SECRET.search(path.read_text(encoding="utf-8")):
                raise ValueError("Possible credential in: " + str(relative))
        result.append(path)
    return result


def main():
    version = (ROOT / "VERSION").read_text().strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError("Invalid VERSION")
    target = Path(sys.argv[1]).resolve()
    target.parent.mkdir(parents=True, exist_ok=True)
    files = source_files()
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in files:
            archive.write(path, "redefine-value-" + version + "/" + path.relative_to(ROOT).as_posix())
    print("Source archive: " + str(len(files)) + " files; SHA-256 " + hashlib.sha256(target.read_bytes()).hexdigest())


if __name__ == "__main__":
    main()
