#!/usr/bin/env python3
"""Add the Dock to shell.qml (import + instance). Idempotent; backs up first."""
import os, re, shutil, sys

path = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/src/qs-config/shell.qml")
s = open(path).read()

if "modules/dock" in s:
    print("Dock is already in shell.qml.")
    sys.exit(0)

imports = list(re.finditer(r"^import .*$", s, re.M))
last_brace = s.rfind("}")
if not imports or last_brace < 0:
    print("Could not parse shell.qml. Add 'import \"modules/dock\"' and 'Dock {}' by hand.")
    sys.exit(1)

shutil.copy(path, path + ".bak-dock")
end = imports[-1].end()
s = s[:end] + '\nimport "modules/dock"' + s[end:]
last_brace = s.rfind("}")
s = s[:last_brace].rstrip("\n") + "\n    Dock {}\n" + s[last_brace:]
open(path, "w").write(s)
print("Added Dock to", path, "(backup: shell.qml.bak-dock)")
