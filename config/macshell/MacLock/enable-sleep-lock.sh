#!/usr/bin/env bash
# Make MacLock the single Hypridle lock screen (idle, lid, suspend).
set -eu

cfg_home="${XDG_CONFIG_HOME:-$HOME/.config}"
hypr_dir="$cfg_home/hypr"
config="$hypr_dir/hypridle.conf"
lock_cmd="sh $cfg_home/quickshell/MacLock/lock-via-ipc.sh"
mkdir -p "$hypr_dir"

python3 - "$config" "$lock_cmd" <<'PY'
import os
import re
import sys
import tempfile


def set_key(lines, start, end, key, value):
    pattern = re.compile(rf"^(\s*{key}\s*=\s*)(.*?)(\s+#.*)?$")
    for i in range(start + 1, end):
        match = pattern.match(lines[i])
        if match:
            lines[i] = f"{match.group(1)}{value}{match.group(3) or ''}"
            return end
    lines.insert(end, f"    {key} = {value}")
    return end + 1


path, lock_cmd = sys.argv[1:]
try:
    original = open(path, encoding="utf-8").read()
except FileNotFoundError:
    original = ""

lines = original.splitlines()
start = end = None
depth = 0
for i, line in enumerate(lines):
    if start is None and re.match(r"^\s*general\s*\{\s*(?:#.*)?$", line):
        start = i
        depth = 1
        continue
    if start is not None:
        code = line.split("#", 1)[0]
        depth += code.count("{") - code.count("}")
        if depth <= 0:
            end = i
            break

if start is None:
    if lines and lines[-1].strip():
        lines.append("")
    lines.extend([
        "general {",
        f"    lock_cmd = {lock_cmd}",
        f"    before_sleep_cmd = {lock_cmd}",
        "}",
    ])
else:
    if end is None:
        lines.append("}")
        end = len(lines) - 1
    end = set_key(lines, start, end, "lock_cmd", lock_cmd)
    set_key(lines, start, end, "before_sleep_cmd", lock_cmd)

changed = "\n".join(lines).rstrip() + "\n"
if changed != original:
    backup = path + ".macshell-backup"
    if os.path.exists(path) and not os.path.exists(backup):
        with open(backup, "w", encoding="utf-8") as f:
            f.write(original)
    fd, tmp = tempfile.mkstemp(prefix=".hypridle.", dir=os.path.dirname(path), text=True)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(changed)
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
PY

if [ "${MACSHELL_NO_RESTART:-0}" = "1" ]; then
    exit 0
fi
if command -v hypridle >/dev/null 2>&1; then
    pkill -x hypridle 2>/dev/null || true
    (hypridle >/dev/null 2>&1 &)
fi
