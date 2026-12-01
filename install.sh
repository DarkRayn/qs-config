#!/usr/bin/env bash
# Installs qs-config: dependencies, config symlinks, helper script.
# Safe to re-run; anything it replaces is backed up with a timestamp.
#   ./install.sh                 everything
#   ./install.sh --no-terminal   skip kitty / fastfetch / cava / lockscreen links
#   ./install.sh --no-autostart  skip the Hyprland autostart check
#   ./install.sh --deps-only     only check/install packages
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET="$CFG/quickshell/default"
HYPR_LUA="$CFG/hypr/hyprland.lua"
HYPR_CONF="$CFG/hypr/hyprland.conf"

say()  { printf '\033[36m::\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!!\033[0m %s\n' "$*" >&2; }

install_deps() {
  if ! command -v pacman >/dev/null; then
    warn "pacman not found; install the packages in deps.txt manually"
    return 0
  fi
  local want=() missing=() line p
  while IFS= read -r line; do
    line="${line%%#*}"
    line="${line//[[:space:]]/}"
    [[ -n "$line" ]] && want+=("$line")
  done < "$REPO/deps.txt"
  for p in "${want[@]}"; do
    pacman -Qq "$p" &>/dev/null || missing+=("$p")
  done
  if ((${#missing[@]})); then
    say "Installing: ${missing[*]}"
    sudo pacman -S --needed "${missing[@]}"
  else
    say "All dependencies present"
  fi
  if command -v qs >/dev/null; then
    if qs -c __qt_check__ 2>&1 | grep -q "built against Qt"; then
      warn "Quickshell was built against a different Qt version. Rebuild it:"
      warn "  cd ~/src/quickshell-git && makepkg -si   (don't use 'yay -S quickshell-git': it picks a fork)"
    fi
  else
    warn "Quickshell (qs) not found. Install quickshell, or build quickshell-git from the AUR."
  fi
}

link_file() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
    say "Already linked: $dst"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    local bak="$dst.bak-$(date +%Y%m%d-%H%M%S)"
    mv "$dst" "$bak"
    say "Backed up $dst to $bak"
  fi
  ln -s "$src" "$dst"
  say "Linked $dst"
}

link_shell() {
  link_file "$REPO" "$TARGET"
  link_file "$REPO/bin/qs-shot" "$HOME/.local/bin/qs-shot"
}

link_terminal() {
  link_file "$REPO/config/kitty/qs-theme.conf" "$CFG/kitty/qs-theme.conf"
  local kc="$CFG/kitty/kitty.conf"
  if [[ ! -f "$kc" ]]; then
    printf '# qs-config\ninclude qs-theme.conf\n' > "$kc"
    say "Created $kc"
  elif ! grep -q 'qs-theme.conf' "$kc"; then
    printf '\n# qs-config\ninclude qs-theme.conf\n' >> "$kc"
    say "Added include to $kc"
  fi
  link_file "$REPO/config/fastfetch/config.jsonc"      "$CFG/fastfetch/config.jsonc"
  link_file "$REPO/config/fastfetch/compact.jsonc"     "$CFG/fastfetch/compact.jsonc"
  link_file "$REPO/config/fastfetch/small.jsonc"       "$CFG/fastfetch/small.jsonc"
  link_file "$REPO/config/fastfetch/arch-gradient.txt" "$CFG/fastfetch/arch-gradient.txt"
  link_file "$REPO/config/fastfetch/arch-small.txt"    "$CFG/fastfetch/arch-small.txt"
  link_file "$REPO/config/fish/functions/qsfetch.fish" "$CFG/fish/functions/qsfetch.fish"
  link_file "$REPO/config/cava-terminal.conf"          "$CFG/cava/config"
  link_file "$REPO/config/hyprlock/hyprlock.conf"      "$CFG/hypr/hyprlock.conf"
  link_file "$REPO/config/hypridle/hypridle.conf"      "$CFG/hypr/hypridle.conf"
}

# Hyprland 0.57+ uses a Lua config. Editing it automatically is risky, so this
# only checks and tells you what to add.
check_hyprland() {
  if [[ -f "$HYPR_LUA" ]]; then
    if grep -Eq 'exec_cmd\(\s*"(uwsm app -- )?(qs|quickshell)\b' "$HYPR_LUA"; then
      say "Hyprland autostarts qs"
    else
      warn "No qs autostart found in $HYPR_LUA. Add this where your other startup commands are:"
      warn '    hl.exec_cmd("qs")'
    fi
    grep -q 'exec_cmd("hypridle")' "$HYPR_LUA" ||
      warn 'Add hl.exec_cmd("hypridle") next to the qs line for auto-lock'
    grep -q 'ipc call launcher toggle' "$HYPR_LUA" ||
      warn 'Optional launcher bind:   hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs ipc call launcher toggle"))'
    grep -q 'qs-shot' "$HYPR_LUA" ||
      warn 'Optional screenshot binds: see "Keybinds" in README.md'
  elif [[ -f "$HYPR_CONF" ]]; then
    if grep -Eq '^[[:space:]]*exec-once[[:space:]]*=.*\bqs\b' "$HYPR_CONF"; then
      say "Hyprland autostarts qs"
    else
      printf '\n# qs-config\nexec-once = qs\n' >> "$HYPR_CONF"
      say "Added 'exec-once = qs' to $HYPR_CONF"
    fi
  else
    warn "No Hyprland config found under $CFG/hypr"
  fi
}

DO_LINK=1; DO_TERM=1; DO_AUTOSTART=1
for a in "$@"; do
  case "$a" in
    --deps-only)    DO_LINK=0; DO_TERM=0; DO_AUTOSTART=0 ;;
    --no-terminal)  DO_TERM=0 ;;
    --no-autostart) DO_AUTOSTART=0 ;;
    -h|--help)      sed -n '2,8p' "$0"; exit 0 ;;
    *) warn "Unknown option: $a"; exit 1 ;;
  esac
done

install_deps
if ((DO_LINK)); then link_shell; fi
if ((DO_TERM)); then link_terminal; fi
if ((DO_AUTOSTART)); then check_hyprland; fi
say "Done. Start it with: qs"
