#!/usr/bin/env python3
"""Insert WeatherChip {} after the date text in the bar. Idempotent; backs up first."""
import os, shutil, sys

path = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/src/qs-config/modules/bar/Bar.qml")
s = open(path).read()

if "WeatherChip" in s:
    print("WeatherChip is already in the bar.")
    sys.exit(0)

marker = s.find('"ddd dd.MM"')
if marker < 0:
    print('Could not find the date text. Add "WeatherChip {}" next to it by hand.')
    sys.exit(1)

start = s.rfind("Text {", 0, marker)
line_start = s.rfind("\n", 0, start) + 1
indent = s[line_start:start]

depth, k = 0, s.find("{", start)
while k < len(s):
    if s[k] == "{":
        depth += 1
    elif s[k] == "}":
        depth -= 1
        if depth == 0:
            break
    k += 1
else:
    print("Could not match braces around the date text. Add WeatherChip {} by hand.")
    sys.exit(1)

shutil.copy(path, path + ".bak-weather")
s = s[: k + 1] + "\n" + indent + "WeatherChip {}" + s[k + 1 :]
open(path, "w").write(s)
print("Added WeatherChip to", path, "(backup: Bar.qml.bak-weather)")
