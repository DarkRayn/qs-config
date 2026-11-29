import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import "../../theme"

// Built-in notification daemon. Stop mako/dunst/swaync first, or the
// D-Bus name will already be taken.
Scope {
    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: false
        imageSupported: false
        onNotification: n => {
            n.tracked = true;
        }
    }

    PanelWindow {
        anchors {
            top: true
            right: true
        }
        margins {
            top: Theme.popupTop
            right: Theme.gapOuter
        }
        implicitWidth: 360
        implicitHeight: Math.max(1, col.height)
        visible: col.height > 0
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-notifications"

        Column {
            id: col
            width: parent.width
            spacing: 8

            Repeater {
                model: server.trackedNotifications
                Toast {}
            }
        }
    }
}
