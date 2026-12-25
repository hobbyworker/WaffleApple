#!/usr/bin/env python3
"""Checks that an Apple client keeps its layers.

The module graph keeps the direction of the imports between the package's modules. This script checks what the
compiler cannot: what each layer imports, what it calls, where the composition root is, and that a screen is handed
what it needs. It reads three files that sit next to it:

  architecture-rules.json       what each layer may import and may not call (the same in every app)
  architecture.json             where this app's layers are
  architecture-exceptions.json  where a rule does not hold in this app, one entry per place: the files (where) and,
                                to free less than a whole file, the source lines as they are written (lines)

The public tree is one app with no edition in it: none of its files names an edition's library, switch or settings
(the rules list them). What only one edition has — a feature, and the library behind it — the distribution side keeps
whole, in layers of its own, and the app takes it through a contract its screens declare.

Usage:
  python3 scripts/check_layers.py                  check the app this script belongs to
  python3 scripts/check_layers.py --overlay DIR    also check the distribution side in DIR: its architecture.json names
                                                   its screens (Brand by default), the features it keeps whole and the
                                                   modules it lets in (extraImports); its architecture-exceptions.json
                                                   adds exceptions, whose files are named brand:<path under DIR>
  python3 scripts/check_layers.py --sources DIR    also check DIR as screens
  python3 scripts/check_layers.py --self-test      check the script's own reading of Swift source

It prints one line per problem and ends with 1 if there is any. It builds nothing and writes nothing.

What it reads is the text of the source, with patterns: it catches the usual way of saying a thing, not every way.
A reader still has to look for what no pattern can see — a decision made in a screen, a rule that grew in the data layer.
"""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

IMPORT = re.compile(
    r"^[ \t]*(?:@[\w()]+[ \t]+)*(?:(?:public|package|internal|fileprivate|private|open)[ \t]+)?(?:@[\w()]+[ \t]+)*"
    r"import[ \t]+(?:(?:struct|class|enum|protocol|func|var|let|typealias)[ \t]+)?([\w.]+)", re.M)
TOP_LEVEL_TYPE = re.compile(
    r"^(?:@[\w.]+(?:\([^)\n]*\))?[ \t]+)*(?:(?:public|package|internal|open|final|nonisolated|indirect|private|"
    r"fileprivate)[ \t]+)*(?:struct|enum|class|actor|protocol|typealias)[ \t]+(\w+)", re.M)
PROTOCOL = re.compile(
    r"^[ \t]*(?:@[\w.]+(?:\([^)\n]*\))?[ \t]+)*(?:(?:public|package|internal|nonisolated)[ \t]+)*protocol[ \t]+(\w+)",
    re.M)
TESTABLE = re.compile(r"^[ \t]*@testable[ \t]+import[ \t]+(\w+)", re.M)
TYPEALIAS = re.compile(r"\btypealias[ \t]+(\w+)[ \t]*=[ \t]*([^\n]+)")
REFERENCE_TYPE = re.compile(
    r"^[ \t]*(?:@[\w.]+(?:\([^)\n]*\))?[ \t]+)*(?:(?:public|package|internal|open|final|private|fileprivate|nonisolated|"
    r"distributed)[ \t]+)*(?:class|actor)[ \t]+(?!func\b|var\b|let\b|subscript\b)(\w+)", re.M)
VALUE_TYPE = re.compile(
    r"^[ \t]*(?:@[\w.]+(?:\([^)\n]*\))?[ \t]+)*(?:(?:public|package|internal|open|final|nonisolated|indirect|private|"
    r"fileprivate)[ \t]+)*(?:struct|enum)[ \t]+(\w+)", re.M)
# A constant the whole process shares: `static let`, or a `let` at the start of a line (file level). What it holds is
# its type, what it makes (`= Kind(`), or the process-wide instance it reaches (`= Kind.standard` · `.shared` · `.default`
# · `.processInfo`).
HELD = re.compile(
    r"(?:\bstatic[ \t]+let|^(?:(?:public|package|internal|private|fileprivate)[ \t]+)*let)[ \t]+(?P<name>\w+)[ \t]*"
    r"(?::[ \t]*(?:any[ \t]+|some[ \t]+)?(?P<type>[\w.]+))?[^=\n]*"
    r"(?:=[ \t]*(?:(?P<made>\w[\w.]*)[ \t]*[(<{]|(?P<reached>[A-Z]\w*)\.(?:standard|shared|default|processInfo)\b(?![ \t]*[.(])))?",
    re.M)
UNTYPED_FAILURE = re.compile(
    r"\b(?:re)?throws\b(?!\s*\()|\bthrows\(\s*(?:any\s+)?Error\s*\)|\bany\s+Error\b|,\s*Error\s*>|(?:->|:)\s*Error\?")
STRING_START = re.compile(r'(#*)("""|")')
GROUP = re.compile(r"\bGroup[ \t]*\{")
MODIFIER = re.compile(r"\s*\.(\w+)")
# What a call goes on with: its parentheses, a trailing closure, a labeled one after it.
ARGUMENT = re.compile(r"[ \t]*(?:\w+[ \t]*:[ \t]*)?(?=[({])")
# Folders a build or a package manager fills: never sources.
BUILT = {".build", ".swiftpm", "build", "DerivedData", "SourcePackages", "checkouts", "xcuserdata", "node_modules",
         "bin", "obj"}
# A repository's prose — what it says about itself, not what it builds.
PROSE = re.compile(r"(?:README|LICEN[CS]E|NOTICE|CHANGELOG|CONTRIBUTING|SECURITY|CODE_OF_CONDUCT|AUTHORS)\b[\w.-]*$",
                   re.I)
LAYERS = ("domain", "data", "presentation")


