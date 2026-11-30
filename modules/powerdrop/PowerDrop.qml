import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../components"

// Dropdown under the bar's power button: lock, sleep, power off.
// Toggle with:  qs ipc call powerdrop toggle
// Keys: L lock, S sleep, P power off, Esc close.
Scope {
    id: root

    property bool open: false

    function run(cmd) {
        open = false;
        Quickshell.execDetached(cmd);
    }

    IpcHandler {
        target: "powerdrop"
        function toggle(): void {
            root.open = !root.open;
        }
        function close(): void {
            root.open = false;
        }
    }

    PanelWindow {
        id: win

        visible: root.open
        anchors {
            top: true
            right: true
        }
        margins {
            top: Theme.popupTop
            right: Theme.gapOuter
        }
        implicitWidth: 230
        implicitHeight: 190
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-powerdrop"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        HyprlandFocusGrab {
            windows: [win]
            active: win.visible
            onCleared: root.open = false
        }

        Panel {
            anchors.fill: parent
            title: "POWER"
            tint: Theme.red
            color: Theme.popupGlass

            // Recreated on every open so the confirm state starts clean
            Loader {
                anchors.fill: parent
                active: root.open

                sourceComponent: Item {
                    focus: true
                    Component.onCompleted: forceActiveFocus()

                    Keys.onPressed: event => {
                        switch (event.key) {
                        case Qt.Key_Escape: root.open = false; break;
                        case Qt.Key_L: lockRow.trigger(); break;
                        case Qt.Key_S: sleepRow.trigger(); break;
                        case Qt.Key_P: powerRow.trigger(); break;
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 4

                        PowerRow {
                            id: lockRow
                            glyph: "\uf023"
                            label: "LOCK"
                            hint: "L"
                            tint: Theme.cyan
                            // short delay so the dropdown is gone before hyprlock takes its snapshot
                            onActivated: root.run(["sh", "-c", "sleep 0.25; pidof hyprlock >/dev/null || hyprlock"])
                        }
                        PowerRow {
                            id: sleepRow
                            glyph: "\uf186"
                            label: "SLEEP"
                            hint: "S"
                            tint: Theme.violet
                            // lock first so the session is locked when you wake it
                            onActivated: root.run(["sh", "-c", "sleep 0.25; (pidof hyprlock >/dev/null || hyprlock) & sleep 1.2; systemctl suspend"])
                        }
                        PowerRow {
                            id: powerRow
                            glyph: "\uf011"
                            label: "POWER OFF"
                            hint: "P"
                            tint: Theme.red
                            needsConfirm: true
                            onActivated: root.run(["systemctl", "poweroff"])
                        }
                    }
                }
            }
        }
    }
}
