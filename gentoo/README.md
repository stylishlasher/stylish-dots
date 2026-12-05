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
gentoo_multitool.sh --help    # справка
gentoo_multitool.sh --audit   # аудит системы
gentoo_multitool.sh --full    # полная установка без меню
```

## Что умеет

- базовые утилиты: git, fish, neovim, ripgrep, fd, fzf, zoxide, bat, eza,
  btop, fastfetch, lazygit, yazi, flatpak, ghostty и другие;
- Gentoo-атомы (`category/name`) и автоматический `--autounmask-continue`
  для `~amd64`/USE при необходимости;
- fish + fisher + плагины (tide, fzf.fish, z, autopair, done, bass, nvm, git);
- Neovim preset `lazyvim-stylish` + LazyVim sync;
- Flatpak + Flathub;
- анимированный 3D-fetch [areofyl/fetch](https://github.com/areofyl/fetch):
  исходники в `~/src/fetch`, сборка через `make`, установка в `/usr/local/bin/fetch`;
- официальный установщик Serpantinum (`install.serpantinum.dev`);
- копирование JSON-пресетов из `config/themes/` в
  `~/.local/state/serpantinum/presets/`;
- включение ghostty в темизацию Serpantinum: тема генерируется в
  `~/.config/ghostty/themes/serpantinum`, в конфиг добавляется
  `theme = serpantinum`;
- пользовательский шаблон Serpantinum для fish: цвета tide-приглашения
  (`tide_*`) генерируются из той же палитры, что и остальная тема.

## Структура

- `gentoo/lib.sh` — platform helpers, `emerge`, меню, аудит;
- `gentoo/actions.sh` — действия и интерактивное меню;
- `gentoo/payload/serpantinum/fish/` — шаблон Serpantinum для fish/tide;
- `gentoo_multitool.sh` — лаунчер;
- `install/install_gentoo.sh` — bootstrap (клонирует репозиторий и запускает).
