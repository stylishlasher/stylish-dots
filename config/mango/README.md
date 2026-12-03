# MangoWC dotfiles (v2, no Quickshell)

Ветка `mango-v2`: те же «старые добрые» Waybar/fuzzel/mako/foot дотсы, без
Quickshell. Улучшения собраны здесь, `main` не тронут.

## Что внутри

- `config.conf` — MangoWC (тайлинг, бинды, блюр, анимации, hotarea).
- `settings.env` — пользовательские настройки (обои, док, ночной свет).
- `scripts/` — `launch`, `bar-menu`, `power-menu`, `lock`, `wallpaper`,
  `clipboard`, `dock`, `screenshot`, `cheatsheet`.
- `../waybar/`, `../foot/`, `../fuzzel/`, `../mako/`, `../matugen/` —
  панель и приложения.
- `../bin/mango-settings` — TUI-настройки (`Super+S`).

## Улучшения v2

- **Hot corner выключен по умолчанию.** В `config.conf`:
  `enable_hotarea=0`, `hotarea_disable_on_fullscreen=1`.
  Включение: `Super+S` → **Поведение** → «Хоткорнер обзора». Mango использует
  штатную hotarea; отдельной позиции «верх/низ» в конфиге нет, поэтому
  безопасный дефолт — выключено.
- **Шпаргалка биндов.** `Super+/` или кнопка `󰌌` на Waybar открывает список
  всех `bind=` из `config.conf` (fuzzel). Скрипт: `scripts/cheatsheet`.
- **Лаунчер по центру.** У `#custom-launcher` симметричные отступы
  (`padding: 0 10px`), а не `8/10`, поэтому логотип стоит ровно.
- **Трей и шпаргалка в баре.** В `modules-right` добавлены `tray` и
  `custom/cheatsheet`; в настройках панели они тоже доступны.
- **Настройки** знают про хоткорнер и новый модуль панели.

## Установка

```bash
bash config/mango/install.sh
```

Скрипт копирует `mango/`, `waybar/`, `foot/`, `fuzzel/`, `mako/`, `matugen/`
в `~/.config` и `bin/mango-settings` в `~/.local/bin`, делая бэкап
`~/.config-backup-mango-*`. В Hyprland/Wayland он не запускает Waybar/mako
автоматически, если `WAYLAND_DISPLAY` не задан.

Зависимости: `waybar fuzzel foot fzf mako swaybg swaylock grim slurp
wl-clipboard cliphist brightnessctl playerctl pavucontrol python3`; опционально
`matugen`, `swayidle`, `wlsunset`/`gammastep`, `satty`.

## Бинды

Полный список — в шпаргалке (`Super+/`). Основное: `Super+Return` терминал,
`Super+W` обои, `Super+Shift+W` случайные, `Super+S` настройки, `Super+0`
обзор, `Super+L` блокировка, `Super+/` эта шпаргалка.
