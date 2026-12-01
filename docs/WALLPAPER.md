# Wallpaper Picker and Dynamic Palette

The wallpaper system adds a wallpaper picker to the Quickshell desktop and
derives the shell's accent and surface colours from the selected image.

It consists of three main pieces:

- `modules/wallpaper/WallpaperPicker.qml` — picker UI, navigation and IPC.
- `modules/wallpaper/WallpaperLayer.qml` — renders the selected wallpaper.
- `theme/Palette.qml` — wallpaper state, colour extraction and persistence.

`theme/Theme.qml` connects the palette to the rest of the shell.

## Requirements

ImageMagick is required for palette extraction. The `imagemagick` package is
included in `deps.txt`; the executable used by the service is `magick`.

Place wallpaper images in:

    ~/Pictures/Wallpapers

Supported extensions:

- PNG
- JPG
- JPEG
- WEBP

The picker scans this directory alphabetically and does not include folders.

## Controls

| Action | Result |
| --- | --- |
| `SUPER + W` | Toggle the wallpaper picker |
| `SUPER + SHIFT + W` | Close the picker |
| Arrow keys | Move the selection |
| Enter | Apply the selected wallpaper |
| Escape twice within 450 ms | Cancel and close |
| Apply button | Apply the selected wallpaper |

The picker footer displays the keyboard controls. Escape intentionally requires
two presses within 450 ms to reduce accidental dismissal while browsing.

## Hyprland keybind setup

The keybinds live in the machine's Hyprland configuration, not in this
repository. Add these to `~/.config/hypr/hyprland.lua`:

    hl.bind("SUPER + W", hl.dsp.exec_cmd("qs ipc --path /home/ray/src/qs-config call wallpaper toggle"))
    hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("qs ipc --path /home/ray/src/qs-config call wallpaper close"))

The absolute path explicitly targets this Quickshell configuration. Change it
if the repository is installed somewhere else.

Reload Hyprland after changing the binds:

    hyprctl reload

Check for configuration errors:

    hyprctl configerrors

The `qs ipc --path` argument is important when more than one Quickshell
configuration or instance may be running. A plain `qs ipc call ...` can address
a different instance.

Useful manual IPC commands:

    qs ipc --path /home/ray/src/qs-config call wallpaper toggle
    qs ipc --path /home/ray/src/qs-config call wallpaper close
    qs ipc --path /home/ray/src/qs-config call wallpaper reset

## Picker implementation

`WallpaperPicker.qml` exposes an IPC handler with the target name `wallpaper`.
It provides `toggle`, `close` and `reset` methods.

The picker uses a `FolderListModel` to watch `~/Pictures/Wallpapers`. It
filters for the supported image extensions, excludes directories, and sorts
the results alphabetically.

The selected item is tracked independently from the committed wallpaper.
Changing the selection starts a short 120 ms timer; when the selection settles,
the palette service previews that image. This avoids starting unnecessary
palette work for every rapid key press.

The UI includes:

- A thumbnail grid.
- A larger image preview.
- Current selection and image count.
- A no-images message with the expected directory.
- Apply and cancel controls.

Clicking a thumbnail selects it; double-clicking applies it. The Apply button
uses a local mouse area rather than a full-window input-catching overlay.

### Preview, apply and cancel

Previewing changes the visible wallpaper and palette temporarily. It does not
write the selected path as the saved choice.

- `preview(path)` changes the active path and applies a cached palette or
  requests analysis.
- `commit(path)` makes the path the saved choice.
- `cancelPreview()` restores the last committed wallpaper and palette.
- `reset()` clears the saved choice and restores the stock palette.

Closing the picker cancels an uncommitted preview. Applying commits the current
selection and closes the picker. Reset returns to Hyprland's own wallpaper;
the Quickshell wallpaper layer becomes hidden when its path is empty.

## Wallpaper rendering

`WallpaperLayer.qml` creates a background window for every connected screen
using `Variants` and `Quickshell.screens`.

Each window:

- Uses `WlrLayer.Background`.
- Uses `ExclusionMode.Ignore`.
- Has the `qs-wallpaper` namespace.
- Is visible only while a custom wallpaper path is set.
- Uses `PreserveAspectCrop` to fill the screen.

When changing wallpapers, the previous image remains visible underneath the
new image. The new image fades in over 300 ms after it loads. Images are loaded
asynchronously with caching disabled, and the requested source size is based
on the screen dimensions.

The desktop widget windows use `WlrLayer.Bottom`, rather than
`WlrLayer.Background`, so they remain above the wallpaper layer.

## Dynamic palette service

`theme/Palette.qml` is a QML singleton. It owns the active wallpaper path,
committed path, extracted colours, cache, analysis process and saved state.

### Colour extraction

