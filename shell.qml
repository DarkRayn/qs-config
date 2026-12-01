import Quickshell
import "modules/bar"
import "modules/desktop"
import "modules/notifications"
import "modules/quicksettings"
import "modules/launcher"
import "modules/plugins"
import "modules/dock"
import "modules/powerdrop"
import "modules/wallpaper"

ShellRoot {
    Bar {}
    Desktop {}
    Notifications {}
    QuickSettings {}
    Launcher {}
    PluginHost {}
    Dock {}
    PowerDrop {}
    WallpaperLayer {}
    WallpaperPicker {}
}
