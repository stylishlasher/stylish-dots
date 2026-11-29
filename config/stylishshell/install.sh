#!/usr/bin/env bash
# Dotfiles-only installer for StylishShell. No package installs.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-stylishshell-$TS"
BACKED_UP=0
REG="${XDG_STATE_HOME:-$HOME/.local/state}/stylish-dots/backups.tsv"
reg() { mkdir -p "$(dirname "$REG")"; printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" >> "$REG"; }
bk() { local t="$1" r="$2"; [ -e "$t" ] || [ -L "$t" ] || return 0; mkdir -p "$BK/$(dirname "$r")"; cp -a "$t" "$BK/$r"; reg "$t" "$BK/$r"; BACKED_UP=1; echo "backup: $t -> $BK/$r"; }
cdir() { local s="$1" d="$2" r="$3"; [ -d "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$(d="$d"; dirname "$d")"; mkdir -p "$d"; cp -a "$s/." "$d/"; echo "installed dir: $d"; }
cfile() { local s="$1" d="$2" r="$3" m="${4:-644}"; [ -f "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$(dirname "$d")"; install -m "$m" "$s" "$d"; echo "installed: $d"; }

echo "=== Installing StylishShell from $SRC ==="
cdir "$SRC/quickshell/StylishShell" "$HOME/.config/quickshell/StylishShell" "quickshell/StylishShell"
mkdir -p "$HOME/.config/matugen/templates"
cfile "$SRC/matugen/templates/stylishshell-colors.json" "$HOME/.config/matugen/templates/stylishshell-colors.json" "matugen/templates/stylishshell-colors.json"
cfile "$SRC/matugen/templates/stylishshell-hypr.conf" "$HOME/.config/matugen/templates/stylishshell-hypr.conf" "matugen/templates/stylishshell-hypr.conf"
cfile "$SRC/matugen/templates/stylishshell-hypr-colors.lua" "$HOME/.config/matugen/templates/stylishshell-hypr-colors.lua" "matugen/templates/stylishshell-hypr-colors.lua"
if [ -f "$HOME/.config/matugen/config.toml" ]; then
  if ! grep -q 'stylishshell-colors.json' "$HOME/.config/matugen/config.toml"; then
    bk "$HOME/.config/matugen/config.toml" "matugen/config.toml"
    cat >> "$HOME/.config/matugen/config.toml" <<'TOML'

[templates.stylishshell]
input_path = '~/.config/matugen/templates/stylishshell-colors.json'
output_path = '~/.config/stylishshell/colors.json'
post_hook = 'qs -c StylishShell ipc call theme reload >/dev/null 2>&1 || $HOME/.local/bin/border-sync >/dev/null 2>&1 || true'

[templates.stylishshell_hypr]
input_path = '~/.config/matugen/templates/stylishshell-hypr.conf'
output_path = '~/.config/hypr/stylishshell-colors.conf'

[templates.stylishshell_hypr_lua]
input_path = '~/.config/matugen/templates/stylishshell-hypr-colors.lua'
output_path = '~/.config/hypr/stylishshell-colors.lua'
TOML
    echo "merged: StylishShell matugen templates into existing config"
  fi
else
  cfile "$SRC/matugen/config.toml" "$HOME/.config/matugen/config.toml" "matugen/config.toml"
fi
cdir "$SRC/scripts" "$HOME/.local/share/stylishshell/scripts" "local/share/stylishshell/scripts"
cdir "$SRC/wallpapers" "$HOME/Pictures/Wallpapers/StylishShell" "Pictures/Wallpapers/StylishShell"
cdir "$SRC/wallpapers" "$HOME/.local/share/stylishshell/wallpapers" "local/share/stylishshell/wallpapers"

mkdir -p "$HOME/.local/bin" "$HOME/.config/stylishshell" "$HOME/.cache/stylishshell"
cfile "$SRC/scripts/stylishshell" "$HOME/.local/bin/stylishshell" "local/bin/stylishshell" 755
cfile "$SRC/scripts/stylishshell-wallpaper" "$HOME/.local/bin/stylishshell-wallpaper" "local/bin/stylishshell-wallpaper" 755
cfile "$SRC/scripts/stylishshell-matugen" "$HOME/.local/bin/stylishshell-matugen" "local/bin/stylishshell-matugen" 755
cfile "$SRC/scripts/border-sync" "$HOME/.local/bin/border-sync" "local/bin/border-sync" 755

# default config
if [ ! -f "$HOME/.config/stylishshell/config.json" ]; then
  cfile "$SRC/config.default.json" "$HOME/.config/stylishshell/config.json" "config/stylishshell/config.json"
fi

# Hyprland preset/example
HL="$HOME/.config/hypr/hyprland.lua"
PRESET="$SRC/hypr/stylishshell.hyprland.lua"
if [ -f "$PRESET" ]; then
  if [ "${STYLISHSHELL_APPLY_HYPR_PRESET:-0}" = "1" ] || [ ! -f "$HL" ]; then
    cfile "$PRESET" "$HL" "hypr/hyprland.lua"
    echo "installed: StylishShell Hyprland preset ($HL)"
  else
    cfile "$PRESET" "$HOME/.config/hypr/hyprland.stylishshell-example.lua" "hypr/hyprland.stylishshell-example.lua"
    echo "kept existing: $HL (example: hyprland.stylishshell-example.lua)"
  fi
fi

# Niri snippet
cfile "$SRC/niri/stylishshell.kdl" "$HOME/.config/niri/stylishshell.kdl" "niri/stylishshell.kdl"

if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then rmdir "$BK" 2>/dev/null || true; fi
echo "✓ StylishShell installed. Start with: qs -c StylishShell (or stylishshell). Config: ~/.config/stylishshell/config.json"
