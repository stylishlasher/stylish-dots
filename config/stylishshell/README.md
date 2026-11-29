# StylishShell

Polished, configurable Quickshell desktop shell for stylish-dots.

## Features
- **Bar**: workspaces, active window/media, tray, network/volume/battery, clock, quick actions
- **Launcher**: app search with icons, keyboard navigation, command fallback
- **Dashboard**: Wi-Fi/Bluetooth/Night Light/DND toggles, volume/brightness sliders, media controls, date card
- **Notifications**: notification server, toast popups, notification center with dismiss/actions
- **OSD**: volume/brightness overlay
- **Wallpaper + Matugen**: wallpaper picker, Matugen color generation, Hyprland border sync
- **Power menu**: lock/suspend/logout/reboot/shutdown
- **Settings**: appearance/modules/wallpaper/about overview

## Start
```bash
qs -c StylishShell
# or
~/.local/bin/stylishshell
```

## IPC
```bash
qs -c StylishShell ipc call launcher toggle
qs -c StylishShell ipc call dashboard toggle
qs -c StylishShell ipc call notifications toggle
qs -c StylishShell ipc call settings toggle
qs -c StylishShell ipc call wallpaper toggle
qs -c StylishShell ipc call powermenu toggle
qs -c StylishShell ipc call theme reload
```

## Wallpaper / Matugen
```bash
~/.local/bin/stylishshell-wallpaper set ~/Pictures/Wallpapers/foo.jpg
```
Colors output: `~/.config/stylishshell/colors.json`

## Notes
- Designed for Hyprland; Niri supported via snippet; MangoWC best-effort through Wayland layer shell.
- Config: `~/.config/stylishshell/config.json`
- Hyprland preset: `config/stylishshell/hypr/stylishshell.hyprland.lua` (installed as example or preset by installer/profile flow).
