#!/usr/bin/env python3
"""Wire the power dropdown into the shell:
  1. add the import and PowerDrop {} to shell.qml
  2. make the bar's power button open it
Idempotent; backs up both files first."""
import os, re, shutil, sys

root = os.path.expanduser("~/src/qs-config")
shell = os.path.join(root, "shell.qml")
bar = os.path.join(root, "modules/bar/Bar.qml")
if len(sys.argv) > 2:
    shell, bar = sys.argv[1], sys.argv[2]

CLICK = 'onClicked: Quickshell.execDetached(["qs", "ipc", "call", "powerdrop", "toggle"])'

def patch_shell(p):
    s = open(p).read()
    if "modules/powerdrop" in s:
        print("shell.qml: already wired")
        return True
    imports = list(re.finditer(r"^import .*$", s, re.M))
    if not imports or s.rfind("}") < 0:
        print('shell.qml: could not parse. Add import "modules/powerdrop" and PowerDrop {} by hand.')
        return False
    shutil.copy(p, p + ".bak-powerdrop")
    end = imports[-1].end()
    s = s[:end] + '\nimport "modules/powerdrop"' + s[end:]
    last = s.rfind("}")
    s = s[:last].rstrip("\n") + "\n    PowerDrop {}\n" + s[last:]
    open(p, "w").write(s)
    print("shell.qml: added PowerDrop (backup: shell.qml.bak-powerdrop)")
    return True

def match_end(s, open_idx):
    depth, k = 0, open_idx
    while k < len(s):
        if s[k] == "{":
            depth += 1
        elif s[k] == "}":
            depth -= 1
            if depth == 0:
                return k
        k += 1
    return -1

def patch_bar(p):
    s = open(p).read()
    if '"powerdrop"' in s:
        print("Bar.qml: already wired")
        return True
    glyph = s.find("\\uf011")
    if glyph < 0:
        print("Bar.qml: could not find the power button glyph. Wire it by hand (see message).")
        return False
    start = s.rfind("Rectangle {", 0, glyph)
    brace = s.find("{", start)
    end = match_end(s, brace)
    if start < 0 or end < 0:
        print("Bar.qml: could not match the power button block.")
        return False
    block = s[start:end]
    shutil.copy(p, p + ".bak-powerdrop")

    # an earlier hand-added MouseArea pointing at the full power menu: retarget it
    m = re.search(r'onClicked:\s*Quickshell\.execDetached\(\[[^\]]*"power"[^\]]*\]\)', block)
    if m:
        block = block[:m.start()] + CLICK + block[m.end():]
        s = s[:start] + block + s[end:]
    else:
        line_start = s.rfind("\n", 0, start) + 1
        indent = s[line_start:start]
        add = (f"\n{indent}    MouseArea {{\n{indent}        anchors.fill: parent\n"
               f"{indent}        {CLICK}\n{indent}    }}\n{indent}")
        s = s[:end].rstrip() + add + s[end:]
    open(p, "w").write(s)
    print("Bar.qml: power button now opens the dropdown (backup: Bar.qml.bak-powerdrop)")
    return True

ok1 = patch_shell(shell)
ok2 = patch_bar(bar)
sys.exit(0 if ok1 and ok2 else 1)
