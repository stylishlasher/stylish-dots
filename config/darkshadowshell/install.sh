#!/usr/bin/env bash
# Dotfiles-only installer for DarkShadowShell. No package installs, no system services.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-darkshadowshell-$TS"
BACKED_UP=0
REG="${XDG_STATE_HOME:-$HOME/.local/state}/stylish-dots/backups.tsv"
reg() { mkdir -p "$(dirname "$REG")"; printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" >> "$REG"; }
bk() { local t="$1" r="$2"; [ -e "$t" ] || [ -L "$t" ] || return 0; mkdir -p "$BK/$(dirname "$r")"; cp -a "$t" "$BK/$r"; reg "$t" "$BK/$r"; BACKED_UP=1; echo "backup: $t -> $BK/$r"; }
cdir() { local s="$1" d="$2" r="$3"; [ -d "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$d"; cp -a "$s/." "$d/"; echo "installed dir: $d"; }
cfile() { local s="$1" d="$2" r="$3" m="${4:-644}"; [ -f "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$(dirname "$d")"; install -m "$m" "$s" "$d"; echo "installed: $d"; }

echo "=== Installing DarkShadowShell config from $SRC ==="

# helper scripts
if [ -d "$SRC/bin" ]; then
  mkdir -p "$HOME/.local/bin"
  for f in "$SRC/bin/"*; do
    [ -f "$f" ] || continue
    cfile "$f" "$HOME/.local/bin/$(basename "$f")" "local/bin/$(basename "$f")" 755
  done
fi

# configs
for d in "$SRC"/config/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  cdir "$d" "$HOME/.config/$name" "config/$name"
done

# quickshell components
for d in "$SRC"/quickshell/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  cdir "$d" "$HOME/.config/quickshell/$name" "quickshell/$name"
done

# lua files: copy individually, do not replace whole ~/.config/hypr
if [ -d "$SRC/lua" ]; then
  mkdir -p "$HOME/.config/hypr"
  for f in "$SRC/lua/"*.lua; do
    [ -f "$f" ] || continue
    cfile "$f" "$HOME/.config/hypr/$(basename "$f")" "hypr/$(basename "$f")"
  done
fi

cdir "$SRC/sounds" "$HOME/.local/share/rice/sounds" "local/share/rice/sounds"
cdir "$SRC/assets" "$HOME/.local/share/rice/assets" "local/share/rice/assets"
cdir "$SRC/settings" "$HOME/.local/share/darkshadowshell/settings" "local/share/darkshadowshell/settings"
cdir "$SRC/wallpapers" "$HOME/Pictures/Wallpapers/DarkShadowShell" "Pictures/Wallpapers/DarkShadowShell"

mkdir -p "$HOME/.config/rice" "$HOME/.cache/rice"
[ -f "$HOME/.config/rice/version" ] || echo "stylish-dots" > "$HOME/.config/rice/version"

if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then rmdir "$BK" 2>/dev/null || true; fi

echo ""
echo "✓ DarkShadowShell config installed (dotfiles-only)."
echo "  Backups: ${BK} (if created)"
echo "  Notes:"
echo "   - Packages NOT installed. Needs Hyprland/niri, Quickshell, waybar/rofi/swaync deps depending on config."
echo "   - This installs scripts/configs; review ~/.config/hypr/hyprland.lua and rice-* files before login."
