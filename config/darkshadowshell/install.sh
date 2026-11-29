#!/usr/bin/env bash
# Dotfiles-only installer for DarkShadowShell. No package installs, no system services.
# Conservative by default: backs up targets; does not overwrite existing user app configs
# (hyprland.lua, kitty/fish/waybar/rofi/swaync/matugen/btop/fastfetch) unless DARKSHADOWSHELL_FULL=1.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-darkshadowshell-$TS"
BACKED_UP=0
FULL="${DARKSHADOWSHELL_FULL:-0}"
REG="${XDG_STATE_HOME:-$HOME/.local/state}/stylish-dots/backups.tsv"
reg() { mkdir -p "$(dirname "$REG")"; printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" >> "$REG"; }
bk() { local t="$1" r="$2"; [ -e "$t" ] || [ -L "$t" ] || return 0; mkdir -p "$BK/$(dirname "$r")"; cp -a "$t" "$BK/$r"; reg "$t" "$BK/$r"; BACKED_UP=1; echo "backup: $t -> $BK/$r"; }
cdir() { local s="$1" d="$2" r="$3"; [ -d "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$d"; cp -a "$s/." "$d/"; echo "installed dir: $d"; }
cfile() { local s="$1" d="$2" r="$3" m="${4:-644}"; [ -f "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$(dirname "$d")"; install -m "$m" "$s" "$d"; echo "installed: $d"; }

echo "=== Installing DarkShadowShell config from $SRC (FULL=$FULL) ==="

# helper scripts
if [ -d "$SRC/bin" ]; then
  mkdir -p "$HOME/.local/bin"
  for f in "$SRC/bin/"*; do
    [ -f "$f" ] || continue
    cfile "$f" "$HOME/.local/bin/$(basename "$f")" "local/bin/$(basename "$f")" 755
  done
fi

# rice-specific quickshell components
for d in "$SRC"/quickshell/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  cdir "$d" "$HOME/.config/quickshell/$name" "quickshell/$name"
done

# hypr: always install rice lua files; install full hypr config only when FULL=1 or no hyprland.lua
mkdir -p "$HOME/.config/hypr"
HL="$HOME/.config/hypr/hyprland.lua"
has_other_shell=0
if [ -f "$HL" ] && grep -Eq "macshell-start|MacShell module|qs -c MacShell" "$HL"; then
  has_other_shell=1
fi
if [ -d "$SRC/config/hypr" ]; then
  for f in "$SRC/config/hypr/"*; do
    [ -e "$f" ] || continue
    base="$(basename "$f")"
    if [ "$base" = "hyprland.lua" ] || [ "$base" = "hyprland-gui.lua" ] || [ "$base" = "hyprlock.conf" ] || [ "$base" = "hypridle.conf" ]; then
      srcf="$f"
      [ "$base" = "hyprland.lua" ] && [ -f "$SRC/hyprland.lua" ] && srcf="$SRC/hyprland.lua"
      if [ "$FULL" = "1" ] || [ "${DARKSHADOWSHELL_APPLY_HYPR_PRESET:-0}" = "1" ] || [ ! -e "$HOME/.config/hypr/$base" ] || { [ "$base" = "hyprland.lua" ] && [ "$has_other_shell" = "1" ]; }; then
        cfile "$srcf" "$HOME/.config/hypr/$base" "config/hypr/$base"
        [ "$base" = "hyprland.lua" ] && [ "$has_other_shell" = "1" ] && echo "replaced: MacShell Hyprland config with DarkShadowShell preset (backup kept)"
      else
        cfile "$srcf" "$HOME/.config/hypr/$base.darkshadowshell-example" "config/hypr/$base.darkshadowshell-example"
        echo "kept existing: ~/.config/hypr/$base (example: $base.darkshadowshell-example)"
      fi
    else
      if [ -d "$f" ]; then cdir "$f" "$HOME/.config/hypr/$base" "config/hypr/$base"; else cfile "$f" "$HOME/.config/hypr/$base" "config/hypr/$base"; fi
    fi
  done
fi
# lua extras from repo lua/
if [ -d "$SRC/lua" ]; then
  for f in "$SRC/lua/"*.lua; do
    [ -f "$f" ] || continue
    cfile "$f" "$HOME/.config/hypr/$(basename "$f")" "hypr/$(basename "$f")"
  done
fi

# shared app configs: only when FULL=1 or target dir missing.
# matugen is required for DarkShadowShell color sync; refresh its config/templates.
for name in kitty waybar waybar-presets rofi swaync btop fastfetch fish; do
  [ -d "$SRC/config/$name" ] || continue
  if [ "$FULL" = "1" ] || [ ! -d "$HOME/.config/$name" ]; then
    cdir "$SRC/config/$name" "$HOME/.config/$name" "config/$name"
  else
    echo "kept existing: ~/.config/$name (set DARKSHADOWSHELL_FULL=1 to replace)"
  fi
done
if [ -d "$SRC/config/matugen" ]; then
  if [ "$FULL" = "1" ] || [ ! -d "$HOME/.config/matugen" ]; then
    cdir "$SRC/config/matugen" "$HOME/.config/matugen" "config/matugen"
  else
    bk "$HOME/.config/matugen/config.toml" "config/matugen/config.toml"
    mkdir -p "$HOME/.config/matugen/templates"
    cp -a "$SRC/config/matugen/config.toml" "$HOME/.config/matugen/config.toml"
    cp -a "$SRC/config/matugen/templates/." "$HOME/.config/matugen/templates/"
    echo "refreshed: ~/.config/matugen config/templates (DarkShadowShell needs these for color sync)"
  fi
fi

cdir "$SRC/sounds" "$HOME/.local/share/rice/sounds" "local/share/rice/sounds"
cdir "$SRC/assets" "$HOME/.local/share/rice/assets" "local/share/rice/assets"
cdir "$SRC/settings" "$HOME/.local/share/darkshadowshell/settings" "local/share/darkshadowshell/settings"
cdir "$SRC/wallpapers" "$HOME/Pictures/Wallpapers/DarkShadowShell" "Pictures/Wallpapers/DarkShadowShell"

mkdir -p "$HOME/.config/rice" "$HOME/.cache/rice"
[ -f "$HOME/.config/rice/version" ] || echo "stylish-dots" > "$HOME/.config/rice/version"

if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then rmdir "$BK" 2>/dev/null || true; fi

echo ""
echo "✓ DarkShadowShell config installed (dotfiles-only, conservative)."
echo "  Backups: ${BK} (if created)"
echo "  Notes:"
echo "   - Packages NOT installed. Needs Hyprland/niri, Quickshell, waybar/rofi/swaync deps depending on config."
echo "   - Existing user configs for hyprland.lua/kitty/waybar/rofi/swaync/matugen/btop/fastfetch/fish were kept unless missing or DARKSHADOWSHELL_FULL=1."
echo "   - Review ~/.config/hypr/*.darkshadowshell-example and integrate carefully."
