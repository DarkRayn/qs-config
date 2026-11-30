import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../theme"

// Always-on desktop widgets on the background layer (visible on empty
// workspaces and in gaps between windows).
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        margins {
            top: Theme.popupTop
            left: Theme.gapOuter
            right: Theme.gapOuter
            bottom: Theme.gapOuter + Theme.dockReserve
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "qs-desktop"

        CalendarWidget { x: 0; y: 0; width: 224; height: 288 }
        MonitorWidget { x: 236; y: 0; width: 460; height: 140 }
        MediaWidget { x: 236; y: 152; width: 460; height: 170 }
        VisualizerWidget {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 150
        }
    }
}
