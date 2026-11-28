#!/usr/bin/env bash
# Apply Caelestia user configs from this repo. Dotfiles-only: no package installs.
set -euo pipefail

SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)"
SRC="$SCRIPT_PATH"

TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-caelestia-$TS"
BACKED_UP=0
BACKUP_REGISTRY="${XDG_STATE_HOME:-$HOME/.local/state}/stylish-dots/backups.tsv"

register_backup() {
  local src="$1" bk="$2"
  mkdir -p "$(dirname "$BACKUP_REGISTRY")"
  printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$src" "$bk" >> "$BACKUP_REGISTRY"
}

backup_path() {
  local target="$1" rel="$2"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BK/$(dirname "$rel")"
    cp -a "$target" "$BK/$rel"
    register_backup "$target" "$BK/$rel"
    BACKED_UP=1
    echo "backup: $target -> $BK/$rel"
  fi
}

copy_file() {
  local src="$1" dst="$2" rel="$3" mode="${4:-644}"
  [ -f "$src" ] || return 0
  backup_path "$dst" "$rel"
  mkdir -p "$(dirname "$dst")"
  install -m "$mode" "$src" "$dst"
  echo "installed: $dst"
}

copy_dir_merge() {
  local src="$1" dst="$2" rel="$3"
  [ -d "$src" ] || return 0
  backup_path "$dst" "$rel"
  mkdir -p "$dst"
  cp -a "$src/." "$dst/"
  echo "installed dir: $dst"
}

copy_glob_file() {
  local src="$1" dst_glob="$2" rel="$3" mode="${4:-644}"
  [ -f "$src" ] || return 0
  local dst
  for dst in $dst_glob; do
    [ -e "$dst" ] || continue
    copy_file "$src" "$dst" "$rel" "$mode"
    return 0
  done
  echo "skip: $dst_glob (no matching target; install the app first)"
}

echo "=== Installing Caelestia dots config from $SRC ==="

# Core configs
copy_dir_merge "$SRC/hypr" "$HOME/.config/hypr" "hypr"
copy_dir_merge "$SRC/fish" "$HOME/.config/fish" "fish"
copy_dir_merge "$SRC/foot" "$HOME/.config/foot" "foot"
copy_dir_merge "$SRC/fastfetch" "$HOME/.config/fastfetch" "fastfetch"
copy_dir_merge "$SRC/btop" "$HOME/.config/btop" "btop"
copy_dir_merge "$SRC/micro" "$HOME/.config/micro" "micro"
copy_dir_merge "$SRC/thunar" "$HOME/.config/Thunar" "Thunar"
copy_file "$SRC/starship.toml" "$HOME/.config/starship.toml" "starship.toml"

# Optional/app configs - apply only when target app config dir exists or is harmless
copy_dir_merge "$SRC/uwsm" "$HOME/.config/uwsm" "uwsm"
copy_dir_merge "$SRC/zed" "$HOME/.config/zed" "zed"

# Firefox profile files (glob targets)
copy_glob_file "$SRC/firefox/userChrome.css" "$HOME/.mozilla/firefox/*.default*/chrome/userChrome.css" "firefox/userChrome.css"
copy_glob_file "$SRC/firefox/user.js" "$HOME/.mozilla/firefox/*.default*/user.js" "firefox/user.js"

# VS Code / VSCodium
copy_file "$SRC/vscode/settings.json" "$HOME/.config/Code/User/settings.json" "vscode/settings.json"
copy_file "$SRC/vscode/keybindings.json" "$HOME/.config/Code/User/keybindings.json" "vscode/keybindings.json"
copy_file "$SRC/vscode/flags.conf" "$HOME/.config/code-flags.conf" "vscode/code-flags.conf"
copy_file "$SRC/vscode/settings.json" "$HOME/.config/VSCodium/User/settings.json" "vscodium/settings.json"
copy_file "$SRC/vscode/keybindings.json" "$HOME/.config/VSCodium/User/keybindings.json" "vscodium/keybindings.json"
copy_file "$SRC/vscode/flags.conf" "$HOME/.config/codium-flags.conf" "vscodium/codium-flags.conf"

mkdir -p "$HOME/.config/caelestia"
[ -f "$HOME/.config/caelestia/hypr-vars.lua" ] || printf 'return {}\n' > "$HOME/.config/caelestia/hypr-vars.lua"
[ -f "$HOME/.config/caelestia/hypr-user.lua" ] || : > "$HOME/.config/caelestia/hypr-user.lua"

# Live reload where possible
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; then
  command -v hyprctl >/dev/null 2>&1 && hyprctl reload >/dev/null 2>&1 || true
fi

if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then
  rmdir "$BK" 2>/dev/null || true
fi

echo ""
echo "✓ Caelestia config installed (dotfiles-only)."
echo "  Backups: ${BK} (if created)"
echo "  Notes:"
echo "   - Packages are NOT installed by this script."
echo "   - For full Caelestia install on Arch: caelestia install (or multitool full/software flow)."
