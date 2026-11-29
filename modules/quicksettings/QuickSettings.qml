import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import QtQuick
import "../../theme"
import "../../services"
import "../../components"

// Popup toggled from the bar button or:  qs ipc call quick toggle
Scope {
    IpcHandler {
        target: "quick"
        function toggle(): void {
            UiState.quickOpen = !UiState.quickOpen;
        }
        function close(): void {
            UiState.quickOpen = false;
        }
    }

    PanelWindow {
        id: win
        visible: UiState.quickOpen
        anchors {
            top: true
            right: true
        }
        margins {
            top: Theme.popupTop
            right: Theme.gapOuter
        }
        implicitWidth: 380
        implicitHeight: col.implicitHeight + 52
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-quick"

        HyprlandFocusGrab {
            windows: [win]
            active: win.visible
            onCleared: UiState.quickOpen = false
        }

        Panel {
            anchors.fill: parent
            title: "QUICK"
            tint: Theme.cyan

            Column {
                id: col
                width: parent.width
                spacing: 14

                Flow {
                    width: parent.width
                    spacing: 8

                    Chip {
                        label: "WIFI"
                        tint: Theme.cyan
                        on: Net.wifiOn
                        onToggled: Net.toggleWifi()
                    }
                    Chip {
                        label: "BT"
                        tint: Theme.periwinkle
                        on: Bluetooth.defaultAdapter?.enabled ?? false
                        onToggled: {
                            if (Bluetooth.defaultAdapter)
                                Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
                        }
                    }
                    Chip {
                        label: "DND"
                        tint: Theme.magenta
                        on: UiState.dnd
                        onToggled: UiState.dnd = !UiState.dnd
                    }
                }

                SliderRow {
                    width: parent.width
                    label: "VOL"
                    tint: Theme.magenta
                    value: Audio.muted ? 0 : Audio.volume
                    onMoved: v => Audio.setVolume(v)
                }
                SliderRow {
                    width: parent.width
                    label: "MIC"
                    tint: Theme.periwinkle
                    value: Audio.micVolume
                    onMoved: v => Audio.setMicVolume(v)
                }
                SliderRow {
                    width: parent.width
                    visible: Brightness.available
                    label: "BRT"
                    tint: Theme.cyan
                    value: Brightness.level
                    onMoved: v => Brightness.set(v)
                }
            }
        }
    }
}
