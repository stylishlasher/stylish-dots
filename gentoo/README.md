# Gentoo Multitool

Автономный мультитул для Gentoo. Не использует и не изменяет подписанный
`modules/` (он нужен Arch/Debian-установщикам), поэтому целостность
`bundle.sha256` не затрагивается.

## Запуск

```bash
# из клона репозитория
bash install/install_gentoo.sh

# или после bootstrap
~/.local/share/gentoo-multitool/gentoo_multitool.sh
```

Опции:

```bash
gentoo_multitool.sh --help          # справка
gentoo_multitool.sh --version       # версия
gentoo_multitool.sh --audit         # аудит системы
gentoo_multitool.sh --doctor        # проверка пакетов/тем/демона
gentoo_multitool.sh --adaptive      # GPU/binrepo/Bluetooth/PipeWire
gentoo_multitool.sh --portals       # XDG Desktop Portal (Hyprland + GTK)
gentoo_multitool.sh --backup        # бэкап конфигов
gentoo_multitool.sh --restore       # восстановить бэкап
gentoo_multitool.sh --fetch         # собрать/поставить 3D fetch
gentoo_multitool.sh --fonts         # символы/эмодзи/иконки + FE31 (+ Sober)
gentoo_multitool.sh --sober-fonts   # кириллица для полей ввода Sober
gentoo_multitool.sh --save-preset   # сохранить текущий пресет Serpantinum
gentoo_multitool.sh --full --yes    # полная установка без вопросов
```

## Что умеет

- базовые утилиты: git, fish, neovim, ripgrep, fd, fzf, zoxide, bat, eza,
  btop, fastfetch, lazygit, yazi, flatpak, ghostty и другие;
- адаптивная настройка: определяет NVIDIA/AMD/Intel, ноутбук, OpenRC/systemd,
  предлагает бинарный репозиторий, `VIDEO_CARDS`, NVIDIA drivers, PipeWire
  и Bluetooth (с интерактивными подтверждениями);
- Gentoo-атомы (`category/name`) и автоматический `--autounmask-continue`
  для `~amd64`/USE при необходимости;
- fish + fisher + плагины (tide, fzf.fish, z, autopair, done, bass, nvm, git);
- Neovim preset `lazyvim-stylish` + LazyVim sync;
- Flatpak + Flathub;
- анимированный 3D-fetch [areofyl/fetch](https://github.com/areofyl/fetch):
  исходники в `~/src/fetch`, сборка через `make`, установка в `/usr/local/bin/fetch`;
- Spotify + Telegram + Vesktop (`media-sound/spotify`,
  `net-im/telegram-desktop-bin`, `net-im/vesktop-bin`);
- шрифты: Noto/Noto Emoji, corefonts, Font Awesome, Symbols Nerd Font,
  Liberation Sans и собственный `FE31 Fallback` (чинит квадратики вместо
  разделителя `︱` в названиях каналов Vesktop);
- по желанию — кириллица в полях ввода Sober: скрипт `fontTools` вливает
  глифы Roboto в родной Builder Sans и кладёт результат в
  `asset_overlay` Roblox;
- Spicetify: автоскачивание CLI, ACL на `/opt/spotify` и `spicetify backup apply`
  от пользователя;
- XDG Desktop Portal: base + GTK + Hyprland, `portals.conf` с FileChooser=GTK
  и ScreenCast/Screenshot=Hyprland;

> Hyprland portal берётся из `hyproverlay`. Если оверлей не включён:
> `sudo eselect repository enable hyproverlay && sudo emaint sync -r hyproverlay`.
- официальный установщик Serpantinum (`install.serpantinum.dev`);
- копирование JSON-пресетов из `config/themes/` в
  `~/.local/state/serpantinum/presets/`;
- включение ghostty в темизацию Serpantinum: тема генерируется в
  `~/.config/ghostty/themes/serpantinum`, в конфиг добавляется
  `theme = serpantinum`;
- пользовательский шаблон Serpantinum для fish: цвета tide-приглашения
  (`tide_*`) генерируются из той же палитры, что и остальная тема;
- сохранение текущего пресета Serpantinum (`settings` + `palette` + `widgets`
  + `wallpapers`) в `~/<slug>.json` и `~/.local/state/serpantinum/presets/`;
  опасный `enabled=false` для активного монитора автоматически исправляется;
- бэкап и восстановление fish/nvim/ghostty/fastfetch/Serpantinum в
  `~/.local/state/gentoo-multitool/backups/*.tar.gz`;
- `--doctor`: проверяет пакеты, binhost, темы ghostty/tide, демон
  Serpantinum и `theme.apps`.

## Структура

- `gentoo/lib.sh` — platform helpers, `emerge`, меню, аудит;
- `gentoo/actions.sh` — действия и интерактивное меню;
- `gentoo/payload/serpantinum/fish/` — шаблон Serpantinum для fish/tide;
- `gentoo/payload/fonts/` — `FE31Fallback.ttf` и сборщик шрифтов Sober
  (`build_sober_fonts.py`, требует `dev-python/fonttools`);
- `gentoo_multitool.sh` — лаунчер;
- `install/install_gentoo.sh` — bootstrap (клонирует репозиторий и запускает).