def code_of(source):
    """The source with its comments and the characters of its string literals blanked, line for line.

    What a string interpolates — the code inside \\( ) — stays, because it is code."""
    out = []
    length = len(source)

    def blank(text):
        return "".join("\n" if ch == "\n" else " " for ch in text)

    def code(i, interpolated):
        depth = 0
        while i < length:
            if source.startswith("//", i):
                end = source.find("\n", i)
                end = length if end < 0 else end
                out.append(" " * (end - i))
                i = end
                continue
            if source.startswith("/*", i):
                nested, j = 1, i + 2
                while j < length and nested:
                    if source.startswith("/*", j):
                        nested, j = nested + 1, j + 2
                    elif source.startswith("*/", j):
                        nested, j = nested - 1, j + 2
                    else:
                        j += 1
                out.append(blank(source[i:j]))
                i = j
                continue
            start = STRING_START.match(source, i)
            if start:
                i = string(i, len(start.group(1)), start.group(2) == '"""')
                continue
            ch = source[i]
            if interpolated:
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    if depth == 0:
                        return i
                    depth -= 1
            out.append(ch)
            i += 1
        return i

    def string(i, hashes, multiline):
        quote = '"""' if multiline else '"'
        opening, closing, escape = "#" * hashes + quote, quote + "#" * hashes, "\\" + "#" * hashes
        out.append(" " * len(opening))
        i += len(opening)
        while i < length:
            if source.startswith(closing, i):
                out.append(" " * len(closing))
                return i + len(closing)
            if source.startswith(escape, i):
                after = i + len(escape)
                if after < length and source[after] == "(":
                    out.append(" " * (len(escape) + 1))
                    i = code(after + 1, True)
                    out.append(" ")
                    i += 1
                    continue
                out.append(blank(source[i:after + 1]))
                i = after + 1
                continue
            if not multiline and source[i] == "\n":
                return i
            out.append("\n" if source[i] == "\n" else " ")
            i += 1
        return i

    code(0, False)
    return "".join(out)


def closing(code, opened):
    """The index after the bracket that closes the one at `opened`."""
    depth = 0
    for i in range(opened, len(code)):
        depth += (code[i] in "([{") - (code[i] in ")]}")
        if depth == 0:
            return i + 1
    return len(code)


def may_build_nothing(body):
    """A view builder's body made of nothing but `if`s, none ending in an `else` that draws."""
    i = 0
    while start := re.compile(r"\s*if\b").match(body, i):
        i = start.end()
        while i < len(body) and body[i] != "{":
            i = closing(body, i) if body[i] in "([" else i + 1
        i = closing(body, i)
        if other := re.compile(r"\s*else\s*(?=(\{|if\b))").match(body, i):
            i = other.end()
            if other.group(1) == "{":
                end = closing(body, i)
                if body[i + 1:end - 1].strip() != "EmptyView()":
                    return False
                i = end
    return bool(body.strip()) and not body[i:].strip()


def loads_on_nothing(code):
    """Where a .task or an .onAppear hangs on a Group that may build nothing — SwiftUI gives a Group's modifiers to its
    children, so with none of them the work that would fill the screen never runs."""
    for group in GROUP.finditer(code):
        i = closing(code, group.end() - 1)
        if not may_build_nothing(code[group.end():i - 1]):
            continue
        while modifier := MODIFIER.match(code, i):
            if modifier.group(1) in ("task", "onAppear"):
                yield modifier.start(1)
            i = modifier.end()
            while argument := ARGUMENT.match(code, i):
                i = closing(code, argument.end())


def written_as(line):
    """A source line as an exception's `lines` gives it: without the indentation, runs of blanks as one."""
    return " ".join(line.split())


def reach_of(code, match):
    """Where a rule's `unless` may free what the match caught: inside the call the match opens (its parentheses, over
    lines if they run on), or — a name that is no call — what follows it on its line. Never what comes before it, and
    never after the call's closing parenthesis: `String(contentsOf: url) ?? Bundle…` reads a file all the same."""
    opening = match.group(0).find("(")
    if opening < 0:
        end = code.find("\n", match.end())
        return match.end(), len(code) if end < 0 else end
    start = match.start() + opening
    depth = 0
    for at in range(start, len(code)):
        if code[at] == "(":
            depth += 1
        elif code[at] == ")":
            depth -= 1
            if depth == 0:
                return start, at + 1
    return start, len(code)


def holders(code, kinds):
    """The names a file declares as holding one of these kinds (a settings store, a pasteboard): a property or a local
    typed as one, a constant made from one (`= UserDefaults.standard`, `= NSPasteboard(name: …)`), a parameter of that
    type. A name of a value the kind declares (`NSPasteboard.PasteboardType`) is not one. Each name with its first line."""
    kind = r"(?:" + kinds + r")\b(?![ \t]*[.(])"
    made = r"(?:" + kinds + r")[ \t]*(?:\.(?:standard|general|shared|init)\b|\()"
    declared = re.compile(r"\b(?:let|var)[ \t]+(\w+)[ \t]*:[ \t]*" + kind
                          + r"|\b(?:let|var)[ \t]+(\w+)[ \t]*(?::[^=\n]*)?=[ \t]*" + made
                          + r"|(?:^|[(,])[ \t]*(?:\w+[ \t]+)?(\w+)[ \t]*:[ \t]*(?:inout[ \t]+)?" + kind, re.M)
    names = {}
    for match in declared.finditer(code):
        name = next(group for group in match.groups() if group)
        names.setdefault(name, code.count("\n", 0, match.start()) + 1)
    return names


def words_pattern(words):
    """Each word where a name starts — so a word also catches the names made from it (a module, a type, a file)."""
    return re.compile(r"(?<![A-Za-z0-9_])(?:" + "|".join(sorted(map(re.escape, words), key=len, reverse=True)) + ")")


def name_says(words, name):
    """The word a file's name says: where a name starts, or alone in any case (a license notice named in lower case)."""
    said = words_pattern(words).search(name) or re.search(
        r"(?<![A-Za-z0-9])(?:" + "|".join(map(re.escape, words)) + r")(?![A-Za-z0-9])", name, re.I)
    return said.group(0) if said else None


