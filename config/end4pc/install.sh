#!/usr/bin/env bash
# Install the user's end-4 overrides adapted for pctrade/end4-pC.
# Requires the end-4 Hyprland base (installed by the end4pc profile) and the
# end4-pC Quickshell config in ~/.config/quickshell/end4-pC.
# Safe to run repeatedly: backs up existing targets.
set -euo pipefail

SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)"
SRC="$SCRIPT_PATH"
[[ -d "$SRC/hypr" && -d "$SRC/illogical-impulse" ]] || {
    echo "Cannot locate end4-pC config payload in $SCRIPT_PATH" >&2
    exit 1
}

TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-end4pc-$TS"
BACKED_UP=0

backup_path() {
    local target="$1" rel="$2"
    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$BK/$(dirname "$rel")"
        cp -a "$target" "$BK/$rel"
        BACKED_UP=1
        echo "backup: $target -> $BK/$rel"
    fi
}

copy_file() {
    local src="$1" dst="$2" rel="$3" mode="${4:-}"
    [ -f "$src" ] || return 0
    backup_path "$dst" "$rel"
    mkdir -p "$(dirname "$dst")"
    install -m "${mode:-644}" "$src" "$dst"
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

echo "=== Installing end4-pC overrides from $SRC ==="

# Stop the live shell first: pC rewrites config.json from memory and would
# clobber the config we are about to install.
pkill -x qs 2>/dev/null || true
pkill -x quickshell 2>/dev/null || true
sleep 1

copy_dir_merge "$SRC/hypr/custom" "$HOME/.config/hypr/custom" "hypr/custom"

if [ -f "$HOME/.config/hypr/hyprland/keybinds.lua" ]; then
    copy_file "$SRC/hypr/hyprland/keybinds.lua" \
        "$HOME/.config/hypr/hyprland/keybinds.lua" "hypr/hyprland/keybinds.lua"
fi

# The settings file is personal; allow a stock pC install without it.
if [ "${END4PC_SKIP_CONFIG:-0}" = "1" ]; then
    echo "skip: user config.json (END4PC_SKIP_CONFIG=1)"
else
    copy_file "$SRC/illogical-impulse/config.json" \
        "$HOME/.config/illogical-impulse/config.json" "illogical-impulse/config.json"
fi

# Lock wrapper: switch to US before PAM so a Russian layout cannot eat the password.
if [ -f "$SRC/hypridle.conf" ]; then
    copy_file "$SRC/hypridle.conf" "$HOME/.config/hypr/hypridle.conf" "hypridle.conf"
    if pgrep -x hypridle >/dev/null 2>&1; then
        pkill -x hypridle 2>/dev/null || true
        sleep 1
        setsid hypridle >/dev/null 2>&1 < /dev/null &
    fi
fi

# pC crash fix for the desktop wallpaper menu (upstream timer/repeater race).
PC_MENU="$HOME/.config/quickshell/end4-pC/modules/ii/desktopMenu/DesktopMenu.qml"
if [ -f "$PC_MENU" ] && [ -f "$SRC/patch-desktopmenu.py" ]; then
    python3 "$SRC/patch-desktopmenu.py" "$PC_MENU" || \
        echo "warn: desktop menu patch skipped" >&2
fi

# Make end4-pC the default Quickshell config (upstream + user override).
vars="$HOME/.config/hypr/hyprland/variables.lua"
if [ -f "$vars" ]; then
    sed -i 's/hl\.env("qsConfig", "[^"]*")/hl.env("qsConfig", "end4-pC")/' "$vars"
fi
mkdir -p "$HOME/.config/hypr/custom"
grep -q 'qsConfig", "end4-pC"' "$HOME/.config/hypr/custom/variables.lua" 2>/dev/null ||
    printf '%s\n' '-- pctrade/end4-pC as the default Quickshell config' \
        'hl.env("qsConfig", "end4-pC")' >> "$HOME/.config/hypr/custom/variables.lua"

# Replace the regular end-4 shell by default. KEEP_II=1 keeps it as a fallback.
if [ -d "$HOME/.config/quickshell/ii" ] && [ "${KEEP_II:-0}" != "1" ]; then
    mkdir -p "$BK/quickshell"
    cp -a "$HOME/.config/quickshell/ii" "$BK/quickshell/ii"
    rm -rf "$HOME/.config/quickshell/ii"
    echo "removed: ~/.config/quickshell/ii (backup: $BK/quickshell/ii)"
fi

chmod +x "$HOME/.config/hypr/custom/scripts/"* 2>/dev/null || true

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; then
    command -v hyprctl >/dev/null 2>&1 && hyprctl reload >/dev/null 2>&1 || true
fi

# Switch the live shell to end4-pC (replaces ii). NO_RESTART=1 skips this.
if command -v qs >/dev/null 2>&1 && [ "${NO_RESTART:-0}" != "1" ]; then
    export ILLOGICAL_IMPULSE_VIRTUAL_ENV="${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-$HOME/.local/state/quickshell/.venv}"
    echo "starting Quickshell as end4-pC..."
    pkill -x qs 2>/dev/null || true
    pkill -x quickshell 2>/dev/null || true
    sleep 1
    setsid qs -c end4-pC >/tmp/qs-end4pc.log 2>&1 < /dev/null &
fi

if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then
    rmdir "$BK" 2>/dev/null || true
fi

echo ""
echo "✓ end4-pC overrides installed."
echo "  Backups: ${BK} (if created)"
echo "  Start it with: qs -c end4-pC"
