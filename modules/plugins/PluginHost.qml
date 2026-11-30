import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../../theme"
import "../../services"
import "../../components"

Scope {
    id: host

    readonly property var currentPlugin: Plugins.findById(UiState.activePlugin)
    readonly property bool alignLeft: (currentPlugin?.popupAlign ?? currentPlugin?.slot) === "barLeft" || currentPlugin?.popupAlign === "left"
    readonly property color pluginTint: {
        const t = currentPlugin?.tint ?? "cyan";
        return Theme[t] !== undefined ? Theme[t] : Theme.cyan;
    }

    IpcHandler {
        target: "plugins"
        function toggle(pluginId: string): void {
            UiState.togglePlugin(pluginId);
        }
        function close(): void {
            UiState.activePlugin = "";
        }
        function reload(): void {
            Plugins.reload();
        }
    }

    PanelWindow {
        id: win
        visible: UiState.activePlugin !== "" && host.currentPlugin !== null
        anchors {
            top: true
            left: host.alignLeft
            right: !host.alignLeft
        }
        margins {
            top: Theme.popupTop
            left: host.alignLeft ? 225 : 0
            right: !host.alignLeft ? Theme.gapOuter : 0
        }
        implicitWidth: host.currentPlugin?.popupWidth ?? 420
        implicitHeight: host.currentPlugin?.popupHeight ?? 440
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-plugin"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            windows: [win]
            active: win.visible
            onCleared: UiState.activePlugin = ""
        }

        Panel {
            anchors.fill: parent
            title: (host.currentPlugin?.title ?? "PLUGIN").toUpperCase()
            tint: host.pluginTint
            color: Theme.popupGlass

            Loader {
                id: popupLoader
                anchors.fill: parent
                active: win.visible
                source: win.visible ? Plugins.entryUrl(host.currentPlugin, "popupEntry") : ""
            }
        }
    }
}
