import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import "../../theme"
import "../../services"

// Floating dock: launcher button, pinned apps, and running windows.
// Pin apps by editing config/dock.json (desktop file ids, e.g. "firefox").
Scope {
    id: root

    property var pinnedIds: []

    FileView {
        path: Quickshell.shellPath("config/dock.json")
        onLoaded: {
            try {
                root.pinnedIds = JSON.parse(text()).pinned || [];
            } catch (e) {
                root.pinnedIds = [];
            }
        }
    }

    // Pinned apps first, then any other running apps. Windows are grouped per app.
    readonly property var items: {
        const out = [];
        const byKey = {};

        for (const id of pinnedIds) {
            const entry = DesktopEntries.heuristicLookup(id);
            const key = (entry?.id ?? id).toLowerCase();
            if (byKey[key])
                continue;
            const item = { key: key, entry: entry, appId: id, windows: [], pinned: true };
            byKey[key] = item;
            out.push(item);
        }

        const tops = ToplevelManager.toplevels.values;
        for (let i = 0; i < tops.length; i++) {
            const t = tops[i];
            const entry = DesktopEntries.heuristicLookup(t.appId);
            const key = (entry?.id ?? t.appId).toLowerCase();
            let item = byKey[key];
            if (!item) {
                item = { key: key, entry: entry, appId: t.appId, windows: [], pinned: false };
                byKey[key] = item;
                out.push(item);
            }
            item.windows.push(t);
        }
        return out;
    }

    function iconFor(item): string {
        const name = item.entry?.icon || item.appId.toLowerCase();
        if (name.startsWith("/"))
            return "file://" + name;
        return Quickshell.iconPath(name, "application-x-executable");
    }

    function labelFor(item): string {
        return item.entry?.name || (item.windows.length > 0 ? item.windows[0].title : "") || item.appId;
    }

    // Launch if closed, otherwise focus (cycling through windows if there are several)
    function activateItem(item): void {
        if (item.windows.length === 0) {
            if (item.entry)
                item.entry.execute();
            return;
        }
        const w = item.windows;
        const idx = w.findIndex(t => t.activated);
        w[(idx + 1) % w.length].activate();
    }

    PanelWindow {
        id: win

        anchors.bottom: true
        margins.bottom: Theme.gap
        implicitWidth: pill.width + 200
        implicitHeight: Theme.dockHeight + 40
        exclusiveZone: Theme.dockHeight + Theme.gap
        color: "transparent"
        // Only the pill takes input; the transparent area above it (used by
        // tooltips) lets clicks through.
        mask: Region { item: pill }
        WlrLayershell.namespace: "qs-dock"

        Rectangle {
            id: pill

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            height: Theme.dockHeight
            width: row.implicitWidth + 24
            radius: 18
            color: Theme.glass
            border.width: 1
            border.color: Theme.alpha(Theme.cyan, 0.33)

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 10

                // Launcher button
                Item {
                    width: 38
                    height: 38

                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: Theme.alpha(Theme.magenta, launchArea.containsMouse || UiState.launcherOpen ? 0.28 : 0.14)
                        border.width: 1
                        border.color: Theme.alpha(Theme.magenta, 0.6)
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "\uf00a"
                        color: Theme.magenta
                        font.family: Theme.mono
                        font.pixelSize: 17
                    }
                    MouseArea {
                        id: launchArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: UiState.launcherOpen = !UiState.launcherOpen
                    }
                }

                Repeater {
                    model: root.items

                    Item {
                        id: cell

                        required property var modelData
                        readonly property bool running: modelData.windows.length > 0
                        readonly property bool active: modelData.windows.some(t => t.activated)

                        width: 38
                        height: 38

                        Rectangle {
                            anchors.fill: parent
                            radius: 11
                            color: Theme.alpha(Theme.cyan, cell.active ? 0.22 : (area.containsMouse ? 0.14 : 0.07))
                            border.width: 1
                            border.color: Theme.alpha(Theme.cyan, cell.active ? 0.9 : 0.35)
                        }

                        IconImage {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            source: root.iconFor(cell.modelData)
                        }

                        // Running indicator; longer when this app has focus
                        Rectangle {
                            visible: cell.running
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: -5
                            width: cell.active ? 14 : 6
                            height: 2
                            radius: 1
                            color: Theme.magenta
                        }

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    // middle click: new window
                                    if (cell.modelData.entry)
                                        cell.modelData.entry.execute();
                                } else {
                                    root.activateItem(cell.modelData);
                                }
                            }
                        }

                        // Tooltip
                        Rectangle {
                            visible: area.containsMouse
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.top
                            anchors.bottomMargin: 14
                            width: tip.implicitWidth + 20
                            height: tip.implicitHeight + 12
                            radius: 8
                            color: Theme.popupGlass
                            border.width: 1
                            border.color: Theme.alpha(Theme.cyan, 0.5)

                            Text {
                                id: tip
                                anchors.centerIn: parent
                                text: root.labelFor(cell.modelData)
                                color: Theme.fg
                                font.family: Theme.mono
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
