#!/usr/bin/env python3
"""What the compiler can't hold — run before every commit (`make check`, after `make build`).

1. The layers, by scripts/check_layers.py — a copy of the shared layer checker, never edited here. Its rules are
   scripts/architecture-rules.json (the shared copy), where this app's layers are is scripts/architecture.json, and
   where a rule does not hold is scripts/architecture-exceptions.json, one entry per place. With --sources, those
   folders are checked as screens too; --overlay names the folder that holds their build's own architecture.json and
   architecture-exceptions.json.
2. No DEVELOPMENT_TEAM in project.pbxproj. Xcode writes it there when the signing UI is touched; the value belongs in
   Signing.xcconfig, and the copy in the project would quietly win over it.
3. Signing settings: the app is not sandboxed — other apps' windows are out of reach inside the sandbox — and runs with
   the hardened runtime, in Debug and Release. With --project, every ENABLE_* setting and the entitlements file also
   resolve the same as this repository's own project: the two builds differ in name and icon only.
4. The string catalogs are what Xcode's own sync would leave them as: this replays the sync on a copy (xcstringstool
   sync with the target's .stringsdata) and fails on any change — a key left stale, or one that never got in. An
   InfoPlist catalog is filled from the target's Info.plist keys, not from the code, so it has no sync to replay.
5. Every string in those catalogs is translated into every language the catalog has. A missing one isn't an error
   anywhere else — that language just shows English there, quietly. An empty string has nothing to translate.
6. A language read right to left — told by its translations' letters (Unicode bidi classes R · AL), not by its
   name — writes a path's step as ◂ and an arrow as ←. ▸ and → don't turn around in a right-to-left line
   (Bidi_Mirrored=No), so there they point back.

A project that builds these sources under other names (its own target, more sources and catalogs) runs the same
checks with --project, --derived-data, --target, --sources, --overlay and --catalogs.

Exit status 1 when anything is wrong.
"""
import argparse
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "Waffle"
LAYERS = ROOT / "scripts/check_layers.py"
# The Makefile's DerivedData — apart from Xcode's, so the two never write one build database at once.
DERIVED = ROOT / "build/DerivedData"
PROJECT = ROOT / "Waffle.xcodeproj"
TARGET = "Waffle"
# Swift sources of the app target beyond APP, and folders of its catalogs beyond APP.
EXTRA_SOURCES = []
EXTRA_CATALOGS = []
# The folder of the architecture.json and exceptions that go with EXTRA_SOURCES.
OVERLAY = None


def shown(path):
    try:
        return str(path.relative_to(ROOT))
    except ValueError:
        return str(path)


def check_layers():
    """The shared layer checker, run on this repository and the extra screens."""
    command = [sys.executable, str(LAYERS)]
    for folder in EXTRA_SOURCES:
        command += ["--sources", str(folder)]
    if OVERLAY:
        command += ["--overlay", str(OVERLAY)]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode == 0:
        return []
    problems = [line for line in result.stdout.splitlines()
                if line.strip() and not line.endswith("the layers do not hold")]
    if result.stderr.strip():
        problems.append(f"check_layers.py did not run: {result.stderr.strip().splitlines()[-1]}")
    return problems or ["check_layers.py failed"]


def check_project():
    pbxproj = PROJECT / "project.pbxproj"
    lines = [f"{shown(pbxproj)}:{n}: {line.strip()}"
             for n, line in enumerate(pbxproj.read_text().splitlines(), 1) if "DEVELOPMENT_TEAM" in line]
    return [f"DEVELOPMENT_TEAM in the project file — delete it, Signing.xcconfig has it: {line}" for line in lines]


def catalog_languages(strings, source):
    """Every language the catalog has a string in, but its source language."""
    return sorted({language for entry in strings.values() for language in entry.get("localizations", {})} - {source})


def catalogs():
    return sorted(c for folder in [APP, *EXTRA_CATALOGS] for c in folder.rglob("*.xcstrings"))


def has_words(entry, key, source):
    """Whether the string says anything — its source value, or the key that stands for it, isn't empty."""
    unit = entry.get("localizations", {}).get(source, {}).get("stringUnit")
    return bool(unit["value"]) if unit else bool(key)


def check_translations():
    problems = []
    for catalog in catalogs():
        data = json.loads(catalog.read_text(encoding="utf-8"))
        strings = data["strings"]
        source = data.get("sourceLanguage", "en")
        for language in catalog_languages(strings, source):
            missing = [key for key, entry in strings.items() if entry.get("shouldTranslate", True)
                       and has_words(entry, key, source)
                       and not translated(entry.get("localizations", {}).get(language))]
            if missing:
                problems.append(f"{shown(catalog)} [{language}]: {len(missing)} untranslated — {missing[0]!r}"
                                + (" …" if len(missing) > 1 else ""))
    return problems


def check_right_to_left():
    problems = []
    for catalog in catalogs():
        data = json.loads(catalog.read_text(encoding="utf-8"))
        strings = data["strings"]
        for language in catalog_languages(strings, data.get("sourceLanguage", "en")):
            values = [(key, value) for key, entry in strings.items()
                      for value in unit_values(entry.get("localizations", {}).get(language))]
            if not reads_right_to_left(value for _, value in values):
                continue
            pointing = [key for key, value in values if "▸" in value or "→" in value]
            if pointing:
                problems.append(f"{shown(catalog)} [{language}]: {len(pointing)} with ▸ or → — write ◂ · ← — "
                                f"{pointing[0]!r}" + (" …" if len(pointing) > 1 else ""))
    return problems


def unit_values(localization):
    """The text of a localization — its string unit, or every plural form's."""
    if not localization:
        return []
    if "stringUnit" in localization:
        return [localization["stringUnit"].get("value", "")]
    return [value for kind in localization.get("variations", {}).values() for form in kind.values()
            for value in unit_values(form)]