def tree_files(root):
    """A repository's files as it would publish them: tracked or new and not ignored (git), or every file without git."""
    try:
        listed = subprocess.run(["git", "-C", str(root), "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
                                capture_output=True, check=True).stdout.decode("utf-8", "surrogateescape").split("\0")
        files = {root / name for name in listed if name}
    except (OSError, subprocess.CalledProcessError):
        files = {path for path in root.rglob("*") if ".git" not in path.relative_to(root).parts}
    return sorted(path for path in files if path.is_file() and not BUILT & set(path.relative_to(root).parts))


class Unit:
    """One app's worth of layers: the public app, or a feature the distribution side keeps whole.

    A feature has the same layers as the app, under names of its own: a domain, a data and a presentation module, its
    screens, and the one file that puts them together. Its face is the module the app's screens take it from."""

    def __init__(self, name, kit, modules, ports, screens, root, tests, face=None, screen_modules=()):
        self.name = name
        self.kit = kit
        self.modules = modules
        self.ports = ports
        self.screens = screens
        self.root = root
        self.tests = tests
        self.face = face
        self.screen_modules = set(screen_modules)

    def folder(self, layer):
        return self.kit / self.modules[layer] if layer in self.modules else None

    def own(self):
        """The modules of this unit that only its composition root imports."""
        return {self.modules[layer] for layer in ("domain", "data") if layer in self.modules}


class Checker:
    def __init__(self, root, rules, layout, exceptions, extra_screens, overlay=None, brand=None, kept=()):
        self.root = root
        self.overlay = overlay
        self.rules = rules
        self.layout = layout
        self.kept = {Path(path).resolve() for path in kept}
        self.registered = {e.get("id"): e for e in exceptions}
        self.exceptions = [e for e in exceptions if e.get("rule") and e["rule"] != "design"]
        self.used = set()
        self.used_lines = {}
        self.used_extras = set()
        self.problems = []
        self.cache = {}
        self.source = {}
        modules = layout["modules"]
        self.names = {"<domain>": modules["domain"], "<data>": modules["data"],
                      "<presentation>": modules["presentation"]}
        self.kit = root / layout["kit"]
        self.app = root / layout["app"]
        self.composition_root = self.app / layout["compositionRoot"]
        self.main = self.app / layout["main"]
        self.screens = self.app / layout.get("screens", "Views")
        self.shell = self.app / layout.get("shell", "App")
        self.adapters = [(root / a["path"], set(a["imports"])) for a in layout.get("adapters", [])]
        self.adapter_modules = {a["module"] for a in layout.get("adapters", [])}
        self.public = Unit("app", self.kit, dict(modules), layout.get("ports", "Repositories"), [self.screens],
                           self.composition_root, self.kit.parent / "Tests")
        brand = brand or {}
        folders = [overlay / place for place in brand.get("screens", ["Brand"])] if overlay else []
        folders += [Path(p).resolve() for p in extra_screens]
        self.brand_screens = []
        for folder in folders:
            if folder.resolve() not in self.brand_screens:
                self.brand_screens.append(folder.resolve())
        self.features = [self.feature(spec) for spec in brand.get("features", [])] if overlay else []
        self.features = [unit for unit in self.features if unit]
        # What the distribution side's screens may import of its own: its screen packages' modules, a feature's face.
        self.declared = {folder.name for folder in self.brand_screens if folder.parent.name == "Sources"}
        for folder in self.brand_screens:
            if folder.name == "Sources" and folder.is_dir():
                self.declared |= {module.name for module in folder.iterdir() if module.is_dir()}
        self.declared |= {unit.face for unit in self.features}

    def feature(self, spec):
        """A feature the distribution side keeps whole, as its architecture.json names it."""
        name = spec.get("name")
        missing = [key for key in ("name", "kit", "modules", "compositionRoot") if key not in spec]
        missing += [f"modules.{layer}" for layer in LAYERS if "modules" in spec and layer not in spec["modules"]]
        if missing:
            self.problems.append(f"brand:architecture.json: [layout.brand-files] the feature {name or '?'} does not say "
                                 f"{', '.join(missing)} — a feature keeps the app's layers, a module each")
            return None
        kit = self.overlay / spec["kit"]
        modules = {layer: module for layer, module in spec["modules"].items() if layer in LAYERS}
        face = kit / name
        unit = Unit(name, kit, modules, spec.get("ports", "Repositories"),
                    [face] + [kit / module for module in spec.get("screens", [])], face / spec["compositionRoot"],
                    kit.parent / "Tests", face=name, screen_modules=spec.get("screens", []))
        for folder in [face] + [unit.folder(layer) for layer in modules] + [kit / module for module in spec.get("screens", [])]:
            if not folder.is_dir():
                self.problems.append(f"brand:architecture.json: [layout.brand-files] the feature {name} names "
                                     f"{self.shown(folder)}, which is not there")
        if not unit.root.is_file():
            self.problems.append(f"brand:architecture.json: [layout.brand-files] the feature {name}'s composition root "
                                 f"{self.shown(unit.root)} is not there")
        return unit

    # Reading

    def code(self, path):
        if path not in self.cache:
            source = path.read_text(encoding="utf-8")
            self.cache[path] = code_of(source)
            self.source[path] = source.splitlines()
        return self.cache[path]

    def swift(self, folder):
        if not folder or not folder.is_dir():
            return []
        return sorted(p for p in folder.rglob("*.swift") if not BUILT & set(p.relative_to(folder).parts))

    def shown(self, path):
        resolved = path.resolve()
        try:
            return resolved.relative_to(self.root).as_posix()
        except ValueError:
            pass
        if self.overlay:
            try:
                return "brand:" + resolved.relative_to(self.overlay).as_posix()
            except ValueError:
                pass
        return path.as_posix()

    def report(self, path, line_number, line, rule, message):
        where = self.shown(path)
        written = written_as(line)
        for index, exception in enumerate(self.exceptions):
            if exception["rule"] != rule or where not in exception.get("where", []):
                continue
            if "lines" in exception:
                # An exception that names lines frees those lines as they are written, and nothing else on the file: each
                # listing frees one such line in each file — a second line with the same words needs a second listing.
                listed = [written_as(one) for one in exception["lines"]].count(written)
                if not listed:
                    continue
                freed = self.used_lines.setdefault((index, written, where), set())
                if line_number not in freed and len(freed) >= listed:
                    continue
                freed.add(line_number)
            self.used.add(index)
            return
        self.problems.append(f"{where}:{line_number}: [{rule}] {message}")

    def covers(self, exception, path):
        """Whether the exception's where names this file, or a folder it is in."""
        where = self.shown(path)
        return any(where == place or where.startswith(place.rstrip("/") + "/") for place in exception.get("where", []))

    def lines(self, path, pattern):
        # The rule is looked for in the code; the line handed on is the source's, so an exception's `lines` can give
        # the line as it is written, strings and all (a settings key).
        code = self.code(path)
        for match in pattern.finditer(code):
            number = code.count("\n", 0, match.start()) + 1
            written = self.source[path]
            yield number, written[number - 1] if number <= len(written) else "", match

    def screens_of(self, unit):
        """A unit's screens: the app's Views; a feature's face and screen modules, its composition root left out."""
        return [f for folder in unit.screens for f in self.swift(folder) if f != unit.root]

    def brand_files(self):
        return [f for folder in self.brand_screens for f in self.swift(folder)]

    def files_of(self, layer):
        units = [self.public] + self.features
        if layer in LAYERS:
            return [f for unit in units for f in self.swift(unit.folder(layer))]
        if layer == "adapters":
            return [f for folder, _ in self.adapters for f in self.swift(folder)]
        if layer == "screens":
            return self.screens_of(self.public) + self.brand_files() + [f for unit in self.features
                                                                         for f in self.screens_of(unit)]
        if layer == "shell":
            return [f for f in self.swift(self.shell) if f != self.composition_root]
        if layer == "root":
            return [unit.root for unit in units if unit.root.is_file()]
        raise ValueError(layer)

    # The rules

    def check_patterns(self):
        for rule in self.rules["rules"]:
            pattern = re.compile(rule["pattern"], re.M)
            unless = re.compile(rule["unless"]) if "unless" in rule else None
            for layer in rule["layers"]:
                for path in self.files_of(layer):
                    code = self.code(path)
                    caught = set()
                    for number, line, match in self.lines(path, pattern):
                        if unless and unless.search(code, *reach_of(code, match)):
                            continue
                        caught.add(number)
                        self.report(path, number, line, rule["id"], rule["message"])
                    if "holds" in rule:
                        self.check_held(rule, path, caught)

    def check_held(self, rule, path, caught):
        """A name the file declares as holding what the rule is about (a settings store, a pasteboard): each line that uses
        it does the rule's work too, though it names no type — so an exception names those lines as well, and a line that
        reaches for something else through the same name (another key) is not freed by them."""
        code = self.code(path)
        written = self.source[path]
        lines = code.split("\n")
        for name, at in holders(code, rule["holds"]).items():
            use = re.compile(r"(?:(?<=\bself\.)|(?<![\w.]))" + re.escape(name) + r"\b(?![ \t]*:)")
            for number, text in enumerate(lines, 1):
                if number in caught or not use.search(text):
                    continue
                caught.add(number)
                self.report(path, number, written[number - 1] if number <= len(written) else "", rule["id"],
                            f"{rule['message']} — through {name}, which holds one (line {at})")

    def imports_of(self, path):
        for number, line, match in self.lines(path, IMPORT):
            yield number, line, match.group(1).split(".")[0]

    def listed(self, layer, unit=None):
        names = self.names if unit is None or unit is self.public else {
            "<" + layer_name + ">": module for layer_name, module in unit.modules.items()}
        return {names.get(name, name) for name in self.rules["imports"][layer]}

    def let_in(self, layer, path, module):
        """Whether architecture.json lets this file import the module: an extraImports entry whose exception names the file."""
        for index, extra in enumerate(self.layout.get("extraImports", {}).get(layer, [])):
            exception = self.registered.get(extra.get("exception"))
            if extra.get("module") == module and exception and self.covers(exception, path):
                self.used_extras.add((layer, index))
                return True
        return False

    def editions(self, key):
        return set(self.rules.get("editions", {}).get(key, []))

    def check_imports(self):
        described = self.rules["computed"]
        modules = self.layout["modules"]
        public_modules = set(modules.values()) | self.adapter_modules
        libraries = self.editions("libraries")

        def faulted(path, number, line, module, rule):
            self.report(path, number, line, rule, f"imports {module} — {described[rule]}")

        # The public app's layers, and the screens of the distribution side, which sit in the app.
        for layer in ("domain", "presentation"):
            allowed = self.listed(layer)
            for path in self.swift(self.public.folder(layer)):
                for number, line, module in self.imports_of(path):
                    if module not in allowed and module not in libraries and not self.let_in(layer, path, module):
                        faulted(path, number, line, module, "imports.allowed")
        allowed = self.listed("screens")
        for path in self.screens_of(self.public):
            for number, line, module in self.imports_of(path):
                if module not in allowed and module not in libraries and not self.let_in("screens", path, module):
                    faulted(path, number, line, module, "imports.allowed")
        insides = {module: unit for unit in self.features for module in unit.modules.values()}
        insides.update({module: unit for unit in self.features for module in unit.screen_modules})
        for path in self.brand_files():
            for number, line, module in self.imports_of(path):
                if module in libraries:
                    faulted(path, number, line, module, "imports.edition-only")
                elif module in insides and module in insides[module].own():
                    faulted(path, number, line, module, "imports.root-only")
                elif module in insides:
                    faulted(path, number, line, module, "imports.feature")
                elif module not in allowed and module not in self.declared and not self.let_in("screens", path, module):
                    faulted(path, number, line, module, "imports.allowed")
        for layer in ("domain", "presentation", "screens"):
            listed = self.listed(layer)
            for index, extra in enumerate(self.layout.get("extraImports", {}).get(layer, [])):
                identifier, module = extra.get("exception"), extra.get("module")
                if identifier not in self.registered:
                    self.problems.append(f"architecture.json: [imports.allowed] {layer} lets in {module} by exception "
                                         f"{identifier}, which is not registered")
                elif module in listed:
                    self.problems.append(f"architecture.json: [exceptions.stale] {identifier} lets {module} into {layer}, "
                                         f"which the rules already allow — take the entry out")
                elif module in self.declared:
                    self.problems.append(f"architecture.json: [exceptions.stale] {identifier} lets {module} into {layer}, "
                                         f"which the distribution side's architecture.json already names — take the "
                                         f"entry out")
                elif (layer, index) not in self.used_extras:
                    self.problems.append(f"architecture.json: [exceptions.stale] {identifier} lets {module} into {layer}, "
                                         f"but no file it names (where) imports it — take the entry out")
        for folder, allowed in self.adapters:
            for path in self.swift(folder):
                for number, line, module in self.imports_of(path):
                    if module not in allowed:
                        faulted(path, number, line, module, "imports.allowed")
        for layer, extras in self.layout.get("extraImports", {}).items():
            for extra in extras:
                exception = self.registered.get(extra.get("exception"))
                if "names" not in extra or "only" not in extra or not exception:
                    continue
                names, only = re.compile(extra["names"]), re.compile(extra["only"])
                # Only the files the exception lets the module into can say its names.
                for path in [f for f in self.files_of(layer) if self.covers(exception, f)]:
                    for number, line, match in self.lines(path, names):
                        if not only.fullmatch(match.group(0)):
                            self.report(path, number, line, "imports.narrowed",
                                        f"uses {match.group(0)} of {extra['module']} — {described['imports.narrowed']}")
        denied = {self.names.get(name, name) for name in self.rules["deniedImports"]["data"]}
        for path in self.swift(self.public.folder("data")):
            for number, line, module in self.imports_of(path):
                if module in denied:
                    faulted(path, number, line, module, "imports.denied")
        root_only = {modules["domain"], modules["data"]} | self.adapter_modules
        banned = set(self.layout.get("appBannedImports", []))
        for path in self.swift(self.app) + self.brand_files():
            for number, line, module in self.imports_of(path):
                if module in root_only and path != self.composition_root:
                    faulted(path, number, line, module, "imports.root-only")
                if module in banned:
                    faulted(path, number, line, module, "imports.app-banned")

        # A feature the distribution side keeps whole: the same layers, under its own names, and none of the app's.
        for unit in self.features:
            for layer in ("domain", "presentation", "screens"):
                allowed = self.listed(layer, unit) | (unit.screen_modules if layer == "screens" else set())
                files = self.screens_of(unit) if layer == "screens" else self.swift(unit.folder(layer))
                for path in files:
                    for number, line, module in self.imports_of(path):
                        if module in libraries:
                            faulted(path, number, line, module, "imports.edition-only")
                        elif module in public_modules:
                            faulted(path, number, line, module, "imports.feature")
                        elif module in allowed or self.let_in(layer, path, module):
                            continue
                        elif module in unit.own():
                            faulted(path, number, line, module, "imports.root-only")
                        else:
                            faulted(path, number, line, module, "imports.allowed")
            denied = {unit.modules.get("presentation", "<presentation>") if name == "<presentation>" else name
                      for name in self.rules["deniedImports"]["data"]} | unit.screen_modules | {unit.face}
            for path in self.swift(unit.folder("data")):
                for number, line, module in self.imports_of(path):
                    if module in public_modules:
                        faulted(path, number, line, module, "imports.feature")
                    elif module in denied:
                        faulted(path, number, line, module, "imports.denied")
            if unit.root.is_file():
                for number, line, module in self.imports_of(unit.root):
                    if module in libraries:
                        faulted(unit.root, number, line, module, "imports.edition-only")
                    elif module in public_modules:
                        faulted(unit.root, number, line, module, "imports.feature")

    def check_ports(self):
        described = self.rules["computed"]
        for unit in [self.public] + self.features:
            domain = unit.folder("domain")
            if domain is None:
                continue
            ports_folder = domain / unit.ports
            ports, elsewhere = set(), {}
            for path in self.swift(domain):
                inside = ports_folder in path.parents
                for number, line, match in self.lines(path, PROTOCOL):
                    if inside:
                        ports.add(match.group(1))
                    else:
                        elsewhere[match.group(1)] = (path, number, line)
            if ports:
                # An alias of a port is the port under another name.
                aliases = [m for path in self.swift(domain) for m in TYPEALIAS.finditer(self.code(path))]
                for _ in aliases:
                    named = re.compile(r"\b(?:" + "|".join(sorted(map(re.escape, ports))) + r")\b")
                    ports |= {m.group(1) for m in aliases if named.search(m.group(2))}
                named = re.compile(r"\b(?:" + "|".join(sorted(map(re.escape, ports))) + r")\b")
                for path in self.swift(unit.folder("presentation")):
                    for number, line, match in self.lines(path, named):
                        self.report(path, number, line, "ports.by-name",
                                    f"names the port {match.group(0)} — {described['ports.by-name']}")
            for path in self.swift(domain):
                for number, line, _ in self.lines(path, UNTYPED_FAILURE):
                    self.report(path, number, line, "ports.failure", described["ports.failure"])
            if ports:
                port = r"(?:any\s+|some\s+)?(?:" + "|".join(sorted(map(re.escape, ports))) + r")\b"
                exposed = re.compile(r"\bpublic\s+(?:(?:private\(set\)|nonisolated|final|static|lazy)\s+)*(?:var|let)\s+\w+\s*:\s*"
                                     + port + r"|\bpublic\s+(?:(?:static|nonisolated|final|override)\s+)*func\s+[^\n{]*->\s*" + port)
                for path in self.swift(domain):
                    if ports_folder in path.parents:
                        continue
                    for number, line, _ in self.lines(path, exposed):
                        self.report(path, number, line, "ports.exposed", described["ports.exposed"])
            implementers = self.swift(unit.folder("data")) + (
                [f for folder, _ in self.adapters for f in self.swift(folder)] if unit is self.public else [])
            for name, (path, number, line) in sorted(elsewhere.items()):
                conforms = re.compile(r"\b(?:class|struct|actor|enum|extension)\s+[\w.]+\s*:[^{\n]*\b" + re.escape(name) + r"\b")
                if any(conforms.search(self.code(f)) for f in implementers):
                    self.report(path, number, line, "ports.place",
                                f"{name} is implemented in the data layer — {described['ports.place']}")

    def check_screens(self):
        described = self.rules["computed"]
        declared = set()
        for path in self.swift(self.shell):
            declared.update(match.group(1) for match in TOP_LEVEL_TYPE.finditer(self.code(path)))
        if declared:
            named = re.compile(r"\b(?:" + "|".join(sorted(map(re.escape, declared))) + r")\b")
            for path in self.screens_of(self.public) + self.brand_files():
                for number, line, match in self.lines(path, named):
                    self.report(path, number, line, "screens.shell-types",
                                f"uses {match.group(0)}, declared in the app shell — {described['screens.shell-types']}")
        for path in self.files_of("screens"):
            code = self.code(path)
            for at in loads_on_nothing(code):
                number = code.count("\n", 0, at) + 1
                self.report(path, number, self.source[path][number - 1], "screens.empty-group", described["screens.empty-group"])

    def check_state(self):
        described = self.rules["computed"]
        layers = ("domain", "presentation", "data", "adapters", "screens", "shell", "root")
        files = list(dict.fromkeys(path for layer in layers for path in self.files_of(layer)))
        # The app's own classes and actors, and the SDK's classes that keep state (mutableTypes — names or patterns). A
        # name the app declares as a struct or an enum is a value, whatever its name ends with.
        listed = [re.compile(name) for name in self.rules.get("mutableTypes", [])]
        instances, values = set(), set()
        for path in files:
            instances.update(match.group(1) for match in REFERENCE_TYPE.finditer(self.code(path)))
            values.update(match.group(1) for match in VALUE_TYPE.finditer(self.code(path)))

        def holds(kind):
            return kind in instances or kind not in values and (
                kind.startswith("NSMutable") or any(pattern.fullmatch(kind) for pattern in listed))

        for path in files:
            for number, line, match in self.lines(path, HELD):
                if match.group("name") == "shared":
                    continue
                kinds = [name.split(".")[-1] for name in (match.group("type"), match.group("made"), match.group("reached"))
                         if name]
                held = next((kind for kind in kinds if holds(kind)), None)
                if held:
                    self.report(path, number, line, "state.global",
                                f"{match.group('name')} holds a {held} for the whole process — {described['state.global']}")

    def check_locator(self):
        described = self.rules["computed"]
        if not self.composition_root.is_file():
            self.problems.append(f"{self.shown(self.composition_root)}: [di.locator] the composition root is not there")
            return
        declared = {m.group(1) for m in TOP_LEVEL_TYPE.finditer(self.code(self.composition_root))}
        entry = set(self.layout.get("rootEntry", [])) & declared or declared
        names = "|".join(sorted(map(re.escape, entry)))
        called = re.compile(r"\b(?:" + names + r")\s*[.(]")
        # What holds the root's own instance — `var container: AppContainer!`, `let container = AppContainer(…)`. Calling
        # a method of it asks the root again; reaching what it was handed (`container.model.refresh()`) does not.
        holder = re.compile(r"\b(?:let|var)\s+(\w+)\s*(?::\s*(?:" + names + r")\b|=\s*(?:" + names + r")\s*\()")
        for path in self.screens_of(self.public) + self.brand_files() + self.files_of("shell"):
            found = list(self.lines(path, called))
            if path == self.main:
                # The main entry asks once. Anything after that — a delegate in the same file, a second call — is
                # the same as any other entry point asking.
                found = found[1:]
            held = {match.group(1) for match in holder.finditer(self.code(path))}
            if held:
                asked = re.compile(r"\b(?:" + "|".join(sorted(map(re.escape, held))) + r")\s*[!?]?\s*\.\s*\w+\s*\(")
                found += list(self.lines(path, asked))
            for number, line in sorted({number: line for number, line, _ in found}.items()):
                self.report(path, number, line, "di.locator", described["di.locator"])

    def check_tests(self):
        described = self.rules["computed"]
        folders = {unit.tests for unit in [self.public] + self.features}
        for folder, _ in self.adapters:
            folders.add((folder.parent if folder.name == "Sources" else folder.parent.parent) / "Tests")
        for tests in sorted(folders):
            if not tests.is_dir():
                continue
            for target in sorted(p for p in tests.iterdir() if p.is_dir() and p.name.endswith("Tests")):
                own = target.name[: -len("Tests")]
                for path in self.swift(target):
                    for number, line, match in self.lines(path, TESTABLE):
                        if match.group(1) != own:
                            self.report(path, number, line, "tests.own-layer",
                                        f"looks inside {match.group(1)} — {described['tests.own-layer']}")

    def check_layout(self):
        described = self.rules["computed"]
        for path in self.swift(self.app):
            if self.screens not in path.parents and self.shell not in path.parents:
                self.report(path, 1, "", "layout.app-files", described["layout.app-files"])
        if not self.overlay:
            return
        # Every source of the distribution side is in a place its architecture.json names — a screen, or a layer of a
        # feature. A package's tests and its manifest are not sources of the app.
        places = list(self.brand_screens)
        for unit in self.features:
            places += [unit.folder(layer) for layer in unit.modules] + unit.screens
        for path in sorted(self.overlay.rglob("*.swift")):
            parts = path.relative_to(self.overlay).parts
            if BUILT & set(parts) or "Tests" in parts or path.name == "Package.swift":
                continue
            if not any(place in path.resolve().parents for place in (p.resolve() for p in places if p)):
                self.report(path, 1, "", "layout.brand-files", described["layout.brand-files"])

    def check_editions(self):
        """The public tree has no edition: none of its files names an edition's library, switch or settings."""
        described = self.rules["computed"]
        words = self.editions("public")
        if not words:
            return
        pattern = words_pattern(words)
        named = [s.lower() for s in self.rules.get("editions", {}).get("files", [])]
        for path in tree_files(self.root):
            relative = path.relative_to(self.root)
            if relative.parts[0] == "docs" or PROSE.match(path.name) or path.resolve() in self.kept:
                continue
            said = name_says(words, relative.as_posix()) or (path.suffix if path.suffix.lower() in named else None)
            if said:
                self.problems.append(f"{relative.as_posix()}: [editions.public] its name says {said} — "
                                     f"{described['editions.public']}")
            data = path.read_bytes()
            if b"\0" in data[:8192]:
                continue
            for number, line in enumerate(data.decode("utf-8", "ignore").splitlines(), 1):
                said = pattern.search(line)
                if said:
                    self.problems.append(f"{relative.as_posix()}:{number}: [editions.public] {said.group(0)} — "
                                         f"{described['editions.public']}")

    def check_stale(self):
        described = self.rules["computed"]
        for index, exception in enumerate(self.exceptions):
            identifier = exception.get("id", "?")
            if "only" in exception:
                self.problems.append(f"architecture-exceptions.json: [exceptions.form] {identifier} — {described['exceptions.form']}")
            if index not in self.used:
                self.problems.append(
                    f"architecture-exceptions.json: [exceptions.stale] {identifier} excuses nothing "
                    f"({exception['rule']} in {', '.join(exception.get('where', []))}) — take it out")
                continue
            for listed in sorted(set(exception.get("lines", [])), key=exception.get("lines", []).index):
                times = [written_as(one) for one in exception["lines"]].count(written_as(listed))
                freed = max((len(lines) for (at, written, _), lines in self.used_lines.items()
                             if at == index and written == written_as(listed)), default=0)
                if freed < times:
                    what = (f"names a line that {exception['rule']} does not catch" if not freed else
                            f"names a line {times} times, but no file it names has it more than {freed}")
                    self.problems.append(
                        f"architecture-exceptions.json: [exceptions.stale] {identifier} {what} in "
                        f"{', '.join(exception.get('where', []))} — take the line out: {listed.strip()}")

    def run(self):
        self.check_editions()
        self.check_imports()
        self.check_patterns()
        self.check_ports()
        self.check_screens()
        self.check_state()
        self.check_locator()
        self.check_tests()
        self.check_layout()
        self.check_stale()
        return sorted(self.problems)


def self_test():
    # (source, what must still be there, what must be gone)
    cases = [
        ('let a = "Date()" // Date()\nlet b = Date()', ["let b = Date()"], ['"Date()"', "// Date()"]),
        ('let a = "x \\(Date()) y"', ["Date()"], [" x ", " y"]),
        ("/* a /* b */ UserDefaults */ let c = 1", ["let c = 1"], ["UserDefaults"]),
        ('let a = #"raw "quoted" UserDefaults"#', ["let a ="], ["UserDefaults"]),
        ('let a = """\nUserDefaults\n"""\nlet b = 2', ["let b = 2"], ["UserDefaults"]),
        ('let a = "\\"UserDefaults\\""; let d = 3', ["let d = 3"], ["UserDefaults"]),
    ]
    failed = []
    for source, kept, gone in cases:
        code = code_of(source)
        if code.count("\n") != source.count("\n") or len(code) != len(source):
            failed.append(f"the shape changed: {source!r}")
        failed += [f"lost {piece!r} in {source!r}" for piece in kept if piece not in code]
        failed += [f"kept {piece!r} in {source!r}" for piece in gone if piece in code]
    imports = ["import Foundation", "@testable import Domain", "public import Observation", "import struct Domain.Item",
               "  @preconcurrency import AppKit"]
    found = [m.group(1).split(".")[0] for m in IMPORT.finditer("\n".join(imports))]
    if found != ["Foundation", "Domain", "Observation", "Domain", "AppKit"]:
        failed.append(f"imports read as {found}")
    protocols = ["protocol A {}", "public protocol B: Sendable {}", "public nonisolated protocol C {}",
                 "@MainActor public protocol D {}", "  package protocol E {}", "let protocolName = 1",
                 "@available(macOS 14, *) nonisolated public protocol F {}"]
    found = [m.group(1) for m in PROTOCOL.finditer("\n".join(protocols))]
    if found != ["A", "B", "C", "D", "E", "F"]:
        failed.append(f"protocols read as {found}")
    references = ["final class A {}", "public actor B {}", "  class func make() {}", "class var name: String { \"\" }",
                  "@MainActor public final class C: NSObject {}", "struct D {}", "enum E { case classroom }"]
    found = [m.group(1) for m in REFERENCE_TYPE.finditer("\n".join(references))]
    if found != ["A", "B", "C"]:
        failed.append(f"classes and actors read as {found}")
    values = ["struct A {}", "public enum B: String {}", "@MainActor indirect enum C {}", "final class D {}", "let structure = 1"]
    found = [m.group(1) for m in VALUE_TYPE.finditer("\n".join(values))]
    if found != ["A", "B", "C"]:
        failed.append(f"structs and enums read as {found}")
    held = ["static let cache = NSCache<NSString, Entry>()", "    private static let store: Store = .init()",
            "let log = Logger(subsystem: name, category: name)", "  let local = Store()", "static let names: [String] = []",
            "static let made: Store = { Store() }()"]
    found = [(m.group("name"), m.group("type"), m.group("made")) for m in HELD.finditer("\n".join(held))]
    if found != [("cache", None, "NSCache"), ("store", "Store", None), ("log", None, "Logger"), ("names", None, None),
                 ("made", "Store", None)]:
        failed.append(f"shared constants read as {found}")
    reached = ["static let defaults = UserDefaults.standard", "static let files = FileManager.default.urls(for: x)",
               "static let host = ProcessInfo.processInfo", "static let style: Style = .standard"]
    found = [m.group("reached") for m in HELD.finditer("\n".join(reached))]
    if found != ["UserDefaults", None, "ProcessInfo", None]:
        failed.append(f"process-wide instances held read as {found}")
    kept = ["    private let defaults: UserDefaults", "    let board = NSPasteboard(name: .drag)",
            "init(keys: [String], store: UserDefaults?) {}", "func read(from pasteboard: NSPasteboard) {}",
            "let suite = UserDefaults.standard", "let type: NSPasteboard.PasteboardType = .string",
            "center.addObserver(forName: UserDefaults.didChangeNotification, object: nil)", "let copy = info.draggingPasteboard",
            "save(store: UserDefaults(suiteName: name))"]
    found = list(holders("\n".join(kept), r"UserDefaults|NSPasteboard"))
    if found != ["defaults", "board", "store", "pasteboard", "suite"]:
        failed.append(f"names that hold a settings store or a pasteboard read as {found}")
    calls = [('let a = (try? String(contentsOf: url)) ?? Bundle.main.x', r"\bString\(contentsOf", False),
             ('let a = try? String(contentsOf: Bundle.main.url(forResource: "a", withExtension: nil)!)', r"\bString\(contentsOf", True),
             ("let a = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion", r"\bNSWorkspace\b", True)]
    for line, caught, freed in calls:
        match = re.search(caught, line)
        if bool(re.compile(r"Bundle\.|\.accessibilityDisplay").search(line, *reach_of(line, match))) != freed:
            failed.append(f"what frees a caught call reads wrong: {line}")
    failures = ["func a() throws", "func b() async throws -> Int", "func c() throws(Failure)", "func d() -> Result<Int, any Error>",
                "func e(_ work: () throws(Failure) -> Void) rethrows", "var last: Error?", "enum Failure: Error {}",
                "func f() throws(Error)", "func g() async throws(any Error) -> Int"]
    found = [line for line in failures if UNTYPED_FAILURE.search(line)]
    if found != [failures[0], failures[1], failures[3], failures[4], failures[5], failures[7], failures[8]]:
        failed.append(f"untyped failures read as {found}")
    if written_as("    case .a:   word( x )\t// note") != "case .a: word( x ) // note":
        failed.append("a written line keeps its indentation or its runs of blanks")
    said = words_pattern(["Kit", "KitView", "SWITCH"])
    lines = ["import Kit", "import KitView", "let x = KitViewer()", "let toolkit = 1", "#if SWITCH", "MY_SWITCH = 1"]
    found = [m.group(0) for line in lines for m in [said.search(line)] if m]
    if found != ["Kit", "KitView", "KitView", "SWITCH"]:
        failed.append(f"an edition's words read as {found}")
    if [name_says(["Kit"], name) for name in ("Licenses-Kit.md", "kit.txt", "kits.png", "KitView.swift")] != ["Kit", "kit", None, "Kit"]:
        failed.append("an edition's words in a file's name read wrong")
    groups = [("Group { if let a { Text(a) } }.navigationTitle(t).task { go() }", 1),
              ("Group {\n if a { Form { x } } else if b, c.contains(where: { $0 }) { y }\n}\n.sheet(isPresented: $s) { z } onDismiss: { w }\n.onAppear { go() }", 1),
              ("Group { if a { x } else { EmptyView() } }.task(id: q) { go() }.task { go() }", 2),
              ("Group { if a { x } else { ProgressView() } }.task { go() }", 0), ("Group { if a { x }; Text(b) }.task { go() }", 0),
              ("Group { if a { x } }.padding()", 0), ("VStack { if a { x } }.task { go() }", 0),
              ("Group { if a { x.task { go() } } }", 0), ("Group { switch a { case .b: x } }.task { go() }", 0)]
    for source, expected in groups:
        if len(list(loads_on_nothing(source))) != expected:
            failed.append(f"work that hangs on an empty Group reads wrong: {source!r}")
    if [name for name in ("README.md", "README.ko.md", "LICENSE", "Licenses-Kit.md", "notice.txt") if PROSE.match(name)] \
            != ["README.md", "README.ko.md", "LICENSE", "notice.txt"]:
        failed.append("a repository's prose is not told from its files")
    return failed


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    here = Path(__file__).resolve().parent
    parser.add_argument("--root", type=Path, default=here.parent, help="the client's repository (default: this one)")
    parser.add_argument("--rules", type=Path, default=here / "architecture-rules.json")
    parser.add_argument("--layout", type=Path, default=here / "architecture.json")
    parser.add_argument("--exceptions", type=Path, default=here / "architecture-exceptions.json")
    parser.add_argument("--sources", action="append", default=[], help="another folder to check as screens")
    parser.add_argument("--overlay", type=Path, help="the distribution side: its own architecture.json and exceptions")
    parser.add_argument("--self-test", action="store_true")
    arguments = parser.parse_args()

    failed = self_test()
    if failed:
        print("\n".join(f"check_layers.py: {line}" for line in failed))
        return 1
    if arguments.self_test:
        print("check_layers.py reads Swift as it should")
        return 0

    rules_text = arguments.rules.read_bytes()
    rules = json.loads(rules_text.decode("utf-8"))
    layout = json.loads(arguments.layout.read_text(encoding="utf-8"))
    exceptions = json.loads(arguments.exceptions.read_text(encoding="utf-8")) if arguments.exceptions.is_file() else []
    root = arguments.root.resolve()
    overlay = arguments.overlay.resolve() if arguments.overlay else None
    brand = {}
    if overlay:
        added = overlay / "architecture.json"
        if added.is_file():
            brand = json.loads(added.read_text(encoding="utf-8"))
            for layer, extras in brand.get("extraImports", {}).items():
                layout.setdefault("extraImports", {}).setdefault(layer, []).extend(extras)
        excused = overlay / "architecture-exceptions.json"
        if excused.is_file():
            exceptions = exceptions + json.loads(excused.read_text(encoding="utf-8"))
    # The rules name the editions' words; the copy of them in the tree is the rules, not an edition (whether the copy is
    # the canonical one is the outside check's to say).
    kept = [root / "scripts" / "architecture-rules.json"]
    kept += [path for path in (root / "scripts").glob("*.json") if path.read_bytes() == rules_text]
    problems = Checker(root, rules, layout, exceptions, arguments.sources, overlay, brand, kept).run()
    for line in problems:
        print(line)
    if problems:
        print(f"{len(problems)} problem(s) — the layers do not hold")
        return 1
    print("the layers hold")
    return 0


if __name__ == "__main__":
    sys.exit(main())
