# StylishShell (beta)

Minimal, stylish Quickshell shell scaffold for stylish-dots.

## Features (beta)
- Top bar with launcher/settings/notifications/wallpaper/power actions
- Launcher command runner overlay (IPC: `launcher toggle`)
- Notification center via `NotificationServer`
- Wallpaper + Matugen hooks (`stylishshell-wallpaper`, `stylishshell-matugen`)
- Hyprland Lua preset and Niri snippet
- IPC targets: `launcher`, `settings`, `notifications`, `wallpaper`, `powermenu`, `theme reload`, `shell reload`

## Start
```bash
qs -c StylishShell
# or
~/.local/bin/stylishshell
```

## Matugen
Set wallpaper and regenerate colors:
```bash
~/.local/bin/stylishshell-wallpaper set ~/Pictures/Wallpapers/foo.jpg
```
Colors output: `~/.config/stylishshell/colors.json`

## Notes
- Beta scaffold: intended as a base to grow into full widgets/panels.
- Designed for Hyprland; Niri supported via snippet and Wayland layer shell.
- MangoWC support is best-effort through standard Wayland behavior; compositor-specific integrations may be needed.
