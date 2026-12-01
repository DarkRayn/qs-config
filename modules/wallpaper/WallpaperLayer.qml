import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../theme" as ShellTheme

// Draws the chosen wallpaper on the background layer, crossfading between
// images. When nothing is chosen it stays hidden and Hyprland's own
// wallpaper shows.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property var modelData
        screen: modelData

        visible: ShellTheme.Palette.path !== ""
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "black"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "qs-wallpaper"

        property string shown: ""

        // Previous image stays underneath while the next one loads and fades in
        Image {
            anchors.fill: parent
            source: win.shown ? "file://" + win.shown : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize: Qt.size(win.modelData.width * 1.5, win.modelData.height * 1.5)
        }

        Image {
            anchors.fill: parent
            source: ShellTheme.Palette.path ? "file://" + ShellTheme.Palette.path : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize: Qt.size(win.modelData.width * 1.5, win.modelData.height * 1.5)
            opacity: status === Image.Ready ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 300 }
            }

            onStatusChanged: {
                if (status === Image.Ready) win.shown = ShellTheme.Palette.path;
            }
        }
    }
}
