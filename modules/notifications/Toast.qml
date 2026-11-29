import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

Rectangle {
    id: root
    required property var modelData
    readonly property var notif: modelData
    readonly property bool critical: notif.urgency === NotificationUrgency.Critical
    readonly property color tint: critical ? Theme.red : Theme.cyan

    width: 360
    height: content.implicitHeight + 24
    visible: !UiState.dnd || critical
    radius: 10
    color: Theme.glass
    border.width: 1
    border.color: Theme.alpha(tint, 0.6)

    // Critical notifications stay until dismissed
    Timer {
        interval: root.notif.expireTimeout > 0 ? root.notif.expireTimeout * 1000 : 6000
        running: !root.critical
        onTriggered: root.notif.expire()
    }

    ColumnLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 12
        }
        spacing: 3

        Text {
            text: root.notif.appName.toUpperCase()
            color: root.tint
            font.family: Theme.mono
            font.pixelSize: 10
            font.letterSpacing: 1
        }
        Text {
            Layout.fillWidth: true
            text: root.notif.summary
            wrapMode: Text.Wrap
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: 13
            font.bold: true
        }
        Text {
            Layout.fillWidth: true
            visible: text.length > 0
            text: root.notif.body
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: Theme.fontSize
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.notif.dismiss()
    }
}
