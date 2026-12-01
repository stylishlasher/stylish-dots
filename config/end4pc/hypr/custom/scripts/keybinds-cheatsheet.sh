#!/usr/bin/env bash
# Keybind cheatsheet for end4-pC: pC has no quickshell:cheatsheetToggle global.
# Bound by keycode so it works with both US and RU layouts.
set -euo pipefail

rows="$(python3 - <<'PY'
import json
import subprocess

binds = json.loads(subprocess.check_output(["hyprctl", "binds", "-j"], text=True))
mods = [(1, "SHIFT"), (4, "CTRL"), (8, "ALT"), (64, "SUPER")]
rows = set()
for b in binds:
    desc = (b.get("description") or "").strip()
    if not desc:
        continue
    mask = int(b.get("modmask") or 0)
    parts = [name for bit, name in mods if mask & bit]
    key = (b.get("key") or "").strip()
    if not key and b.get("keycode"):
        key = f"code:{b['keycode']}"
    if key == "code:61":
        key = "/"
    combo = "+".join(parts + ([key] if key else []))
    rows.add((desc, combo))

width = max((len(combo) for _, combo in rows), default=0)
for desc, combo in sorted(rows):
    print(f"{combo:<{width}}  {desc}")
PY
)"

[[ -n "$rows" ]] || exit 0

if [[ "${1:-}" == "--print" ]]; then
    printf '%s\n' "$rows"
    exit 0
fi

if command -v fuzzel >/dev/null 2>&1; then
    printf '%s\n' "$rows" | fuzzel --dmenu --prompt='Keybinds  ' --width=80 --lines=32
elif command -v rofi >/dev/null 2>&1; then
    printf '%s\n' "$rows" | rofi -dmenu -p 'Keybinds'
else
    notify-send "Keybinds" "$rows"
fi
