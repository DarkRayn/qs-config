# qs-config

Quickshell setup for Hyprland. Cyan/magenta cyberpunk theme.

    ./install.sh    # deps, symlink to ~/.config/quickshell/default, autostart
    ./update.sh     # git pull, re-check deps, restart

Restyle everything from `theme/Theme.qml`. Quickshell hot-reloads on save.

Layout: `shell.qml` entry, `theme/` palette, `services/` data singletons,
`components/` reusable widgets, `modules/` the bar and later panels.

## Keybinds

Add to your Hyprland config to toggle quick settings from the keyboard:

    bind = SUPER, S, exec, qs ipc call quick toggle

## Notifications

The shell runs its own notification daemon. Stop and disable mako, dunst or
swaync, or the shell cannot claim the D-Bus name.
