import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"
import "../../components"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        margins {
            top: Theme.gap
            left: Theme.gapOuter
            right: Theme.gapOuter
        }
        implicitHeight: Theme.barHeight
        exclusiveZone: Theme.barHeight + Theme.gap
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"

        readonly property var bat: UPower.displayDevice
        // Some builds report 0..1, others 0..100
        readonly property real batPct: bat.percentage <= 1 ? bat.percentage * 100 : bat.percentage

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: Theme.glass
            border.width: 1
            border.color: Theme.alpha(Theme.cyan, 0.33)

            // Left: badge + workspaces
            RowLayout {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Rectangle {
                    implicitWidth: darkLakeText.implicitWidth + 24
                    implicitHeight: 22
                    radius: 8
                    color: Theme.panel
                    border.width: 1
                    border.color: Theme.magenta
                    Text {
                        id: darkLakeText
                        anchors.centerIn: parent
                        text: "◈ DL//"
                        color: Theme.cyan
                        font.family: "FantasqueSansM Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                Rectangle {
                    implicitWidth: runText.implicitWidth + 20
                    implicitHeight: 22
                    radius: 7
                    color: Theme.alpha(Theme.magenta, UiState.launcherOpen ? 0.28 : 0.10)
                    border.width: 1
                    border.color: Theme.alpha(Theme.magenta, 0.65)

                    Text {
                        id: runText
                        anchors.centerIn: parent
                        text: "RUN"
                        color: Theme.magenta
                        font.family: Theme.mono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: UiState.launcherOpen = !UiState.launcherOpen
                    }
                }

                RowLayout {
                    spacing: 4
                    Repeater {
                        model: 5
                        Rectangle {
                            id: ws
                            required property int index
                            readonly property int wsId: index + 1
                            readonly property bool focused: Hyprland.focusedWorkspace?.id === wsId
                            readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

                            Layout.preferredWidth: focused ? 40 : 24
                            Layout.preferredHeight: 20
                            radius: 10
                            color: focused ? Theme.cyan : "transparent"
                            border.width: focused ? 0 : 1
                            border.color: Theme.line

                            Text {
                                anchors.centerIn: parent
                                text: "0" + ws.wsId
                                color: ws.focused ? Theme.onAccent : (ws.occupied ? Theme.fg : Theme.muted)
                                font.family: Theme.mono
                                font.pixelSize: 11
                                font.bold: ws.focused
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = '" + ws.wsId + "' })")
                            }
                        }
                    }

                }

                Divider {
                    visible: Plugins.barLeft.length > 0
                }

                Repeater {
                    model: Plugins.barLeft
                    delegate: Loader {
                        required property var modelData
                        Layout.preferredWidth: item ? item.implicitWidth : 0
                        Layout.preferredHeight: item ? item.implicitHeight : 0
                        source: Plugins.entryUrl(modelData, "barEntry")
                    }
                }
            }

            // Center: clock
            Row {
                anchors.centerIn: parent
                spacing: 14
                Text {
                    text: Qt.formatDateTime(clock.date, "hh:mm")
                    color: Theme.fg
                    font.family: Theme.mono
                    font.pixelSize: 14
                    font.bold: true
                }
                Text {
                    text: Qt.formatDateTime(clock.date, "ddd dd.MM").toUpperCase()
                    color: Theme.muted
                    font.family: Theme.mono
                    font.pixelSize: Theme.fontSize
                }
                WeatherChip {}
            }

            // Right: tray + meters + power
            RowLayout {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                RowLayout {
                    spacing: 8
                    Repeater {
                        model: SystemTray.items
                        MouseArea {
                            id: trayItem
                            required property SystemTrayItem modelData
                            Layout.preferredWidth: 18
                            Layout.preferredHeight: 18
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton) {
                                    modelData.activate();
                                } else if (modelData.hasMenu) {
                                    const p = trayItem.mapToItem(null, 0, trayItem.height);
                                    modelData.display(win, p.x, p.y);
                                }
                            }
                            IconImage {
                                anchors.fill: parent
                                source: trayItem.modelData.icon
                            }
                        }
                    }
                }

                Divider {}

                SegMeter {
                    label: "CPU"
                    level: SysStats.cpu
                    value: Math.round(SysStats.cpu * 100) + "%"
                    tint: Theme.cyan
                }
                Divider {}
                SegMeter {
                    label: "MEM"
                    level: SysStats.mem
                    value: Math.round(SysStats.mem * 100) + "%"
                    tint: Theme.periwinkle
                }
                Divider {}
                SegMeter {
                    label: "VOL"
                    level: Audio.muted ? 0 : Math.min(1, Audio.volume)
                    value: Audio.muted ? "MUTE" : Math.round(Audio.volume * 100) + "%"
                    tint: Theme.magenta
                    onClicked: Audio.toggleMute()
                    onScrolled: delta => Audio.change(delta > 0 ? 0.05 : -0.05)
                }
                Divider {}
                SegMeter {
                    label: "NET"
                    level: Net.online ? 0.8 : 0
                    value: Net.label
                    tint: Theme.cyan
                }
                Divider {
                    visible: win.bat.isPresent
                }
                SegMeter {
                    visible: win.bat.isPresent
                    label: "BAT"
                    level: win.batPct / 100
                    value: Math.round(win.batPct) + "%"
                    tint: win.bat.state === UPowerDeviceState.Charging ? Theme.green : Theme.violet
                }

                Repeater {
                    model: Plugins.barRight
                    delegate: Loader {
                        required property var modelData
                        Layout.preferredWidth: item ? item.implicitWidth : 0
                        Layout.preferredHeight: item ? item.implicitHeight : 0
                        source: Plugins.entryUrl(modelData, "barEntry")
                    }
                }

                // Quick settings toggle
                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    radius: 8
                    color: Theme.alpha(Theme.cyan, UiState.quickOpen ? 0.3 : 0.13)
                    Text {
                        anchors.centerIn: parent
                        text: "\uf1de"
                        color: Theme.cyan
                        font.family: Theme.mono
                        font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: UiState.toggleQuick()
                    }
                }

                // Power button (placeholder; the power menu comes later)
                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    radius: 8
                    color: Theme.alpha(Theme.red, 0.13)
                    Text {
                        anchors.centerIn: parent
                        text: "\uf011"
                        color: Theme.red
                        font.family: Theme.mono
                        font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Quickshell.execDetached(["qs", "ipc", "call", "powerdrop", "toggle"])
                    }
                }
            }
        }
    }
}
