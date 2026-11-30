import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"
import "../../services"
import "../../components"

Scope {
    id: root

    property var filteredApps: []

    // Launch counts, persisted so frequently used apps rank first
    property var usage: ({})
    readonly property string usagePath: Quickshell.env("HOME") + "/.local/state/qs-config/launcher-usage.json"

    function isSubsequence(q, s): bool {
        let i = 0;
        for (let j = 0; j < s.length && i < q.length; j++) {
            if (s[j] === q[i])
                i++;
        }
        return i === q.length;
    }

    function score(app, q): int {
        const name = app.name.toLowerCase();
        if (name.startsWith(q))
            return 100;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 80;
        if (name.includes(q))
            return 60;
        if (isSubsequence(q, name))
            return 40;

        const rest = [
            app.genericName || "",
            app.comment || "",
            (app.keywords || []).join(" "),
            (app.categories || []).join(" ")
        ].join(" ").toLowerCase();

        return rest.includes(q) ? 20 : 0;
    }

    function refreshApps(): void {
        const query = search.text.trim().toLowerCase();
        const apps = DesktopEntries.applications.values;
        const scored = [];

        for (let i = 0; i < apps.length; i++) {
            const app = apps[i];
            if (!app || app.noDisplay || !app.name)
                continue;

            const s = query ? score(app, query) : 1;
            if (s <= 0)
                continue;

            const used = Math.min(usage[app.id] || 0, 10);
            scored.push({ app: app, rank: s + used * 2 });
        }

        scored.sort((a, b) => (b.rank - a.rank) || a.app.name.localeCompare(b.app.name));

        filteredApps = scored.map(x => x.app);
        appList.currentIndex = filteredApps.length > 0 ? 0 : -1;
    }

    function close(): void {
        UiState.launcherOpen = false;
    }

    function launchSelected(): void {
        if (appList.currentIndex < 0 || appList.currentIndex >= filteredApps.length)
            return;

        const app = filteredApps[appList.currentIndex];

        const u = Object.assign({}, usage);
        u[app.id] = (u[app.id] || 0) + 1;
        usage = u;
        Quickshell.execDetached([
            "sh", "-c",
            'mkdir -p "$(dirname "$2")" && printf %s "$1" > "$2"',
            "sh", JSON.stringify(u), usagePath
        ]);

        close();
        app.execute();
    }

    FileView {
        path: root.usagePath
        onLoaded: {
            try {
                root.usage = JSON.parse(text());
            } catch (e) {
                root.usage = ({});
            }
            root.refreshApps();
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            UiState.launcherOpen = !UiState.launcherOpen;
        }

        function close(): void {
            root.close();
        }
    }

    PanelWindow {
        id: win

        visible: UiState.launcherOpen
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.namespace: "qs-launcher"

        Item {
            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0.01, 0.025, 0.06, 0.48)

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.close()
                }
            }

            Panel {
                id: launcherPanel

                anchors.centerIn: parent
                width: 620
                height: 520
                title: "RUN // APPLICATION INDEX"
                tint: Theme.cyan
                color: Theme.popupGlass

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        radius: 8
                        color: Theme.alpha(Theme.cyan, 0.07)
                        border.width: 1
                        border.color: Theme.alpha(Theme.cyan, 0.55)

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: ">"
                            color: Theme.cyan
                            font.family: Theme.mono
                            font.pixelSize: 16
                        }

                        TextInput {
                            id: search

                            anchors.left: parent.left
                            anchors.leftMargin: 34
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter

                            color: Theme.fg
                            selectionColor: Theme.alpha(Theme.cyan, 0.35)
                            selectedTextColor: Theme.fg
                            font.family: Theme.mono
                            font.pixelSize: 13
                            clip: true
                            selectByMouse: true
                            focus: true

                            onTextChanged: root.refreshApps()

                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Down) {
                                    if (appList.currentIndex < filteredApps.length - 1)
                                        appList.currentIndex++;
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Up) {
                                    if (appList.currentIndex > 0)
                                        appList.currentIndex--;
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    root.launchSelected();
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Escape) {
                                    root.close();
                                    event.accepted = true;
                                }
                            }

                            Text {
                                anchors.fill: parent
                                text: "Search installed applications..."
                                color: Theme.muted
                                font: search.font
                                visible: search.text.length === 0
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "APPLICATIONS"
                            color: Theme.cyan
                            font.family: Theme.mono
                            font.pixelSize: 10
                            font.bold: true
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: filteredApps.length + " MATCHES"
                            color: Theme.muted
                            font.family: Theme.mono
                            font.pixelSize: 10
                        }
                    }

                    ListView {
                        id: appList

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 4
                        model: root.filteredApps
                        currentIndex: root.filteredApps.length > 0 ? 0 : -1

                        delegate: Rectangle {
                            required property var modelData
                            required property int index

                            width: appList.width
                            height: 48
                            radius: 7

                            color: ListView.isCurrentItem
                                ? Theme.alpha(Theme.cyan, 0.13)
                                : "transparent"

                            border.width: ListView.isCurrentItem ? 1 : 0
                            border.color: Theme.alpha(Theme.cyan, 0.45)

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 30
                                    Layout.preferredHeight: 30
                                    radius: 6
                                    color: Theme.alpha(Theme.magenta, 0.12)
                                    border.width: 1
                                    border.color: Theme.alpha(Theme.magenta, 0.3)

                                    IconImage {
                                        anchors.centerIn: parent
                                        width: 22
                                        height: 22
                                        source: Quickshell.iconPath(modelData.icon || "application-x-executable", "application-x-executable")
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: ListView.isCurrentItem ? Theme.cyan : Theme.fg
                                        font.family: Theme.mono
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.genericName || modelData.comment || "APPLICATION"
                                        color: Theme.muted
                                        font.family: Theme.mono
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                }

                                Text {
                                    text: ListView.isCurrentItem ? "ENTER ↵" : "›"
                                    color: ListView.isCurrentItem ? Theme.cyan : Theme.dim
                                    font.family: Theme.mono
                                    font.pixelSize: 10
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true

                                // Only follow real mouse movement, so a still cursor
                                // under the list doesn't steal the selection
                                onPositionChanged: appList.currentIndex = index
                                onClicked: {
                                    appList.currentIndex = index;
                                    root.launchSelected();
                                }
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "↑↓ NAVIGATE"
                            color: Theme.muted
                            font.family: Theme.mono
                            font.pixelSize: 9
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: "ENTER LAUNCH  /  ESC CLOSE"
                            color: Theme.magenta
                            font.family: Theme.mono
                            font.pixelSize: 9
                        }
                    }
                }
            }
        }

        HyprlandFocusGrab {
            windows: [win]
            active: win.visible
            onCleared: root.close()
        }

        onVisibleChanged: {
            if (visible) {
                root.refreshApps();
                Qt.callLater(() => search.forceActiveFocus());
            }
        }
    }

    Component.onCompleted: root.refreshApps()
}
