#!/usr/bin/env bash
# Installs qs-config: dependencies, config symlink, Hyprland autostart.
# Safe to re-run.
#   ./install.sh                 full install
#   ./install.sh --no-autostart  skip editing hyprland.conf
#   ./install.sh --no-terminal   skip kitty/fastfetch/cava configs
#   ./install.sh --deps-only     only check/install packages
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET="$CFG/quickshell/default"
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
      warn "Quickshell was built against a different Qt version. Rebuild it, e.g.: yay -S quickshell-git --rebuild"
    fi
  else
    warn "Quickshell (qs) not found. Install quickshell or quickshell-git."
  fi
}

link_config() {
  mkdir -p "$(dirname "$TARGET")"
  if [[ -L "$TARGET" && "$(readlink -f "$TARGET")" == "$REPO" ]]; then
    say "Config already linked"
    return
  fi
  if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    local bak="$TARGET.bak-$(date +%Y%m%d-%H%M%S)"
    mv "$TARGET" "$bak"
    say "Backed up existing config to $bak"
  fi
  ln -s "$REPO" "$TARGET"
  say "Linked $TARGET -> $REPO"
}

add_autostart() {
  if [[ ! -f "$HYPR_CONF" ]]; then
    warn "No $HYPR_CONF found. Add 'exec-once = qs' to your Hyprland config yourself."
    return
  fi
  if grep -Eq '^[[:space:]]*exec-once[[:space:]]*=.*\bqs\b' "$HYPR_CONF"; then
    say "Autostart already set"
  else
    printf '\n# qs-config\nexec-once = qs\n' >> "$HYPR_CONF"
    say "Added 'exec-once = qs' to $HYPR_CONF"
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
  link_file "$REPO/config/fastfetch/config.jsonc" "$CFG/fastfetch/config.jsonc"
  link_file "$REPO/config/fastfetch/arch-gradient.txt" "$CFG/fastfetch/arch-gradient.txt"
  link_file "$REPO/config/fastfetch/compact.jsonc" "$CFG/fastfetch/compact.jsonc"
  link_file "$REPO/config/fastfetch/small.jsonc" "$CFG/fastfetch/small.jsonc"
  link_file "$REPO/config/fastfetch/arch-small.txt" "$CFG/fastfetch/arch-small.txt"
  link_file "$REPO/config/fish/functions/qsfetch.fish" "$CFG/fish/functions/qsfetch.fish"
  link_file "$REPO/config/cava-terminal.conf" "$CFG/cava/config"
}

DO_LINK=1; DO_AUTOSTART=1; DO_TERM=1
for a in "$@"; do
  case "$a" in
    --deps-only) DO_LINK=0; DO_AUTOSTART=0; DO_TERM=0 ;;
    --no-terminal) DO_TERM=0 ;;
    --no-autostart) DO_AUTOSTART=0 ;;
    *) warn "Unknown option: $a"; exit 1 ;;
  esac
done

install_deps
((DO_LINK)) && link_config
((DO_TERM)) && link_terminal
((DO_AUTOSTART)) && add_autostart
say "Done. Start it with: qs"
