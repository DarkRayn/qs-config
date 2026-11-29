#!/usr/bin/env fish
if test (count $argv) -lt 1
    echo "Usage: ./new-plugin.fish <plugin-id> [tint]"
    exit 1
end
set -l id $argv[1]
set -l tint (test (count $argv) -ge 2; and echo $argv[2]; or echo "cyan")
set -l dir (dirname (status filename))/plugins/$id
python -c "
import os, json, sys
pid, tint, d = sys.argv[1], sys.argv[2], sys.argv[3]
title = pid.upper()
os.makedirs(d, exist_ok=True)
with open(f\"{d}/manifest.json\", \"w\") as f:
    json.dump({\"id\": pid, \"title\": title, \"enabled\": True, \"slot\": \"barRight\", \"popupAlign\": \"right\", \"tint\": tint, \"barEntry\": \"BarWidget.qml\", \"popupEntry\": \"PopupView.qml\", \"popupWidth\": 360, \"popupHeight\": 300}, f, indent=2)
with open(f\"{d}/BarWidget.qml\", \"w\") as f:
    f.write(f\"\"\"import QtQuick\nimport \"../../theme\"\nimport \"../../services\"\n\nRectangle {{\n    readonly property bool isOpen: UiState.activePlugin === \"{pid}\"\n    implicitWidth: lbl.implicitWidth + 16\n    implicitHeight: 24\n    radius: 8\n    color: Theme.alpha(Theme.{tint}, isOpen ? 0.28 : 0.13)\n    border.width: 1\n    border.color: Theme.alpha(Theme.{tint}, isOpen ? 0.8 : 0.35)\n\n    Text {{\n        id: lbl\n        anchors.centerIn: parent\n        text: \"{title}\"\n        color: Theme.fg\n        font.family: Theme.mono\n        font.pixelSize: 11\n        font.bold: true\n    }}\n\n    MouseArea {{\n        anchors.fill: parent\n        onClicked: UiState.togglePlugin(\"{pid}\")\n    }}\n}}\n\"\"\")
with open(f\"{d}/PopupView.qml\", \"w\") as f:
    f.write(f\"\"\"import QtQuick\nimport \"../../theme\"\n\nText {{\n    text: \"{title} // READY\"\n    color: Theme.fg\n    font.family: Theme.mono\n    font.pixelSize: Theme.fontSize\n}}\n\"\"\")
" $id $tint $dir
echo "Created plugin at $dir — run: qs ipc call plugins reload"
