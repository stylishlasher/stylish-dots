#!/usr/bin/env bash
# Dotfiles-only installer for MacShell (Quickshell config). No package installs.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d_%H%M%S_%N)_$$"
BK="$HOME/.config-backup-macshell-$TS"
BACKED_UP=0
REG="${XDG_STATE_HOME:-$HOME/.local/state}/stylish-dots/backups.tsv"
reg() { mkdir -p "$(dirname "$REG")"; printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" >> "$REG"; }
bk() { local t="$1" r="$2"; [ -e "$t" ] || [ -L "$t" ] || return 0; mkdir -p "$BK/$(dirname "$r")"; cp -a "$t" "$BK/$r"; reg "$t" "$BK/$r"; BACKED_UP=1; echo "backup: $t -> $BK/$r"; }
cdir() { local s="$1" d="$2" r="$3"; [ -d "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$d"; cp -a "$s/." "$d/"; echo "installed dir: $d"; }
cfile() { local s="$1" d="$2" r="$3" m="${4:-644}"; [ -f "$s" ] || return 0; bk "$d" "$r"; mkdir -p "$(dirname "$d")"; install -m "$m" "$s" "$d"; echo "installed: $d"; }

echo "=== Installing MacShell config from $SRC ==="
cdir "$SRC/MacShell" "$HOME/.config/quickshell/MacShell" "quickshell/MacShell"
cdir "$SRC/MacLock" "$HOME/.config/quickshell/MacLock" "quickshell/MacLock"
cdir "$SRC/hypr-macshell" "$HOME/.config/hypr-macshell" "hypr-macshell"

# Shared terminal/shell dotfiles shipped next to the MacShell payload.
# These are the same fish/kitty/foot configs used by the stylish-dots profile.
TOPDIR="$(cd "$SRC/.." && pwd)"
cdir "$TOPDIR/fish" "$HOME/.config/fish" "fish"
cdir "$TOPDIR/kitty" "$HOME/.config/kitty" "kitty"
cdir "$TOPDIR/foot" "$HOME/.config/foot" "foot"
# optional greeter assets for later --login-screen setup
[ -d "$SRC/MacGreeter" ] && mkdir -p "$HOME/.local/share/macshell/MacGreeter" && cp -a "$SRC/MacGreeter/." "$HOME/.local/share/macshell/MacGreeter/"

# install generic Hyprland preset as example, or apply if requested / missing
HL="$HOME/.config/hypr/hyprland.lua"
PRESET="$SRC/hyprland.lua"
MARK="-- >>> MacShell module (added by install.sh) >>>"
if [ -f "$PRESET" ]; then
  if [ "${MACSHELL_APPLY_HYPR_PRESET:-0}" = "1" ] || [ ! -f "$HL" ]; then
    cfile "$PRESET" "$HL" "hypr/hyprland.lua"
    echo "installed: MacShell Hyprland preset ($HL)"
  else
    cfile "$PRESET" "$HOME/.config/hypr/hyprland.macshell-example.lua" "hypr/hyprland.macshell-example.lua"
    echo "kept existing: $HL (example: hyprland.macshell-example.lua)"
  fi
fi

# integrate hyprland lua module if user kept custom config without MacShell autostart
if [ -f "$HL" ] && ! grep -qF -- "$MARK" "$HL" && ! grep -q "macshell-start" "$HL"; then
  bk "$HL" "hypr/hyprland.lua"
  cat >> "$HL" <<'LUA'

-- >>> MacShell module (added by install.sh) >>>
hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh ~/.config/quickshell/MacLock/enable-sleep-lock.sh")
    hl.exec_cmd("sh ~/.local/bin/macshell-start")
    hl.exec_cmd("$HOME/.local/bin/border-sync")
end)

-- MacShell glass look: stronger blur + translucent inactive windows.
hl.config({ decoration = {
    rounding = 14,
    active_opacity = 1.0,
    inactive_opacity = 0.97,
    shadow = { enabled = true, range = 20, render_power = 3, color = 0xee1a1a1a },
    blur = { enabled = true, size = 8, passes = 2, vibrancy = 0.1696 },
} })

-- Blur the bar's background layer and Spotlight (see MacBar.qml layerrule notes).
hl.layer_rule({ name = "macbarbg", match = { namespace = "macbarbg" }, blur = true, ignore_alpha = 0.05, no_anim = true })
hl.layer_rule({ name = "macspot",  match = { namespace = "macspot" },  blur = true, ignore_alpha = 0.05, no_anim = true })
local qs = "qs -c MacShell ipc call "
hl.bind("SUPER + Z",          hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind("SUPER + V",          hl.dsp.exec_cmd(qs .. "spotlight clipboard"))
hl.bind("SUPER + period",     hl.dsp.exec_cmd(qs .. "spotlight emoji"))
hl.bind("SUPER + Space",      hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind("ALT + TAB",          hl.dsp.exec_cmd(qs .. "switcher next"))
hl.bind("CTRL + ALT + W",     hl.dsp.exec_cmd(qs .. "wallpapers toggle"))
hl.bind("PRINT",              hl.dsp.exec_cmd(qs .. "screenshot region"))
hl.bind("SUPER + L",          hl.dsp.exec_cmd("sh ~/.config/quickshell/MacLock/lock-via-ipc.sh"))
-- <<< MacShell module <<<
LUA
  echo "installed: MacShell Hyprland module in $HL"
fi

# MacShell must be the only Quickshell instance. Disable any other shell
# autostart left by the previous setup (end-4, DSH, etc.).
disable_other_shells() {
  local f rel tmp spec
  for spec in \
    "$HOME/.config/hypr/hyprland/execs.lua:hypr/hyprland/execs.lua" \
    "$HOME/.config/hypr/custom/execs.lua:hypr/custom/execs.lua" \
    "$HOME/.config/hypr/hyprland.lua:hypr/hyprland.lua"; do
    f="${spec%%:*}"; rel="${spec#*:}"
    [ -f "$f" ] || continue
    tmp="$(mktemp)"
    awk '
      /^[[:space:]]*hl\.exec_cmd\("qs -c / && $0 !~ /qs -c MacShell/ {
        match($0, /^[[:space:]]*/)
        indent = substr($0, 1, RLENGTH)
        print indent "-- MacShell: old shell autostart disabled"
        print indent "-- " substr($0, RLENGTH + 1)
        next
      }
      { print }
    ' "$f" > "$tmp"
    if ! cmp -s "$f" "$tmp"; then
      bk "$f" "$rel"
      cat "$tmp" > "$f"
      echo "disabled old shell autostart: $f"
    fi
    rm -f "$tmp"
  done
}
disable_other_shells

# matugen border sync (Hyprland active border follows wallpaper)
cdir "$SRC/matugen" "$HOME/.config/matugen" "matugen"
mkdir -p "$HOME/.local/bin"
cfile "$SRC/bin/border-sync" "$HOME/.local/bin/border-sync" "local/bin/border-sync" "755"
# merge hyprborder template into existing matugen config
if [ -f "$HOME/.config/matugen/config.toml" ] && ! grep -q 'border-colors.txt' "$HOME/.config/matugen/config.toml"; then
  cat >> "$HOME/.config/matugen/config.toml" <<'TOML'

[templates.hyprborder]
input_path = '~/.config/matugen/templates/hyprland-border-colors.txt'
output_path = '~/.config/hypr/border-colors.txt'
post_hook = '$HOME/.local/bin/border-sync'
TOML
  echo "installed: matugen hyprborder template"
fi

# optional user config (settings, pinned dock apps, desktop layout)
USER_CFG="$SRC/user"
if [ -d "$USER_CFG" ]; then
  apply_user_cfg="${MACSHELL_USER_CONFIG:-}"
  if [ -z "$apply_user_cfg" ] && [ -t 0 ] && [ -t 1 ]; then
    read -r -p "Apply bundled MacShell user config (settings/pinned/desktop)? [y/N] " ans || ans=""
    case "$ans" in [yY]|[yY][eE][sS]) apply_user_cfg=1 ;; *) apply_user_cfg=0 ;; esac
  fi
  if [ "$apply_user_cfg" = "1" ]; then
    cfile "$USER_CFG/macbar/settings.json" "$HOME/.config/macbar/settings.json" "macbar/settings.json"
    cfile "$USER_CFG/macdock/settings.json" "$HOME/.config/macdock/settings.json" "macdock/settings.json"
    cfile "$USER_CFG/macdock/pinned.json" "$HOME/.config/macdock/pinned.json" "macdock/pinned.json"
    cfile "$USER_CFG/macshell/desktop.json" "$HOME/.config/macshell/desktop.json" "macshell/desktop.json"
    echo "installed: bundled MacShell user config"
  else
    echo "skipped: bundled MacShell user config (set MACSHELL_USER_CONFIG=1 to apply)"
  fi
fi

chmod +x "$HOME/.config/hypr-macshell/scripts/"* 2>/dev/null || true
chmod +x "$HOME/.config/quickshell/MacLock/"*.sh 2>/dev/null || true
if [ "$BACKED_UP" = 0 ] && [ -d "$BK" ]; then rmdir "$BK" 2>/dev/null || true; fi

echo ""
echo "✓ MacShell config installed (dotfiles-only)."
echo "  Backups: ${BK} (if created)"
echo "  Notes:"
echo "   - Packages NOT installed. MacShell needs Quickshell, Hyprland 0.55+ Lua config, qt6 deps."
echo "   - Start: qs -c MacShell (or macshell-start if installed)."
echo "   - Login screen/greeter is NOT configured by dotfiles-only."
echo "   - Optional user config: MACSHELL_USER_CONFIG=1 or prompt during install."
