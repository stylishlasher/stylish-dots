#!/usr/bin/env bash
# Lock wrapper: force the first (US) layout before the PAM prompt.
# pC's lock screen uses the compositor layout, so a Russian layout would
# turn a Latin password into Cyrillic and PAM would reject it.
set -u

K="$(hyprctl devices -j 2>/dev/null | jq -r '.keyboards[] | select(.main == true) | .name' | head -1)"
if [ -n "$K" ] && [ "$K" != "null" ]; then
    hyprctl switchxkblayout "$K" 0 >/dev/null 2>&1 || true
fi

# Prefer the running pC shell; fall back to the generic global then hyprlock.
if qs -c end4-pC ipc call lock activate >/dev/null 2>&1; then
    exit 0
fi
if pgrep -x qs >/dev/null 2>&1 || pgrep -x quickshell >/dev/null 2>&1; then
    hyprctl dispatch 'hl.dsp.global("quickshell:lock")' >/dev/null 2>&1 && exit 0
fi
pidof hyprlock >/dev/null 2>&1 || exec hyprlock
