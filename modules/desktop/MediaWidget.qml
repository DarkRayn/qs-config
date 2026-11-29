import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../components"

Panel {
    id: root
    title: "MEDIA"
    tint: Theme.magenta

    readonly property var player: {
        const ps = Mpris.players.values;
        return ps.find(p => p.isPlaying) ?? ps[0] ?? null;
    }
    readonly property real progress: player && player.length > 0 ? Math.min(1, player.position / player.length) : 0

    function fmt(s) {
        s = Math.max(0, Math.floor(s || 0));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.player?.isPlaying ?? false
        onTriggered: root.player.positionChanged()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            ClippingRectangle {
                Layout.preferredWidth: 88
                Layout.preferredHeight: 88
                radius: 10
                color: Theme.dim

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.magenta }
                        GradientStop { position: 0.55; color: Theme.periwinkle }
                        GradientStop { position: 1; color: Theme.cyan }
                    }
                }
                Image {
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "NOW PLAYING"
                    color: Theme.magenta
                    font.family: Theme.pixel
                    font.pixelSize: 16
                }
                Text {
                    Layout.fillWidth: true
                    text: root.player ? (root.player.trackTitle || "Unknown track") : "NOTHING PLAYING"
                    elide: Text.ElideRight
                    color: Theme.fg
                    font.family: Theme.mono
                    font.pixelSize: 14
                }
                Text {
                    Layout.fillWidth: true
                    text: root.player ? (root.player.trackArtist || "") : ""
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Theme.mono
                    font.pixelSize: Theme.fontSize
                }

                Row {
                    spacing: 20
                    topPadding: 6
                    Repeater {
                        model: [
                            { glyph: "\uf048", act: "prev" },
                            { glyph: "toggle", act: "toggle" },
                            { glyph: "\uf051", act: "next" }
                        ]
                        Text {
                            required property var modelData
                            text: modelData.act === "toggle" ? (root.player?.isPlaying ? "\uf04c" : "\uf04b") : modelData.glyph
                            color: Theme.fg
                            font.family: Theme.mono
                            font.pixelSize: 16
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                onClicked: {
                                    if (!root.player) return;
                                    if (parent.modelData.act === "prev") root.player.previous();
                                    else if (parent.modelData.act === "next") root.player.next();
                                    else root.player.togglePlaying();
                                }
                            }
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        Rectangle {
            Layout.fillWidth: true
            height: 4
            radius: 2
            color: Theme.dim
            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.cyan }
                    GradientStop { position: 1; color: Theme.magenta }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: root.fmt(root.player?.position)
                color: Theme.muted
                font.family: Theme.mono
                font.pixelSize: 11
            }
            Item { Layout.fillWidth: true }
            Text {
                text: root.fmt(root.player?.length)
                color: Theme.muted
                font.family: Theme.mono
                font.pixelSize: 11
            }
        }
    }
}
