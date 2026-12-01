# qs-config

Quickshell setup for Hyprland on Arch/CachyOS. Cyan, magenta and violet
cyberpunk theme: bar, desktop widgets, notifications, quick settings, launcher,
dock, power menu, plugin system (local Ollama HUD), plus matching kitty,
fastfetch, cava and hyprlock configs.

## Install

    git clone git@github.com:DarkRayn/qs-config.git ~/src/qs-config
    cd ~/src/qs-config
    ./install.sh

This installs packages from `deps.txt`, links the config into
`~/.config/quickshell/default`, links the terminal and lockscreen configs, and
links `bin/qs-shot` into `~/.local/bin`. Anything it replaces is backed up as
`*.bak-<timestamp>`. Re-running is safe.

`./install.sh --no-terminal` skips the kitty/fastfetch/cava/hyprlock links.

## Update

    ./update.sh

Pulls, re-checks dependencies and links, and restarts the shell. Quickshell
hot-reloads on save, so edits show up immediately without a restart.

## Layout

    shell.qml            entry point, lists the modules
    theme/Theme.qml      every color, font and size; restyle here
    services/            data singletons (audio, network, weather, cava, ...)
    components/          reusable widgets (Panel, SegMeter, Sparkline, ...)
    modules/             bar, desktop widgets, launcher, dock, popups
    plugins/             plugin folders (manifest.json + QML); see new-plugin.fish
    config/              kitty, fastfetch, cava, hyprlock, dock pins
    bin/qs-shot          screenshot helper

## Keybinds

Add to `~/.config/hypr/hyprland.lua`:

    hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
    hl.bind("Print", hl.dsp.exec_cmd("qs-shot"))
    hl.bind("SHIFT + Print", hl.dsp.exec_cmd("qs-shot full"))

Other IPC calls: `qs ipc call quick toggle`, `qs ipc call powerdrop toggle`,
`qs ipc call power toggle` (full-screen menu), `qs ipc call osd brightness`,
`qs ipc call plugins toggle <id>`.

## Notifications

The shell is the notification daemon. Disable mako, dunst or swaync, or the
D-Bus name is taken.

## Settings you will probably touch

- Weather location and units: top of `services/Weather.qml`
- Pinned dock apps: `config/dock.json` (desktop file ids)
- Palette: `theme/Theme.qml`

## Troubleshooting

- **"Quickshell was built against Qt ..." warning**: the package needs a
  rebuild against the current Qt. If you use the source build:
  `cd ~/src/quickshell-git && rm -rf src pkg && makepkg -sfi`. Do not use
  `yay -S quickshell-git`, which resolves to a fork.
- **Errors at startup**: `qs log` shows them with file and line.
- **Pixel font missing**: the theme asks for Silkscreen; without it Qt falls
  back to a normal font.

## AUR packages

Not installed by install.sh. Install them with:

    yay -S --needed $(cat deps-aur.txt)
