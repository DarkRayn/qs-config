import Quickshell
import "modules/bar"
import "modules/desktop"
import "modules/notifications"
import "modules/quicksettings"
import "modules/plugins"

ShellRoot {
    Bar {}
    Desktop {}
    Notifications {}
    QuickSettings {}
    PluginHost {}
}
