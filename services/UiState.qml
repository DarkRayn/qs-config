pragma Singleton
import Quickshell
import QtQuick

// Shared UI state: popup visibility, active plugin popup, and do-not-disturb.
Singleton {
    id: root
    property bool quickOpen: false
    property bool launcherOpen: false
    property bool dnd: false
    property string activePlugin: ""

    function toggleQuick(): void {
        if (!quickOpen) activePlugin = "";
        quickOpen = !quickOpen;
    }

    function togglePlugin(pluginId: string): void {
        if (activePlugin === pluginId) {
            activePlugin = "";
        } else {
            quickOpen = false;
            activePlugin = pluginId;
        }
    }

    function closeAll(): void {
        quickOpen = false;
        activePlugin = "";
    }
}