The service invokes ImageMagick on the first frame of the selected image:

    magick "$1[0]" -resize 64x64! -type TrueColor -depth 8 txt:-

The image is reduced to a 64-by-64 sample before analysis.

The palette builder:

1. Parses the RGB pixel values from ImageMagick's text output.
2. Converts sampled colours to HSV.
3. Groups saturated, sufficiently bright colours into 12 hue buckets.
4. Weights bucket contributions using saturation squared multiplied by value.
5. Selects up to four distinct hues, keeping selected hues at least 30 degrees
   apart.
6. Converts the selected hues into four accent colours.
7. Derives dark background and panel colours from the image's darker pixels.

If an image contains fewer than four distinct hues, the service synthesizes
nearby accent hues to fill the palette. If no usable saturated colours are
found, it uses the stock palette.

The resulting values are:

- `accent1` through `accent4`
- `bg`
- `panel`

### Theme integration

`theme/Theme.qml` reads the four accents and two surface colours from
`ThemeModule.Palette`.

The glass, panel-glass and popup-glass colours are calculated from the
wallpaper-derived surfaces. Border and dim colours are tinted using the
derived periwinkle accent.

Status colours, text colours, fonts, sizing and geometry remain fixed.

Palette transitions use 450 ms colour animations. Animation is enabled
1.5 seconds after startup so that restoring the saved palette does not cause
an unwanted transition during shell initialization.

### Analysis queue and cache

Only one ImageMagick process runs at a time.

The service caches extracted palettes by image path. If another image is
requested while analysis is running, its path is stored in `queued`. When the
current process finishes, the queued request is processed.

The service applies an extracted palette only when the analyzed path is still
the active wallpaper. If it is the committed path, the saved state is updated.

### Persistence

The saved state is stored at:

    ~/.local/state/qs-config/wallpaper.json

It contains the committed wallpaper path and its palette, when available.

The directory is created automatically when saving. On startup, `FileView`
loads the state and restores the committed wallpaper and palette. If the saved
palette is missing, the service requests a fresh analysis.

The in-memory palette cache is not a separate persistent database; the saved
JSON stores the committed wallpaper's palette.

## Troubleshooting and fixes

### Theme singleton not found

An early integration produced a `ReferenceError` because the picker could not
resolve the `Theme` singleton by its unqualified name.

The picker and wallpaper layer now import the theme directory with an explicit
alias:

    import "../../theme" as ShellTheme

References use `ShellTheme.Theme` and `ShellTheme.Palette`. The theme singleton
itself imports its directory as `ThemeModule` and reads
`ThemeModule.Palette`.

`theme/qmldir` declares both singletons:

    singleton Theme 1.0 Theme.qml
    singleton Palette 1.0 Palette.qml

### IPC command reaches the wrong Quickshell instance

A plain command such as:

    qs ipc call wallpaper toggle

does not necessarily target this project when multiple Quickshell instances
are present.

The working commands specify the project path:

    qs ipc --path /home/ray/src/qs-config call wallpaper toggle

The Hyprland binds use the same explicit target.

### Keyboard focus and accidental input capture

The picker window uses `WlrKeyboardFocus.OnDemand` while open and
`WlrKeyboardFocus.None` while closed.

Keyboard handling is confined to the picker `FocusScope`, which requests
active focus when the picker opens. The design avoids a full-screen
mouse/input-catching overlay. Mouse areas are local to interactive controls.

This keeps the picker interactive without unnecessarily intercepting input
across the desktop.

### Hyprland bind verification

A grep against `hyprctl binds` may not show the original keybind text in the
expected format. Inspect the runtime key and modifier fields instead.

For this setup, the `W` bind appeared with:

- `modmask: 64` for SUPER.
- `modmask: 65` for SUPER+SHIFT.

Both used the `HL.Dispatcher(exec_cmd)` dispatcher. Also check:

    hyprctl configerrors

### ImageMagick unavailable

If palette extraction does not work, check that ImageMagick is installed and
that `magick` is available:

    command -v magick

Install the repository dependencies again if needed.

### No wallpapers appear

Check that files are in `~/Pictures/Wallpapers` and use one of the supported
extensions. The picker does not scan subdirectories.

## Verification checklist

After changing the wallpaper implementation:

- [ ] `git diff --check` reports no whitespace errors.
- [ ] Quickshell starts without wallpaper-related QML errors.
- [ ] The picker opens with `SUPER + W`.
- [ ] Arrow keys change the selected image.
- [ ] The wallpaper and palette preview update.
- [ ] Enter and Apply commit the selection.
- [ ] Escape twice cancels the preview and closes the picker.
- [ ] `SUPER + SHIFT + W` closes the picker.
- [ ] Reset restores the Hyprland wallpaper and stock palette.
- [ ] The committed wallpaper is restored after restarting Quickshell.
