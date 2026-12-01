import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Layouts
import "../../theme" as ShellTheme
import "../../components"

// Wallpaper picker with live preview. Browsing changes the wallpaper and the
// shell colours as you go; Enter keeps it, Esc puts everything back.
//   qs ipc call wallpaper toggle   open / cancel
//   qs ipc call wallpaper reset    back to Hyprland's wallpaper and stock colours
// Images live in ~/Pictures/Wallpapers (png, jpg, jpeg, webp).
Scope {
    id: root

    property bool open: false
    property int sel: -1
    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"

    function selectedPath(): string {
        return (sel >= 0 && sel < files.count) ? files.get(sel, "filePath") : "";
    }

    function selectedName(): string {
        return (sel >= 0 && sel < files.count) ? files.get(sel, "fileName") : "";
    }

    function dismiss(): void {
        ShellTheme.Palette.cancelPreview();
        open = false;
    }

    function applySelected(): void {
        const p = selectedPath();
        if (p) ShellTheme.Palette.commit(p);
        else ShellTheme.Palette.cancelPreview();
        open = false;
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void {
            if (root.open) root.dismiss();
            else root.open = true;
        }
        function close(): void {
            if (root.open) root.dismiss();
        }
        function reset(): void {
            ShellTheme.Palette.reset();
            root.open = false;
        }
    }

    FolderListModel {
        id: files
        folder: "file://" + root.dir
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
        showDirs: false
        caseSensitive: false
        sortField: FolderListModel.Name
    }

    // Wait a moment after the selection settles before re-colouring
    Timer {
        id: previewTimer
        interval: 120
        onTriggered: {
            const p = root.selectedPath();
            if (p && root.open) ShellTheme.Palette.preview(p);
        }
    }

    PanelWindow {
        id: win

        visible: root.open
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        width: 940
        height: 610

        WlrLayershell.namespace: "qs-wallpaper-picker"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Panel {
            anchors.centerIn: parent
            width: 940
            height: 610
            title: "WALLPAPER // PALETTE"
            tint: ShellTheme.Theme.cyan
            color: ShellTheme.Theme.popupGlass

            Loader {
                anchors.fill: parent
                active: root.open

                sourceComponent: FocusScope {
                    focus: true
                    property bool escapePending: false

                    Timer {
                        id: escapeResetTimer
                        interval: 450
                        repeat: false
                        onTriggered: parent.escapePending = false
                    }

                    Component.onCompleted: {
                        forceActiveFocus();
                        for (let i = 0; i < files.count; i++) {
                            if (files.get(i, "filePath") === ShellTheme.Palette.committedPath) {
                                grid.currentIndex = i;
                                return;
                            }
                        }
                        grid.currentIndex = files.count > 0 ? 0 : -1;
                    }

                    Keys.onPressed: event => {
                        let handled = true;
                        switch (event.key) {
                        case Qt.Key_Left: grid.moveCurrentIndexLeft(); break;
                        case Qt.Key_Right: grid.moveCurrentIndexRight(); break;
                        case Qt.Key_Up: grid.moveCurrentIndexUp(); break;
                        case Qt.Key_Down: grid.moveCurrentIndexDown(); break;
                        case Qt.Key_Return:
                        case Qt.Key_Enter: root.applySelected(); break;
                        case Qt.Key_Escape:
                            if (escapePending) {
                                escapeResetTimer.stop();
                                escapePending = false;
                                root.dismiss();
                            } else {
                                escapePending = true;
                                escapeResetTimer.restart();
                            }
                            break;
                        default: handled = false;
                        }
                        event.accepted = handled;
                    }

                    Connections {
                        target: files

                        function onCountChanged() {
                            if (!root.open || files.count === 0 || grid.currentIndex >= 0)
                                return;

                            let selected = -1;
                            for (let i = 0; i < files.count; i++) {
                                if (files.get(i, "filePath") === ShellTheme.Palette.committedPath) {
                                    selected = i;
                                    break;
                                }
                            }

                            grid.currentIndex = selected >= 0 ? selected : 0;
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        // Large preview with the palette swatches
                        ClippingRectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 270
                            radius: 10
                            color: ShellTheme.Theme.dim

                            Image {
                                anchors.fill: parent
                                source: root.selectedPath() ? "file://" + root.selectedPath() : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                sourceSize: Qt.size(1280, 720)
                            }

                            Rectangle {
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    bottom: parent.bottom
                                }
                                height: 44
                                color: Qt.rgba(0, 0, 0, 0.6)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    spacing: 10

                                    Text {
                                        Layout.fillWidth: true
                                        text: root.selectedName().toUpperCase() || "NO IMAGE"
                                        color: ShellTheme.Theme.fg
                                        font.family: ShellTheme.Theme.mono
                                        font.pixelSize: ShellTheme.Theme.fontSize
                                        font.bold: true
                                        elide: Text.ElideMiddle
                                    }
                                    Rectangle { width: 22; height: 22; radius: 6; color: ShellTheme.Theme.cyan }
                                    Rectangle { width: 22; height: 22; radius: 6; color: ShellTheme.Theme.magenta }
                                    Rectangle { width: 22; height: 22; radius: 6; color: ShellTheme.Theme.periwinkle }
                                    Rectangle { width: 22; height: 22; radius: 6; color: ShellTheme.Theme.violet }
                                    Rectangle {
                                        width: 22
                                        height: 22
                                        radius: 6
                                        color: ShellTheme.Theme.panel
                                        border.width: 1
                                        border.color: ShellTheme.Theme.line
                                    }
                                }
                            }
                        }

                        // Thumbnails
                        GridView {
                            id: grid

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            cellWidth: 176
                            cellHeight: 104
                            model: files
                            currentIndex: -1

                            onCurrentIndexChanged: {
                                root.sel = currentIndex;
                                previewTimer.restart();
                            }

                            delegate: Item {
                                id: cell

                                required property int index
                                required property string filePath
                                readonly property bool current: GridView.isCurrentItem
                                readonly property bool committed: filePath === ShellTheme.Palette.committedPath

                                width: grid.cellWidth
                                height: grid.cellHeight

                                ClippingRectangle {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    radius: 8
                                    color: ShellTheme.Theme.dim
                                    border.width: cell.current ? 2 : 1
                                    border.color: cell.current ? ShellTheme.Theme.cyan : ShellTheme.Theme.line

                                    Image {
                                        anchors.fill: parent
                                        source: "file://" + cell.filePath
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        sourceSize: Qt.size(240, 140)
                                    }

                                    Rectangle {
                                        visible: cell.committed
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.margins: 6
                                        width: tag.implicitWidth + 12
                                        height: 16
                                        radius: 4
                                        color: ShellTheme.Theme.magenta

                                        Text {
                                            id: tag
                                            anchors.centerIn: parent
                                            text: "CURRENT"
                                            color: ShellTheme.Theme.onAccent
                                            font.family: ShellTheme.Theme.mono
                                            font.pixelSize: 9
                                            font.bold: true
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: grid.currentIndex = cell.index
                                    onDoubleClicked: {
                                        grid.currentIndex = cell.index;
                                        root.applySelected();
                                    }
                                }
                            }

                            Text {
                                visible: files.count === 0
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                text: "No images found.\nPut png, jpg or webp files in ~/Pictures/Wallpapers"
                                color: ShellTheme.Theme.muted
                                font.family: ShellTheme.Theme.mono
                                font.pixelSize: ShellTheme.Theme.fontSize
                            }
                        }

                        // Footer
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 14

                            Text {
                                text: "ARROWS BROWSE  (LIVE PREVIEW)"
                                color: ShellTheme.Theme.muted
                                font.family: ShellTheme.Theme.mono
                                font.pixelSize: 9
                            }
                            Text {
                                text: files.count + " IMAGES"
                                color: ShellTheme.Theme.muted
                                font.family: ShellTheme.Theme.mono
                                font.pixelSize: 9
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: "ENTER APPLY  /  ESC x2 CANCEL"
                                color: ShellTheme.Theme.magenta
                                font.family: ShellTheme.Theme.mono
                                font.pixelSize: 9
                            }
                            Rectangle {
                                Layout.preferredWidth: 80
                                Layout.preferredHeight: 28
                                radius: 8
                                color: ShellTheme.Theme.cyan

                                Text {
                                    anchors.centerIn: parent
                                    text: "APPLY"
                                    color: ShellTheme.Theme.onAccent
                                    font.family: ShellTheme.Theme.mono
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.applySelected()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
