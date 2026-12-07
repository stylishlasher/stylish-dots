# stylish-dots 

🇷🇺 Русский · 🇬🇧 [English](README.en.md) · 🇷🇴 [Română](README.ro.md)

Личные dotfiles и установщик для Arch Linux: **end-4 / illogical-impulse** (Hyprland + Quickshell), **fish**, **Neovim presets**, темы Serpantinum, MangoWC, `arch_multitool.sh` и `gentoo_multitool.sh`.

> **Авторство end-4:** профиль `end4/` — это моя персональная конфигурация/надстройки поверх [**end-4/dots-hyprland** (illogical-impulse)](https://github.com/end-4/dots-hyprland). Оригинальный проект, базовая shell/архитектура и заслуга за dots-hyprland принадлежат [end-4](https://github.com/end-4).

Репозиторий самодостаточный: конфиги можно применить вручную или через мультитул. Скрипт умеет брать конфиги из локальной папки репозитория или скачать их из GitHub.

- **Repo:** https://github.com/stylishlasher/stylish-dots/
- **GitHub Pages:** https://stylishlasher.github.io/stylish-dots/
---

## Содержание

- [Что внутри](#что-внутри)
- [Быстрый старт](#быстрый-старт)
- [Профили dotfiles](#профили-dotfiles)
- [Neovim presets](#neovim-presets)
- [Структура репозитория](#структура-репозитория)
- [Куда применяются конфиги](#куда-применяются-конфиги)
- [Бинды](#бинды)
- [end-4 / illogical-impulse](#end-4--illogical-impulse)
- [MangoWC](#mangowc)
- [Кастомные фетчи](#кастомные-фетчи)
- [GitHub Pages](#github-pages)
- [Благодарности](#благодарности)
- [Лицензия](#лицензия)

---

## Что внутри

- **`config/end4/`** — мой текущий конфиг для end-4/dots-hyprland (illogical-impulse): Hyprland custom overrides, патченный `hyprland/keybinds.lua`, Quickshell `illogical-impulse/config.json`, cursor/GTK/env.
- **`config/end4pc/`** — тот же конфиг, адаптированный под [pctrade/end4-pC](https://github.com/pctrade/end4-pC): `qsConfig=end4-pC`, `Super+Escape` (settings), готовый `config.json` под схему pC.
- **`config/glyphrice/`** — профиль [Nebelung-cloud/glyph-rice](https://github.com/Nebelung-cloud/glyph-rice) (upstream `install.sh`; в dotfiles-only — `--links`).
- **`config/macshell/`** — локальный dotfiles-only пакет MacShell (MacShell/MacLock/hypr-macshell/MacGreeter assets). Upstream: [0-ss/MacShell](https://github.com/0-ss/MacShell).
- **`config/darkshadowshell/`** — локальный dotfiles-only пакет DarkShadowShell (bin/config/quickshell/lua/sounds/settings/wallpapers). Upstream: [shadowww-dev/DarkShadowShell](https://github.com/shadowww-dev/DarkShadowShell).
- **`config/fish/`** — актуальный конфиг fish.
- **`config/nvim/`** — активный Neovim конфиг (LazyVim, `lazyvim-stylish`).
- **`config/nvim-presets/`** — выбор пресета Neovim:
  - `lazyvim-stylish/` — новый проработанный LazyVim;
  - `super-easy-casual/` — старый лёгкий конфиг из прошлого коммита.
- **`config/themes/`** — JSON-пресеты Serpantinum/темы.
- **`config/fetches/stylish-fetches/`** — Rust-перепись бывших нестабильных C-фетчей (3D fetches, ручной запуск по команде).
- **`config/fastfetch/presets/`** — пресеты fastfetch: `default`, `mine`, `micro`, `stylish`, `universal`.
- **`config/mango/`, `config/waybar/`, `config/foot/`, `config/fuzzel/`, `config/mako/`, `config/matugen/`, `config/bin/`** — MangoWC/Wayland dotfiles и утилиты.
- **`docs/`** — кастомный сайт GitHub Pages в стиле Material You.
- **`arch_multitool.sh`** — GUI/меню-мультитул (Arch), **`debian_multitool.sh`** — Debian/Ubuntu адаптация, **`gentoo_multitool.sh`** — Gentoo (emerge, авто-unmask, Serpantinum).
- **`modules/`** — модули действий: мультитул содержит UI, а установка/применение конфигов выполняется модулями (докачиваются по необходимости).

---

## Быстрый старт

### Arch Linux (основной)

Одной командой (без клонирования репо):

```bash
curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install.sh | bash
```

Из клонированного репозитория:

```bash
git clone https://github.com/stylishlasher/stylish-dots.git
cd stylish-dots
bash install/install.sh
```

### Debian / Ubuntu-based (адаптированная версия)

Одной командой (без клонирования репо):

```bash
curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_debian.sh | bash
```

Из клонированного репозитория:

```bash
git clone https://github.com/stylishlasher/stylish-dots.git
cd stylish-dots
bash install/install_debian.sh
```

> Оба мультитула — GUI/меню-оболочки: логика в `modules/`. Bootstrap-установщики (`install/install.sh`, `install/install_debian.sh`) кладут лаунчеры, `modules/` и `config/` в `~/.local/share/arch-multitool`, поэтому после первого запуска всё работает офлайн; `bash install/install.sh --refresh` обновляет кэш (для Debian — `install_debian.sh --refresh`). Прямой запуск лаунчеров отключён: они только печатают подсказку и требуют bootstrap. Upstream-дотсы (end-4/Caelestia) скачиваются из их репозиториев во время установки профиля.
> Arch-версия рассчитана на pacman/AUR, Debian-версия — best-effort для apt/dpkg.
>
> Манифест набора (`bundle.sha256`) подписан RSA-ключом: публичный вшит в оба `install/*.sh`, приватного в репозитории нет. Проверяются SHA-256 каждого файла, права доступа и символьные ссылки — подмена файлов вместе с манифестом не пройдёт. После изменений в `modules/` или `config/` переподписывай манифест: `bash scripts/sign-bundle.sh` (приватный ключ — `STYLISH_SIGNING_KEY` или `~/.local/share/stylish-dots/signing.key`). Неподписанным остаётся только сам `install/*.sh`, который грузится по HTTPS.
>
> это уже паранойя, но комфорт юзера - главное

---

## Gentoo Multitool

Автономный мультитул для Gentoo: **не меняет подписанный `modules/`**, поэтому Arch/Debian-установщики не затрагиваются. Код: `gentoo_multitool.sh`, `gentoo/lib.sh`, `gentoo/actions.sh`, bootstrap `install/install_gentoo.sh`.

```bash
curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash
# или из клона
bash install/install_gentoo.sh
```

| Возможность | Детали |
| --- | --- |
| Полная установка | утилиты, fish, Neovim/LazyVim, Flatpak, Serpantinum, 3D fetch |
| Portage | маппинг имён в атомы, `--autounmask-continue`, binhost |
| Адаптивность | NVIDIA/AMD/Intel, бинарный репозиторий, PipeWire, Bluetooth |
| Fish | fisher + tide/fzf/z/autopair/done/bass/nvm |
| Serpantinum | официальный установщик + пресеты из `config/themes/` |
| Темы | ghostty `theme = serpantinum` + tide-цвета из палитры |
| 3D fetch | `areofyl/fetch` → `~/src/fetch`, `/usr/local/bin/fetch` |
| Медиа | Spotify + Telegram + Vesktop |
| Spicetify | автоскачивание CLI + ACL на `/opt/spotify` + `backup apply` |
| XDG portals | base + GTK + Hyprland: FileChooser=GTK, screencast/screenshot=Hyprland |
| Шрифты | Noto/Noto Emoji, corefonts, Font Awesome, Nerd Font, FE31 Fallback |
| Sober | кириллица в полях ввода (Builder Sans + Roboto через `asset_overlay`) |
| Бэкапы | fish/nvim/ghostty/fastfetch/Serpantinum → tar.gz |
| Doctor | проверка пакетов, тем, демона и интеграций |
| Пресеты | сохранение текущего Serpantinum в `~` и presets Serpantinum |

CLI:

```bash
gentoo_multitool.sh --doctor
gentoo_multitool.sh --adaptive
gentoo_multitool.sh --portals
gentoo_multitool.sh --fonts
gentoo_multitool.sh --sober-fonts
gentoo_multitool.sh --backup
gentoo_multitool.sh --restore
gentoo_multitool.sh --save-preset "Lislash Current"
gentoo_multitool.sh --full --yes
```

Флаги: `-h/--help`, `-V/--version`, `-y/--yes`, `-f/--full`, `-a/--audit`, `-d/--doctor`, `-b/--backup`, `-r/--restore [FILE]`, `--adaptive`, `--portals`, `--fonts`, `--sober-fonts`, `--fetch`, `--save-preset [NAME]`.

## Профили dotfiles

**Полная интерактивная установка** (пункт 1) — мастер из четырёх шагов: профиль dotfiles → выбор ПО → конфиги и пресеты → сводка с подтверждением. Всё по желанию: ничего не ставится без галочки, профиль можно пропустить. Галочка «Тема SDDM для профиля» докачивает только тему выбранных дотсов; если профиль пропущен, тему можно выбрать отдельным вопросом.

| Профиль | Что делает |
|---|---|
| **Caelestia** | Ставит upstream Caelestia (`caelestia-cli`/`caelestia install` на Arch, best-effort на Debian) и затем применяет локальный оверлей, если он есть в `config/caelestia/`. |
| **end-4 / illogical-impulse** | Сначала ставит upstream [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), потом накатывает твой конфиг из `config/end4/`. Перед заменой делает бэкапы затрагиваемых путей. |
| **end-4 pC** | Upstream end-4 для Hyprland + [pctrade/end4-pC](https://github.com/pctrade/end4-pC) вместо `ii`; конфиг из `config/end4pc/`, `qsConfig=end4-pC`, обычный `ii` удаляется с бэкапом (`KEEP_II=1` оставляет). Quickshell собирается из bundled PKGBUILD end-4. `END4PC_SKIP_CONFIG=1` ставит pC без личного `config.json`. |
| **Glyph-Rice** | [Nebelung-cloud/glyph-rice](https://github.com/Nebelung-cloud/glyph-rice): полный установщик в full-режиме, `install.sh --links` в dotfiles-only; бэкапы делает upstream (`~/.dots-backup-*`). |
| **MangoWC** | Применяет MangoWC dotfiles (Waybar/mako/foot/fuzzel) из `~/stylish-dots/config/mango/` с бэкапом; в dotfiles-only сначала делает `git pull` этого чекаута. |
| **MacShell** | Dotfiles-only профиль: Quickshell MacShell + MacLock из локальной папки `config/macshell/`, автоустановка зависимостей с большим предупреждением; можно отказаться, но shell может не запуститься (Arch/Debian best-effort), бэкапы. Upstream installer/greeter не запускается автоматически. Автор: [0-ss/MacShell](https://github.com/0-ss/MacShell). |
| **DarkShadowShell** | Dotfiles-only профиль: конфиги/Quickshell/bin из `config/darkshadowshell/`, автоустановка зависимостей, бэкапы. По умолчанию консервативно: существующие `hyprland.lua/kitty/waybar/rofi/swaync/...` не перезаписываются, создаются `.darkshadowshell-example`; полный режим — `DARKSHADOWSHELL_FULL=1`. Автор: [shadowww-dev/DarkShadowShell](https://github.com/shadowww-dev/DarkShadowShell). |
| **Serpantinum** | Внешний установщик Serpantinum; после установки можно применять темы/пресеты из `config/themes/`. |
| **stylish-dots** | Применяет мои дотсы: fish, Neovim preset, fastfetch preset, Rust 3D fetches. |

В меню «Установка ПО» можно отдельно поставить SDDM, Caelestia, курсоры Bibata, настроить мониторы на максимум герц, установить темы SDDM и поменять аватар/фон темы. Профили dotfiles доступны и в полной установке, и в отдельном пункте «Применить конфиги / установить dotfiles»: выбранный профиль скачивается/устанавливается, текущие конфиги бэкапятся, затем накатываются новые дотсы и локальный конфиг (если есть). Пункт 11 меняет аватар или фон любой темы: `config/sddm-themes/set-image.sh <тема> <avatar|background> <путь>`. Для экрана входа темы надо скопировать вместе с `_assets` в `/usr/share/sddm/themes` и указать `Current=` в `/etc/sddm.conf.d/`; посмотреть можно через `sddm-greeter-qt6 --test-mode --theme ~/.local/share/sddm/themes/stylish`. Пункт 9 главного меню «Очистить кэш скрипта» удаляет `~/.local/share/arch-multitool` после подтверждения; вернуть кэш можно `bash install/install.sh` (для Debian — `install_debian.sh`). На Debian Caelestia — best-effort, официально она только под Arch.

---

## Neovim presets

При установке Neovim (пункт **6**) или в профиле `stylish-dots` можно выбрать пресет:

| Preset | Описание |
|---|---|
| **lazyvim-stylish** | Новый проработанный LazyVim: Snacks UI, noice, neo-tree, treesitter extras, тема `dots` (Material You из quickshell), RU langmap, шпаргалка. |
| **super-easy-casual** | Старый простой конфиг из прошлого коммита, один `init.lua`. |

Шпаргалка: `nvim/cheatsheet.md`, в Neovim — `F1`, `<leader>H` или `:Cheat`.

---

## Структура репозитория

```text
stylish-dots/
├── arch_multitool.sh        # Arch GUI-мультитул (загружает modules/)
├── debian_multitool.sh # Debian/Ubuntu GUI-мультитул
├── gentoo_multitool.sh      # Gentoo GUI-мультитул (emerge + Serpantinum)
├── gentoo/                  # автономные lib.sh/actions.sh для Gentoo
├── modules/                 # модули действий (докачиваются при необходимости)
│   ├── lib/                 # common/platform/menu/loader
│   └── actions/             # fish, neovim, fetches, dotfiles, software, interactive...
├── install/
│   ├── install.sh           # bootstrap Arch (curl | bash)
│   └── install_debian.sh    # bootstrap Debian/Ubuntu
├── config/                  # все конфиги/ресурсы (чтобы не захламлять корень)
│   ├── end4/                # мой текущий end-4 / illogical-impulse конфиг
│   │   ├── hypr/
│   │   ├── illogical-impulse/
│   │   ├── gtk-3.0/ gtk-4.0/
│   │   ├── environment.d/
│   │   └── install.sh
│   ├── fish/                # активный fish конфиг
│   ├── nvim/                # активный LazyVim конфиг
│   ├── nvim-presets/
│   │   ├── lazyvim-stylish/
│   │   └── super-easy-casual/
│   ├── themes/              # JSON-пресеты/темы Serpantinum
│   ├── fetches/
│   │   ├── unstable/        # старые C-исходники (legacy, не используются по умолчанию)
│   │   └── stylish-fetches/ # Rust 3D fetches (keyfetch/treefetch/tomatofetch/stoolfetch/skeletonfetch)
│   ├── fastfetch/presets/   # default/mine/micro/stylish/universal
│   ├── mango/               # MangoWC конфиги
│   ├── waybar/ foot/ fuzzel/ mako/ matugen/ bin/
├── docs/                    # GitHub Pages (Material You)
│   └── install.txt          # команда установки Serpantinum (опционально)
├── README.md
└── LICENSE.md
```

---

## Куда применяются конфиги

| Что | Куда |
|---|---|
| end-4 / illogical-impulse | `~/.config/hypr/custom/`, `~/.config/hypr/hyprland/keybinds.lua`, `~/.config/illogical-impulse/config.json`, `~/.config/environment.d/`, GTK/cursor files |
| fish | `~/.config/fish/` |
| Neovim preset | `~/.config/nvim/` |
| MangoWC | `~/.config/mango/`, `~/.config/waybar/`, `~/.config/foot/`, `~/.config/fuzzel/`, `~/.config/mako/`, `~/.config/matugen/`, `~/.local/bin/mango-settings` |
| Темы Serpantinum | `~/.local/state/serpantinum/presets/` |
| Stylish 3D fetches (Rust) | `~/.local/bin/{keyfetch,treefetch,tomatofetch,stoolfetch,skeletonfetch}` |
| Консольные приколы | `~/.local/bin/{csorting,hackerlarp}`, `~/.config/fish/functions/csorting.fish` |

> Перед заменой существующих конфигов мультитул/скрипты делают бэкап (`*.bak.<timestamp>` или backup dir).

 > **Важно:** API-ключи не хранятся в репозитории. AI-ключи для illogical-impulse добавляются через UI и сохраняются в keyring.

---

## Бинды

Ниже — бинды из конфигов этого репо. Для DarkShadowShell часть биндов настраивается через `~/.config/rice/keys.conf` / Settings > System > Keybinds; в таблицах указаны дефолты из `config/darkshadowshell/lua/rice-keymap.lua` и `rice-keys.lua`.

### DarkShadowShell (Hyprland Lua preset)

| Бинд | Действие |
|---|---|
| `SUPER + Return` | Терминал (`rice-term`) |
| `SUPER + Q` | Закрыть окно |
| `SUPER + E` | Файловый менеджер (`rice-files`) |
| `SUPER + R` / `ALT + Space` | Лаунчер (`rice-launch`) |
| `SUPER + U` | Настройки DarkShadow (`rice-settings`) |
| `SUPER + W` | Dashboard/Wallpaper tab |
| `SUPER + A` | Quick switches / control dashboard |
| `SUPER + N` | Control Center (`rice-cc`) |
| `SUPER + G` | Game bar (`rice-gamebar`) |
| `SUPER + V` | История буфера (`rice-clip toggle`) |
| `SUPER + L` | Локскрин (`rice-lock now`) |
| `SUPER + SHIFT + V` | Float/tile окно |
| `SUPER + H` | Minimize window (`rice-win minimize`) |
| `SUPER + SHIFT + H` | Restore minimized (`rice-win restore`) |
| `SUPER + T` | Stack window (`rice-win stack`) |
| `SUPER + CTRL + ←/→` | Переключение в стеке |
| `SUPER + CTRL + SHIFT + ←/→` | Join window into stack left/right |
| `SUPER + F` | Infinite Desktop toggle |
| `SUPER + ALT + D` | Открыть dashboard |
| `SUPER + ALT + W` | Редактор виджетов рабочего стола |
| `SUPER + /` | Cheatsheet всех биндов (`rice-keymap show`) |
| `SUPER + TAB` | Task view / overview |
| `ALT + TAB` / `ALT + SHIFT + TAB` | Переключатель окон вперед/назад |
| `ALT` release | Подтвердить выбор в window switcher |
| `SUPER` release (опционально) | Task view, если включено в Settings > Desktop > Task view |
| `SUPER + ←/↑/→/↓` | Фокус окна |
| `SUPER + 1..0` | Рабочие столы 1..10 |
| `SUPER + SHIFT + 1..0` | Переместить окно на рабочий стол |
| `SUPER + S` | Toggle special workspace `magic` |
| `SUPER + SHIFT + S` | Переместить окно в `special:magic` |
| `SUPER + P` | Pseudo-tile (dwindle) |
| `SUPER + J` | Togglesplit (dwindle) |
| `SUPER + mouse_down/up` | Workspace e+1/e-1 (или панорамирование в Infinite Desktop) |
| `SUPER + LMB/RMB drag` | Move/resize window |
| `Print` | Скриншот региона (`rice-hotcorner shot region`) |
| `SHIFT + Print` | Скриншот всего экрана |
| `SUPER + SHIFT + R` | Запись региона (повторно — стоп) |
| `XF86AudioRaise/LowerVolume` | Громкость (`rice-media up/down`) |
| `XF86AudioMute` | Mute output |
| `XF86AudioMicMute` | Mute mic |
| `XF86MonBrightnessUp/Down` | Яркость |
| `XF86AudioPlay/Pause/Next/Prev` | Media control (`playerctl`) |
| `ALT + [` / `ALT + ]` | Громкость вниз/вверх (`rice-volume`) |
| `SUPER + F10/F11/F12` | Mute/Volume down/Volume up |

Infinite Desktop (когда включён, дефолты из `rice-infinite.lua`): `SUPER + F` toggle, `mod_zoom + wheel` zoom, `mod_hold + arrows` pan hold, `mod_go + arrows` jump, `mod_hold + 0` reset zoom. Точные модификаторы берутся из `~/.config/rice/infinite.conf`.

### MacShell (Hyprland Lua preset)

| Бинд | Действие |
|---|---|
| `SUPER + Return` | Терминал (`kitty`) |
| `SUPER + Q` | Закрыть окно |
| `SUPER + M` | Выход из Hyprland |
| `SUPER + E` | Файловый менеджер |
| `SUPER + F` | Браузер |
| `SUPER + SHIFT + F` | Float/tile окно |
| `SUPER + P` / `SUPER + J` | Pseudo / togglesplit |
| `SUPER + ←/↑/→/↓` | Фокус окна |
| `SUPER + 1..0` | Рабочие столы 1..10 |
| `SUPER + SHIFT + 1..0` | Переместить окно на рабочий стол |
| `SUPER + LMB/RMB drag` | Move/resize window |
| `SUPER + Z` | MacShell settings toggle |
| `SUPER + V` | Spotlight clipboard |
| `SUPER + .` | Spotlight emoji |
| `SUPER + Space` / `ALT + Space` (menu var) | Spotlight toggle |
| `ALT + TAB` | MacShell switcher next |
| `CTRL + ALT + W` | Wallpapers toggle |
| `Print` | Screenshot region |
| `SUPER + L` | MacLock |
| `XF86Audio* / XF86MonBrightness*` | Hardware keys через MacShell IPC, fallback на wpctl/brightnessctl/playerctl |

### end-4 / illogical-impulse (upstream + stylish-dots overrides)

База: `config/end4/hypr/hyprland/keybinds.lua` (upstream-style). Пользовательские оверрайды: `config/end4/hypr/custom/keybinds.lua`.

| Бинд | Действие |
|---|---|
| `SUPER + Super_L/R` (release) | Toggle search (`qs`/fuzzel fallback) |
| `SUPER + Tab` | Overview/workspaces |
| `SUPER + V` | Clipboard overview |
| `SUPER + .` | Emoji overview |
| `SUPER + A/B/O` | Left sidebar toggle |
| `SUPER + N` | Right sidebar toggle |
| `SUPER + /` | Cheatsheet |
| `SUPER + K` | On-screen keyboard |
| `SUPER + M` | Media controls |
| `SUPER + G` | Widget overlay |
| `SUPER + J` | Toggle bar |
| `CTRL + ALT + Delete` | Session menu |
| `CTRL + SUPER + T` | Wallpaper selector |
| `CTRL + SUPER + ALT + T` | Random wallpaper |
| `CTRL + SUPER + SHIFT + D` | Toggle light/dark mode |
| `CTRL + SUPER + R` | Restart widgets |
| `SUPER + SHIFT + S` | Region screenshot/snip |
| `SUPER + SHIFT + A` | Region search / Google Lens |
| `SUPER + SHIFT + X` | OCR |
| `SUPER + SHIFT + T` | Screen translate |
| `SUPER + SHIFT + C` | Color picker |
| `SUPER + SHIFT + R` | Record region (no sound) |
| `SUPER + SHIFT + ALT + R` | Record screen with sound |
| `SUPER + ←/↑/→/↓` | Focus window |
| `SUPER + SHIFT + ←/↑/→/↓` | Move window |
| `SUPER + Q` | Close window |
| `SUPER + ALT + Space` | Float/tile |
| `SUPER + D/F` | Maximize / fullscreen |
| `SUPER + P` | Pin window |
| `SUPER + 1..0` | Focus workspace 1..10 |
| `SUPER + ALT + 1..0` | Send window to workspace 1..10 |
| `SUPER + SHIFT + PageUp/Down` | Send window to workspace left/right |
| `CTRL + SUPER + ←/→` | Focus workspace left/right |
| `SUPER + S` | Toggle scratchpad special workspace |
| `SUPER + ALT + S` | Send window to scratchpad |
| `SUPER + L` | Lock session |
| `SUPER + SHIFT + L` | Sleep/suspend |
| `SUPER + Return/T` | Terminal |
| `SUPER + E` | File manager |
| `SUPER + W` | Browser |
| `SUPER + C` | Code editor |
| `SUPER + X` | Text editor |
| `SUPER + I` | Settings app |
| `CTRL + SHIFT + Escape` | Task manager |
| `XF86Audio*/XF86MonBrightness*` | Media/brightness keys |

Custom overrides (`config/end4/hypr/custom/keybinds.lua`): `Print` — active monitor save+clipboard+notify; `SHIFT + Print` — region; `CTRL + Print` — clipboard only.

### Caelestia (Hyprland Lua, variable-driven)

Бинды заданы в `config/caelestia/hypr/hyprland/keybinds.lua` и берут значения из `config/caelestia/hypr/variables.lua`.

| Бинд (дефолт) | Действие |
|---|---|
| `SUPER` release | Launcher |
| `CTRL + ALT + Delete` | Session menu |
| `SUPER + N` | Sidebar |
| `CTRL + ALT + C` | Clear notifications |
| `SUPER + K` | Show panels |
| `SUPER + L` / `SUPER + ALT + L` | Lock / restore lock |
| `SUPER + SHIFT + L` | Sleep |
| `SUPER + 1..0` | Go to workspace |
| `SUPER + ALT + 1..0` | Move window to workspace |
| `SUPER + SHIFT + 1..0` | Move window silently |
| `CTRL + SUPER + 1..0` | Go to workspace group |
| `CTRL + SUPER + ALT + 1..0` | Move window to workspace group |
| `SUPER/CTRL+SUPER + arrows/mouse/page` | Workspace/group navigation |
| `SUPER + ALT + S` / `CTRL+SUPER+SHIFT+Up/Down` | Move to/from special workspace |
| `ALT + TAB` / `SHIFT+ALT+TAB` | Window cycle |
| `CTRL + ALT + TAB` | Group cycle |
| `SUPER + Comma` / `SUPER + U` | Toggle group / ungroup |
| `SUPER + ←/↑/→/↓` | Focus window |
| `SUPER + SHIFT + ←/↑/→/↓` | Move window |
| `SUPER + Z/X + mouse` | Drag/resize window |
| `SUPER + Q` | Close window |
| `SUPER + F` / `SUPER + ALT + F` | Fullscreen / bordered fullscreen |
| `SUPER + ALT + Space` | Float/tile |
| `SUPER + P` | Pin window |
| `SUPER + ALT + Backslash` | Window PiP |
| `CTRL + SUPER + Backslash` | Center window |
| `SUPER + S` | Special workspace toggle |
| `CTRL + SHIFT + Escape` | System monitor special workspace |
| `SUPER + M/D/R` | Music / communication / todo special workspaces |
| `SUPER + T/W/C/E` | Terminal / browser / editor / file explorer |
| `CTRL + ALT + V` | Audio settings |
| `Print` | Screenshot |
| `SUPER + SHIFT + S` | Screenshot freeze |
| `SUPER + SHIFT + ALT + S` | Screenshot region |
| `CTRL + ALT + R` / `SUPER + ALT + R` / `SUPER + SHIFT + ALT + R` | Record / record sound / record region |
| `SUPER + SHIFT + C` | Color picker |
| `CTRL + SUPER + Space` | Media toggle |
| `CTRL + SUPER + Equal/Minus/Backspace` | Media next/prev/stop |
| `SUPER + SHIFT + M` | Volume mute |
| `XF86Audio*/XF86MonBrightness*` | Media/brightness keys |
| `SUPER + V` / `SUPER + ALT + V` | Clipboard / delete entry |
| `CTRL + SHIFT + ALT + V` | Paste latest clipboard |
| `SUPER + .` | Emoji picker |

### MangoWC

| Бинд | Действие |
|---|---|
| `SUPER + Return` | Терминал |
| `SUPER + f/e/s/d` | Browser / files / settings / launcher |
| `SUPER + b` | Power menu |
| `SUPER + l` | Lock |
| `SUPER + c` / `SUPER + SHIFT + c` | Clipboard / clear clipboard |
| `SUPER + w` / `SUPER + SHIFT + w` | Wallpaper pick / random |
| `SUPER + SHIFT + d` | Toggle dock |
| `SUPER + q` | Kill client |
| `SUPER + SHIFT + f` | Toggle floating |
| `SUPER + m` | Toggle fullscreen |
| `SUPER + ←/↑/→/↓` | Focus direction |
| `SUPER + SHIFT + ←/↑/→/↓` | Exchange client |
| `SUPER + CTRL + ←/↑/→/↓` | Resize window |
| `SUPER + CTRL + SHIFT + ←/↑/→/↓` | Move floating window |
| `SUPER + 1..9` | View workspace 1..9 |
| `SUPER + SHIFT + 1..9` | Move window to workspace 1..9 |
| `SUPER + 0` | Overview |
| `SUPER + \`` | Toggle scroller/tile layout |
| `SUPER + SHIFT + r` | Reload config |
| `SUPER + SHIFT + b` | Toggle Waybar |
| `Print` / `SHIFT + Print` / `SUPER + Print` | Screenshot / full / region edit in satty |
| `XF86Audio*/XF86MonBrightness*` | Media/brightness |
| `SUPER + Space` | Play/pause |

---


**Credits:** [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) by [end-4](https://github.com/end-4) — оригинальный проект. `config/end4/` в этом репозитории содержит **мои** пользовательские оверрайды/конфиг поверх него, а не замену оригинала.

Мой действующий конфиг лежит в `config/end4/` и ставится отдельно:

```bash
cd stylish-dots
bash config/end4/install.sh
```

Или через мультитул: пункт **17** или профиль **end-4 / stylish-dots**.

Что включает:
- `hypr/custom/*.lua` — monitor/layout/env/rules/execs;
- `hypr/hyprland/keybinds.lua` — патч Print/скриншотов;
- `illogical-impulse/config.json` — shell/AI prefs (без API ключей);
- Bibata cursor, GTK settings, `environment.d/10-cursor.conf`.

> Перед применением должен быть установлен сам [dots-hyprland / illogical-impulse](https://github.com/end-4/dots-hyprland).

---

## MangoWC

MangoWC dotfiles остались в репо и ставятся через пункт **16** мультитула или `mango/install.sh`.

```bash
cd stylish-dots
bash config/mango/install.sh
```

---

## Кастомные фетчи

Rust 3D fetches лежат в `config/fetches/stylish-fetches/` и запускаются вручную: `keyfetch`, `treefetch`, `tomatofetch`, `stoolfetch`, `skeletonfetch`. Режимы вращения: `--rotate horizontal|vertical|random`.

Старые C-исходники сохранены в `config/fetches/unstable/` как legacy/abandoned.

## Fastfetch пресеты

В `config/fastfetch/presets/` есть пресеты: `default`, `mine`, `micro`, `stylish`, `universal`. Мультитул умеет установить выбранный пресет в `~/.config/fastfetch/config.jsonc` (с бэкапом старого).

## Fish/CLI утилиты (полезности)

В `config/bin/` и `config/fish/functions/` добавлены утилиты:

- `fakefetch` — фейковый fastfetch/neofetch для дистро: `fakefetch -l arch -s stylish|original|mini|ultra|neon|box`
- `styletext` — ASCII-арт текст: `styletext "hello"`, `styletext --random-font "hello"`, `styletext -F border "hi"` (figlet/toilet если есть)
- `converttool` — конвертер файлов (ffmpeg/imagemagick/pandoc при наличии): `converttool in.png out.webp`, `converttool *.wav .mp3 --batch`
- `clipkeep` — история буфера (wl-copy/wl-paste/xclip): `clipkeep save`, `clipkeep list`, `clipkeep copy 1`
- `quicknote` — быстрые заметки в `~/Notes/quicknotes.md`: `quicknote "текст"`, `quicknote -l`, `quicknote -s слово`
- Fish функции: `mkcd`, `extract`, `servehere`, `fire`, `clipkeep`, `quicknote`
- Доп. aliases в fish: `.. ... .... gs ga gc gp gl gdiff myip ports ll lt path please`

## HackerLARP (консольный прикол)

`config/bin/hackerlarp` — настраиваемый rofl/larp Hollywood-симулятор в терминале. **Никакого реального взлома**: только фейковые анимации/вывод.

- Модули: `banner`, `scan`, `bruteforce`, `decrypt`, `download`, `exploit`, `exfil`, `matrix`, `wifi`, `trace`, `sqlinject`, `ddos`, `bitcoin`, `camera`, `git`, `docker`, `phishing`, `wipe`, `compile`, `satellite`, `firewall`, `ssh_tunnel`
- Настройка: `~/.config/hackerlarp/config.json` (скорость, тема, модули, цели, wordlist, файлы, loop/duration/seed, `show_disclaimer`)
- Флаги: `--no-disclaimer` скрывает сообщения о симуляции/фейке, `--disclaimer` включает обратно
- Пример конфига: `config/bin/hackerlarp.config.example.json`

Запуск локально:

```bash
python3 config/bin/hackerlarp --write-config
python3 config/bin/hackerlarp --theme amber --speed 1.2 --modules banner,scan,bruteforce,wifi,bitcoin,matrix
python3 config/bin/hackerlarp --no-disclaimer --once
```

Установка через мультитул: **Консольные приколы → LARP / кино-хакер (hackerlarp)**.

## csorting (фоновая сортировка)

`config/bin/csorting` — лёгкий визуализатор сортировок без зависимостей (только stdlib Python). В режиме круга точки стартуют разбросанными по терминалу и по мере сортировки собираются в заполненный градиентный круг; полоски занимают всю ширину терминала и растут вертикально от маленькой к большой. Кадры рисуются с ограничением FPS, а не на каждой операции, поэтому демо не жрёт процессор. Готовый результат держится 3 секунды, затем рандомизация и следующий алгоритм. В заголовке — операции, операции в секунду и процент сбора круга.

- Виды: `--circle` (точки разбросаны, затем собираются в заполненный круг) и `--line` (полоски, по умолчанию)
- Алгоритмы: `bubble`, `cocktail`, `gnome`, `insertion`, `selection`, `shell`, `comb`, `oddeven`, `quick`, `heap`, `merge`
- `--algorithm all` (по умолчанию) перебирает их по очереди; `--algorithm shell` или позиционный аргумент `csorting --circle shell` закрепляет один
- Цвет: без `--color` берётся палитра matugen из `~/.local/state/quickshell/user/generated/colors.json` (или `$MATUGEN_COLORS_FILE`); если её нет — `rainbow`. Градиент — плавная интерполяция в 24-bit RGB между стопами
- `--color ocean|fire|ice|mono|rainbow|matugen` выбирает палитру, `--color '#ff0000,#00ff00,#0000ff'` — свои стопы; список — `--palettes`
- `--delay` — минимальный интервал между кадрами в секундах (по умолчанию `0.05`)
- Выход: `Ctrl+C`, `Ctrl+D`, `q` или `Esc`
- Проверка алгоритмов и градиента: `python3 config/bin/csorting --self-test`

```bash
csorting --circle
csorting --line --algorithm gnome --delay 0.02
csorting --circle shell
csorting --circle --color fire
csorting --line --color '#13140c,#c6cc7a,#e5e3d6'
```

Установка через мультитул: **Консольные приколы → csorting** (копируется в `~/.local/bin`, fish-функция — в `~/.config/fish/functions`).

---

## Рекомендации

- **Пак обоев:** [Wallpaper Pack 25 (TMS Wallpapers) — 4K 3840x2160](https://forums.tms.sx/threads/wallpaper-pack-25-tms-wallpapers-4k-3840x2160-1-1000.40932/)
- **Firefox расширения:**
  - [Dark Reader](https://addons.mozilla.org/ru/firefox/addon/darkreader/)
  - [uBlock Origin](https://addons.mozilla.org/ru/firefox/addon/ublock-origin/)
  - [DuckDuckGo Privacy Essentials](https://addons.mozilla.org/ru/firefox/addon/duckduckgo-for-firefox/)
  - [Privacy Badger](https://addons.mozilla.org/ru/firefox/addon/privacy-badger17/)
  - [SponsorBlock](https://addons.mozilla.org/ru/firefox/addon/sponsorblock/)

---

## GitHub Pages

Сайт лежит в `docs/` и деплоится GitHub Pages из ветки `main`, папка `/docs`.

Включение:
1. Repo **Settings → Pages**
2. **Build and deployment → Source: Deploy from a branch**
3. **Branch: `main` / Folder: `/docs`**

Сайт: https://stylishlasher.github.io/stylish-dots/

---

## Благодарности

- **[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)** by [end-4](https://github.com/end-4) — оригинальный проект illogical-impulse / dots-hyprland, базовая shell-архитектура и огромная работа над экосистемой. Мой `config/end4/` — это пользовательские оверрайды поверх него.
- **[Serpantinum](https://github.com/ilyamiro/serpantinum)** by [Illia Miroshnichenko (@ilyamiro)](https://github.com/ilyamiro) — Wayland-окружение/пресеты/темы, которые использует профиль `serpantinum` и часть theme/preset flow в мультитуле. Сайт: https://serpantinum.dev.

---

## Лицензия

Этот репозиторий распространяется под лицензией **GNU AGPL-3.0** (см. [LICENSE.md](LICENSE.md)).