def reads_right_to_left(values):
    """More right-to-left letters than left-to-right ones — a name in Latin letters here and there doesn't turn it."""
    counts = {"R": 0, "L": 0}
    for value in values:
        for character in value:
            kind = unicodedata.bidirectional(character)
            if kind in ("R", "AL"):
                counts["R"] += 1
            elif kind == "L":
                counts["L"] += 1
    return counts["R"] > counts["L"]


def translated(localization):
    """A string unit marked translated, or plural variations whose every form is."""
    if not localization:
        return False
    if "stringUnit" in localization:
        return localization["stringUnit"].get("state") == "translated"
    forms = [form for kind in localization.get("variations", {}).values() for form in kind.values()]
    return bool(forms) and all(translated(form) for form in forms)


_settings = {}


def build_settings(project, derived, target, configuration="Debug"):
    """The target's resolved build settings — asked of xcodebuild, never found in DerivedData by hand."""
    key = (project, target, configuration)
    if key not in _settings:
        out = subprocess.run(
            ["xcodebuild", "-project", str(project), "-derivedDataPath", str(derived),
             "-scheme", target, "-configuration", configuration, "-showBuildSettings", "-json"],
            capture_output=True, text=True, check=True).stdout
        found = [e["buildSettings"] for e in json.loads(out) if e.get("target") == target]
        _settings[key] = found[0] if found else {}
    return _settings[key]


def signing(values):
    """The settings that decide what the app may do, the entitlements file as the path it resolves to."""
    found = {key: value for key, value in values.items() if key.startswith("ENABLE_")}
    entitlements = values.get("CODE_SIGN_ENTITLEMENTS", "")
    found["CODE_SIGN_ENTITLEMENTS"] = str((Path(values.get("PROJECT_DIR", "")) / entitlements).resolve()) \
        if entitlements else ""
    return found


def check_signing():
    problems = []
    for configuration in ("Debug", "Release"):
        values = build_settings(PROJECT, DERIVED, TARGET, configuration)
        if values.get("ENABLE_APP_SANDBOX") != "NO":
            problems.append(f"{TARGET} [{configuration}] is sandboxed — no other app's window can be moved from there")
        if values.get("ENABLE_HARDENED_RUNTIME") != "YES":
            problems.append(f"{TARGET} [{configuration}] runs without the hardened runtime — notarization needs it")
        own = ROOT / "Waffle.xcodeproj"
        if PROJECT != own:
            mine = signing(values)
            theirs = signing(build_settings(own, ROOT / "build/DerivedData", "Waffle", configuration))
            for key in sorted(set(mine) | set(theirs)):
                if mine.get(key) != theirs.get(key):
                    problems.append(f"{key} [{configuration}] differs from {shown(own)}: "
                                    f"{mine.get(key)!r} here, {theirs.get(key)!r} there")
    return problems


def stringsdata():
    temp = build_settings(PROJECT, DERIVED, TARGET).get("TARGET_TEMP_DIR")
    return sorted(glob.glob(os.path.join(temp, "Objects-normal", "*", "*.stringsdata"))) if temp else []


def check_catalogs():
    problems = []
    files = stringsdata()
    if not files:
        return [f"no .stringsdata for {TARGET!r} — build it first (make build)"]
    for catalog in catalogs():
        if catalog.name == "InfoPlist.xcstrings":
            continue
        with tempfile.TemporaryDirectory() as tmp:
            # The file name is the table name: the copy must keep it.
            copy = Path(tmp) / catalog.name
            shutil.copy(catalog, copy)
            subprocess.run(["xcrun", "xcstringstool", "sync", str(copy), "--stringsdata", *files],
                           capture_output=True, text=True, check=True)
            before = json.loads(catalog.read_text(encoding="utf-8"))["strings"]
            after = json.loads(copy.read_text(encoding="utf-8"))["strings"]
            for key in sorted(set(before) | set(after)):
                if before.get(key) != after.get(key):
                    what = "added" if key not in before else "removed" if key not in after else \
                        after[key].get("extractionState", "changed")
                    problems.append(f"{shown(catalog)} [{TARGET}] {key!r}: {what}")
    return problems


def main():
    global PROJECT, DERIVED, TARGET, EXTRA_SOURCES, EXTRA_CATALOGS, OVERLAY
    parser = argparse.ArgumentParser(description="What the compiler can't hold.")
    parser.add_argument("--project", type=Path, help="the Xcode project that builds these sources")
    parser.add_argument("--derived-data", type=Path, help="its command-line DerivedData")
    parser.add_argument("--target", help="its app target")
    parser.add_argument("--sources", action="append", type=Path, default=[], help="more Swift sources of the app")
    parser.add_argument("--overlay", type=Path, help="the folder of their own architecture.json and exceptions")
    parser.add_argument("--catalogs", action="append", type=Path, default=[], help="more folders of string catalogs")
    options = parser.parse_args()
    PROJECT = (options.project or PROJECT).resolve()
    DERIVED = (options.derived_data or DERIVED).resolve()
    TARGET = options.target or TARGET
    EXTRA_SOURCES = [p.resolve() for p in options.sources]
    EXTRA_CATALOGS = [p.resolve() for p in options.catalogs]
    OVERLAY = options.overlay.resolve() if options.overlay else None
    problems = (check_layers() + check_project() + check_signing() + check_catalogs() + check_translations()
                + check_right_to_left())
    for problem in problems:
        print("  ✗ " + problem)
    print(f"{'✗' if problems else '✓'} layers · project file · signing · catalogs · translations · right to left — "
          f"{len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
