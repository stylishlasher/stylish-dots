#!/usr/bin/env bash
# Actions for the standalone Gentoo multitool.

GENTOO_ESSENTIALS=(
    dev-vcs/git
    dev-build/make
    net-misc/curl
    net-misc/wget
    app-arch/unzip
    app-arch/zip
    app-arch/tar
    sys-process/htop
    app-misc/fastfetch
    app-shells/fish
    app-editors/neovim
    dev-vcs/lazygit
    dev-util/tree-sitter-cli
    sys-apps/ripgrep
    sys-apps/fd
    app-shells/fzf
    app-shells/zoxide
    sys-apps/bat
    sys-apps/eza
    sys-process/btop
    app-misc/yazi
    gui-apps/wl-clipboard
    sys-apps/flatpak
    gui-terms/ghostty
    x11-themes/bibata-xcursors
    sys-apps/xdg-desktop-portal
    sys-apps/xdg-desktop-portal-gtk
)

FETCH_SRC="${FETCH_SRC:-$HOME/src/fetch}"
FETCH_REPO="${FETCH_REPO:-https://github.com/areofyl/fetch.git}"

GENTOO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PAYLOAD_DIR="$GENTOO_DIR/payload"

GENTOO_FONT_PACKAGES=(
    media-fonts/liberation-fonts
    media-fonts/noto
    media-fonts/noto-emoji
)
GENTOO_FONT_EXTRAS=(
    media-fonts/corefonts
    media-fonts/fontawesome
    media-fonts/symbols-nerd-font
)

FE31_FALLBACK_NAME="FE31Fallback.ttf"

action_install_gentoo_essentials() {
    ensure_sudo || return 1
    info "Устанавливаю базовый набор Gentoo-утилит…"
    pkg_install "${GENTOO_ESSENTIALS[@]}" || {
        warn "Часть пакетов не установилась — проверь вывод emerge выше."
        return 1
    }
    ok "Базовые утилиты Gentoo установлены."
}

apply_fish_config() {
    resolve_configs || return 1
    local src="$CONFIGS_DIR/fish" dst="$HOME/.config/fish"
    [[ -d "$src" ]] || { warn "Не найден config/fish в репозитории."; return 1; }
    stash_dir "$dst" || return 1
    mkdir -p "$dst" || return 1
    local item
    for item in config.fish fish_plugins conf.d functions completions themes auto-Hypr.fish; do
        [[ -e "$src/$item" ]] && cp -a "$src/$item" "$dst/"
    done
    normalize_paths "$dst"
    ok "Конфиг fish применён."
}

install_fish_plugins() {
    has fish || return 0
    if ! fish -c 'functions -q fisher' 2>/dev/null; then
        fish -c 'curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source; and fisher install jorgebucaran/fisher' 2>/dev/null \
            || { warn "Не удалось установить fisher."; return 0; }
    fi
    fish -c "fisher install $FISH_PLUGINS" 2>/dev/null || warn "Часть fish-плагинов не установилась."
}

action_install_fish() {
    ensure_sudo || return 1
    pkg_install app-shells/fish || return 1
    has fish || { err "fish не найден после установки."; return 1; }
    apply_fish_config || true
    install_fish_plugins || true
    local fsh; fsh="$(command -v fish)"
    if is_interactive && [[ "${SHELL:-}" != "$fsh" ]]; then
        if confirm "Сделать fish шеллом по умолчанию (chsh -s $fsh)?"; then
            chsh -s "$fsh" || warn "chsh не удался. Выполни вручную: chsh -s $fsh"
        fi
    fi
    ok "fish готов. Открой новый терминал или выполни: exec fish"
}

apply_nvim_config() {
    resolve_configs || return 1
    local preset="${1:-lazyvim-stylish}"
    local src=""
    case "$preset" in
        lazyvim-stylish)
            [[ -d "$CONFIGS_DIR/nvim-presets/lazyvim-stylish" ]] && src="$CONFIGS_DIR/nvim-presets/lazyvim-stylish"
            [[ -z "$src" && -d "$CONFIGS_DIR/nvim" ]] && src="$CONFIGS_DIR/nvim"
            ;;
        *) src="$CONFIGS_DIR/nvim-presets/$preset" ;;
    esac
    [[ -d "$src" ]] || { err "Не найден Neovim preset: $preset"; return 1; }
    local dst="$HOME/.config/nvim"
    stash_dir "$dst" || return 1
    mkdir -p "$dst" || return 1
    cp -a "$src/." "$dst/" || return 1
    normalize_paths "$dst"
    ensure_lazyvim_runtime || true
    ok "Neovim preset применён: $preset"
}

ensure_lazyvim_runtime() {
    has nvim || return 0
    local lazy_dir="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/lazy.nvim"
    if [[ ! -d "$lazy_dir" ]]; then
        info "Устанавливаю lazy.nvim…"
        git clone --filter=blob:none https://github.com/folke/lazy.nvim.git --branch=stable "$lazy_dir" \
            || { warn "Не удалось склонировать lazy.nvim."; return 1; }
    fi
    nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 \
        || warn "Lazy sync не завершился — запусти :Lazy sync внутри nvim."
}

action_install_neovim() {
    ensure_sudo || return 1
    pkg_install app-editors/neovim gui-apps/wl-clipboard dev-vcs/git dev-util/tree-sitter-cli \
        || pkg_install app-editors/neovim dev-vcs/git || return 1
    apply_nvim_config "${1:-lazyvim-stylish}" || true
    ok "Neovim готов."
}

action_install_flatpak() {
    ensure_sudo || return 1
    pkg_install sys-apps/flatpak || return 1
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    ok "Flatpak + Flathub готовы."
}

action_install_fetch() {
    ensure_sudo || return 1
    pkg_install dev-vcs/git dev-build/make sys-devel/gcc || true

    mkdir -p "$(dirname "$FETCH_SRC")" || return 1
    if [[ -d "$FETCH_SRC/.git" ]]; then
        info "Обновляю исходники fetch в $FETCH_SRC…"
        git -C "$FETCH_SRC" pull --ff-only || warn "Не удалось обновить fetch, собираю текущую версию."
    else
        info "Клонирую areofyl/fetch в $FETCH_SRC…"
        git clone --depth 1 "$FETCH_REPO" "$FETCH_SRC" || {
            err "Не удалось склонировать fetch."
            return 1
        }
    fi

    ( cd "$FETCH_SRC" && make ) || { err "Сборка fetch не удалась."; return 1; }
    ( cd "$FETCH_SRC" && sudo make install ) || { err "Установка fetch не удалась."; return 1; }
    ok "fetch установлен: $(command -v fetch)"
}

action_apply_gentoo_configs() {
    resolve_configs || return 1
    apply_fish_config || warn "fish config не применён."
    install_fish_plugins || true
    apply_nvim_config lazyvim-stylish || warn "Neovim config не применён."
    ok "Конфиги fish и Neovim применены."
}

# Snapshot the current Serpantinum setup (settings, palette, widgets, wallpaper).
action_save_serpantinum_preset() {
    has serpantinum || { err "CLI serpantinum не найден."; return 1; }
    has python3 || { err "python3 не найден."; return 1; }
    local name="${1:-}"
    if [[ -z "$name" ]] && is_interactive; then
        read -rp "Имя пресета [Lislash Current]: " name || true
    fi
    name="${name:-Lislash Current}"
    local slug
    slug="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
    [[ -n "$slug" ]] || slug="serpantinum-preset"

    local tmp payload preset
    tmp="$(mktemp -d /tmp/serpantinum-preset.XXXXXX)" || return 1
    payload="$tmp/payload.json"
    preset="$tmp/$slug.json"

    python3 - "$payload" "$name" <<'PY'
import glob, json, os, subprocess, sys, time
out, name = sys.argv[1], sys.argv[2]
settings = json.load(open(os.path.expanduser('~/.config/serpantinum/settings.json')))
palette_path = os.path.expanduser('~/.local/state/serpantinum/qs_colors.json')
palette = json.load(open(palette_path)) if os.path.isfile(palette_path) else settings.get('theme', {}).get('colors', {})

wallpapers = {}
for f in glob.glob(os.path.expanduser('~/.cache/serpantinum/wallpaper/current_*')):
    base = os.path.basename(f)
    low = base.lower()
    if low.endswith(('_name', '.json', '.png', '.jpg', '.jpeg', '.webp', '.gif', '.mp4', '.mkv', '.mov', '.webm')):
        continue
    mon = base[len('current_'):]
    try:
        raw = open(f, 'rb').read()
    except OSError:
        continue
    path = raw.decode('utf-8', 'ignore').strip()
    if path.startswith('/'):
        wallpapers[mon] = path
if not wallpapers:
    try:
        path = subprocess.check_output(['serpantinum', 'info', 'wallpaper'], text=True).strip()
    except Exception:
        path = ''
    if path:
        monitors = list(settings.get('display', {}).get('monitors', {}))
        wallpapers[monitors[0] if monitors else 'eDP-2'] = path

active = set()
try:
    monitors_json = subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True)
    active = {m.get('name') for m in json.loads(monitors_json)}
except Exception:
    pass
mons = settings.setdefault('display', {}).setdefault('monitors', {})
for mon, cfg in mons.items():
    if not cfg:
        mons[mon] = cfg = {}
    if not active or mon in active:
        cfg['enabled'] = True
        cfg.setdefault('scale', 1)

theme = settings.setdefault('theme', {})
theme['activePreset'] = name
apps = theme.get('apps') or []
for app in ('ghostty', 'fish'):
    if app not in apps:
        apps.append(app)
theme['apps'] = apps
if subprocess.run(['sh', '-c', 'command -v ghostty >/dev/null 2>&1']).returncode == 0:
    settings.setdefault('launcher', {})['terminalCommand'] = 'ghostty -e'

payload = {
    'name': name,
    'created': int(time.time() * 1000),
    'palette': palette,
    'settings': settings,
    'wallpapers': wallpapers,
}
json.dump(payload, open(out, 'w'), indent=2, ensure_ascii=False)
PY

    if has serpantinum-core; then
        serpantinum-core presets save "$tmp" "$HOME/.local/state/serpantinum/widgets" \
            "$preset" "$(cat "$payload")" >/dev/null 2>&1 || true
    fi
    [[ -f "$preset" ]] || cp "$payload" "$preset" || return 1

    python3 - "$preset" "$name" "$slug" <<'PY'
import json, os, sys
path, name, slug = sys.argv[1:4]
p = json.load(open(path))
p['name'] = name
p['id'] = slug

# Snapshot current widget layouts if the core helper did not add them.
widgets = p.get('widgets')
if not isinstance(widgets, dict) or not widgets:
    widgets = {}
    wdir = os.path.expanduser('~/.local/state/serpantinum/widgets')
    if os.path.isdir(wdir):
        for mon in os.listdir(wdir):
            f = os.path.join(wdir, mon, 'layout.json')
            if os.path.isfile(f):
                try:
                    widgets[mon] = json.load(open(f))
                except Exception:
                    pass
    p['widgets'] = widgets

s = p.setdefault('settings', {})
theme = s.setdefault('theme', {})
theme['activePreset'] = name
apps = theme.get('apps') or []
for app in ('ghostty', 'fish'):
    if app not in apps:
        apps.append(app)
theme['apps'] = apps
s.setdefault('launcher', {})['terminalCommand'] = 'ghostty -e'
mons = s.setdefault('display', {}).setdefault('monitors', {})
for cfg in mons.values():
    if isinstance(cfg, dict):
        cfg['enabled'] = True
        cfg.setdefault('scale', 1)

json.dump(p, open(path, 'w'), indent=2, ensure_ascii=False)
PY

    cp "$preset" "$HOME/$slug.json" || return 1
    mkdir -p "$HOME/.local/state/serpantinum/presets"
    cp "$preset" "$HOME/.local/state/serpantinum/presets/$slug.json" || return 1
    ok "Пресет сохранён: ~/$slug.json"
    info "Также доступен в Serpantinum: ~/.local/state/serpantinum/presets/$slug.json"
}

action_backup_configs() { backup_configs; }
action_restore_configs() { restore_configs "${1:-}"; }
action_doctor() { doctor; }

# ---- XDG Desktop Portal ------------------------------------------------------

action_install_portals() {
    ensure_sudo || return 1
    info "Ставлю XDG Desktop Portal (base + GTK + Hyprland)…"
    local -a pkgs=(sys-apps/xdg-desktop-portal sys-apps/xdg-desktop-portal-gtk)
    local hv=""
    hv="$(portageq best_version / gui-libs/xdg-desktop-portal-hyprland 2>/dev/null || true)"
    if [[ -n "$hv" ]]; then
        pkgs+=(gui-libs/xdg-desktop-portal-hyprland)
    else
        warn "hyproverlay не включён — Hyprland portal пропущен."
        warn "Включи: eselect repository enable hyproverlay && emaint sync -r hyproverlay"
    fi
    pkg_install "${pkgs[@]}" || {
        warn "Часть portal-пакетов не установилась."
        return 1
    }

    local cfg="$HOME/.config/xdg-desktop-portal/portals.conf"
    mkdir -p "$(dirname "$cfg")" || return 1
    if [[ -f "$cfg" ]]; then
        cp -a "$cfg" "$cfg.bak.$(date +%Y%m%d-%H%M%S)" || true
    fi
    cat > "$cfg" <<'EOF'
[preferred]
default=hyprland;gtk
org.freedesktop.impl.portal.FileChooser=gtk
org.freedesktop.impl.portal.Screenshot=hyprland
org.freedesktop.impl.portal.ScreenCast=hyprland
org.freedesktop.impl.portal.GlobalShortcuts=hyprland
org.freedesktop.impl.portal.InputCapture=hyprland
EOF
    ok "XDG portal config: $cfg"

    if has dbus-update-activation-environment; then
        dbus-update-activation-environment HYPRLAND_INSTANCE_SIGNATURE \
            XDG_CURRENT_DESKTOP XDG_SESSION_TYPE WAYLAND_DISPLAY 2>/dev/null || true
    fi
    pkill -f '^/usr/libexec/xdg-desktop-portal$' 2>/dev/null || true
    pkill -f '^/usr/libexec/xdg-desktop-portal-gtk$' 2>/dev/null || true
    pkill -f '^/usr/libexec/xdg-desktop-portal-hyprland$' 2>/dev/null || true
    ok "XDG Desktop Portal готов. Перезапусти приложение/сессию."
}

# ---- Adaptive setup ----------------------------------------------------------

action_adaptive_setup() {
    detect_system
    local gpu="" before="" after="" lap
    (( HAS_NVIDIA )) && gpu+="NVIDIA "
    (( HAS_AMD )) && gpu+="AMD "
    (( HAS_INTEL )) && gpu+="Intel "
    [[ "$IS_LAPTOP" == 1 ]] && lap="да" || lap="нет"
    echo -e "${BOLD}${CYAN}╭─ Адаптивная настройка ───────────────────────────────╮${NC}"
    info "GPU: ${gpu:-не определён} | Ноутбук: $lap | Init: $INIT_SYSTEM"
    info "VIDEO_CARDS: ${VIDEO_CARDS:-не задан} | Бинарный репозиторий: $([[ "$HAS_BINREPO" == 1 ]] && echo да || echo нет)"
    echo -e "${CYAN}╰──────────────────────────────────────────────────────╯${NC}"

    before="$VIDEO_CARDS"

    if [[ "$HAS_BINREPO" != 1 ]]; then
        if confirm "Включить официальный бинарный репозиторий Gentoo? (Рекомендуется)"; then
            ensure_binrepo || warn "Не удалось включить binrepo."
        fi
    else
        ok "Бинарный репозиторий уже включён."
    fi

    if (( HAS_NVIDIA )); then
        if (( ! NVIDIA_INSTALLED )); then
            if confirm "Обнаружена NVIDIA. Установить x11-drivers/nvidia-drivers? (Рекомендуется)"; then
                ensure_sudo || true
                video_cards_add nvidia || warn "Не удалось обновить VIDEO_CARDS."
                pkg_install x11-drivers/nvidia-drivers || warn "NVIDIA drivers не установились."
            fi
        else
            ok "NVIDIA drivers уже установлены."
        fi
        if ! grep -q 'nvidia-drm.modeset=1' /proc/cmdline 2>/dev/null; then
            warn "Для Wayland проверь параметр ядра: nvidia-drm.modeset=1"
        fi
    fi

    if (( HAS_AMD )); then
        if [[ "$VIDEO_CARDS" != *amdgpu* || "$VIDEO_CARDS" != *radeonsi* ]]; then
            if confirm "Настроить AMD: VIDEO_CARDS=\"amdgpu radeonsi\"? (Рекомендуется)"; then
                video_cards_add amdgpu || true
                video_cards_add radeonsi || true
            fi
        else
            ok "AMD VIDEO_CARDS уже настроены (amdgpu radeonsi)."
        fi
    fi
    if (( HAS_INTEL )); then
        if [[ "$VIDEO_CARDS" != *intel* ]]; then
            if confirm "Настроить Intel: добавить VIDEO_CARDS=intel? (Рекомендуется)"; then
                video_cards_add intel || true
            fi
        else
            ok "Intel VIDEO_CARDS уже настроены."
        fi
    fi

    after="$(portageq envvar VIDEO_CARDS 2>/dev/null || true)"
    if [[ "$before" != "$after" ]]; then
        if confirm "VIDEO_CARDS изменился. Пересобрать Mesa сейчас? (Рекомендуется)"; then
            ensure_sudo && pkg_install media-libs/mesa || warn "Mesa не пересобралась."
        else
            info "Позже: emerge -1 media-libs/mesa"
        fi
    fi

    if (( HAS_BLUETOOTH )) && (( ! BLUEZ_INSTALLED )); then
        if confirm "Обнаружен Bluetooth. Установить и включить BlueZ? (Рекомендуется)"; then
            ensure_sudo && pkg_install net-wireless/bluez || warn "BlueZ не установился."
            detect_system
            if (( BLUEZ_INSTALLED )); then enable_bluetooth || warn "Не удалось запустить Bluetooth."; fi
        fi
    elif (( HAS_BLUETOOTH )); then
        ok "BlueZ уже установлен."
    fi

    if (( ! PIPEWIRE_INSTALLED )); then
        if confirm "Установить PipeWire + WirePlumber? (Рекомендуется)"; then
            ensure_sudo && pkg_install media-video/pipewire media-video/wireplumber || warn "PipeWire не установился."
            if [[ "$INIT_SYSTEM" == "systemd" ]]; then
                systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
            fi
        fi
    else
        ok "PipeWire уже установлен."
    fi

    ok "Адаптивная настройка завершена."
}

# ---- Media / messengers ------------------------------------------------------

action_install_media_apps() {
    ensure_sudo || return 1
    info "Ставлю Spotify, Telegram и Vesktop…"
    pkg_install media-sound/spotify net-im/telegram-desktop-bin net-im/vesktop-bin || {
        warn "Часть пакетов не установилась — проверь вывод emerge выше."
        return 1
    }
    ok "Spotify, Telegram и Vesktop установлены."
}

ensure_spicetify() {
    local exe="$HOME/.spicetify/spicetify" tmp
    [[ -x "$exe" ]] && { mkdir -p "$HOME/.local/bin"; ln -sf "$exe" "$HOME/.local/bin/spicetify" 2>/dev/null || true; return 0; }
    has spicetify && return 0
    has curl || { err "curl не найден — нужен для установки Spicetify."; return 1; }
    info "Spicetify CLI не найден — скачиваю…"
    tmp="$(mktemp /tmp/spicetify-install.XXXXXX)" || return 1
    curl -fsSL https://raw.githubusercontent.com/spicetify/cli/master/install.sh -o "$tmp" || {
        rm -f "$tmp"
        err "Не удалось скачать установщик Spicetify."
        return 1
    }
    sh "$tmp" || { rm -f "$tmp"; err "Установка Spicetify не удалась."; return 1; }
    rm -f "$tmp"
    [[ -x "$HOME/.spicetify/spicetify" ]] || { err "Spicetify не появился в ~/.spicetify."; return 1; }
    mkdir -p "$HOME/.local/bin"
    ln -sf "$HOME/.spicetify/spicetify" "$HOME/.local/bin/spicetify" 2>/dev/null || true
    ok "Spicetify CLI установлен."
}

action_fix_spicetify() {
    local user spicetify
    ensure_spicetify || return 1
    user="$(id -un)"
    spicetify="$HOME/.spicetify/spicetify"
    [[ -x "$spicetify" ]] || spicetify="$(command -v spicetify 2>/dev/null || true)"
    [[ -n "$spicetify" ]] || { err "Spicetify не найден (~/.spicetify/spicetify)."; return 1; }
    [[ -d /opt/spotify ]] || { err "Spotify не установлен в /opt/spotify."; return 1; }

    ensure_sudo || return 1
    if has setfacl; then
        sudo setfacl -R -m "u:${user}:rwX" /opt/spotify || return 1
        sudo setfacl -R -d -m "u:${user}:rwX" /opt/spotify || return 1
        ok "ACL на /opt/spotify выданы пользователю $user."
    else
        sudo chown -R "$user:$user" /opt/spotify || return 1
        ok "Владелец /opt/spotify изменён на $user."
    fi

    info "Применяю Spicetify (Spotify лучше полностью закрыть)…"
    "$spicetify" backup apply || return 1
    ok "Spicetify применён. Перезапусти Spotify."
}

# ---- Fonts ------------------------------------------------------------------

install_fe31_fallback() {
    local src="$PAYLOAD_DIR/fonts/$FE31_FALLBACK_NAME"
    local dst_dir="$HOME/.local/share/fonts"
    local dst="$dst_dir/$FE31_FALLBACK_NAME"

    [[ -f "$src" ]] || { err "Не найден fallback-шрифт: $src"; return 1; }
    mkdir -p "$dst_dir" || return 1
    if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
        ok "FE31 fallback уже установлен: $dst"
        return 0
    fi
    install -m644 "$src" "$dst" || return 1
    ok "FE31 fallback установлен: $dst"
}

action_install_sober_fonts() {
    local sober_data="${SOBER_DATA:-$HOME/.var/app/org.vinegarhq.Sober/data/sober}"
    local apk="$sober_data/packages/x86_64/com.roblox.client/base.apk"
    local builder="$PAYLOAD_DIR/fonts/build_sober_fonts.py"

    if [[ ! -f "$apk" ]]; then
        info "Sober/Roblox не найден — шрифты для полей ввода Sober пропущены."
        return 0
    fi
    has python3 || { warn "python3 не найден — нельзя собрать шрифты Sober."; return 1; }
    [[ -f "$builder" ]] || { err "Не найден скрипт сборки шрифтов Sober: $builder"; return 1; }

    ensure_sudo || return 1
    info "Ставлю fontTools для сборки шрифтов Sober…"
    pkg_install dev-python/fonttools || {
        warn "Не удалось установить dev-python/fonttools."
        return 1
    }
    info "Добавляю кириллицу в Builder Sans (поля ввода Sober)…"
    python3 "$builder" --sober-data "$sober_data" || {
        err "Сборка шрифтов Sober не удалась."
        return 1
    }
    ok "Шрифты Sober установлены. Полностью перезапусти Sober."
}

action_install_fonts() {
    ensure_sudo || return 1
    info "Ставлю шрифты для символов, эмодзи и иконок…"
    pkg_install "${GENTOO_FONT_PACKAGES[@]}" || {
        warn "Часть базовых шрифтовых пакетов не установилась — проверь вывод emerge выше."
    }
    pkg_install "${GENTOO_FONT_EXTRAS[@]}" || {
        warn "Часть дополнительных шрифтов (corefonts/Font Awesome/Nerd Font) пропущена."
    }
    install_fe31_fallback || return 1

    if has fc-cache; then
        fc-cache -f >/dev/null 2>&1 || warn "fc-cache завершился с ошибкой."
    fi

    if fc-list ':charset=fe31' 2>/dev/null | grep -q .; then
        ok "Разделитель U+FE31 (FE31 Fallback) доступен fontconfig."
    else
        warn "FE31 Fallback установлен, но fontconfig его пока не видит — перезапусти сессию."
    fi

    if [[ -f "$HOME/.var/app/org.vinegarhq.Sober/data/sober/packages/x86_64/com.roblox.client/base.apk" ]]; then
        if confirm "Также добавить кириллицу в поля ввода Sober?"; then
            action_install_sober_fonts || warn "Шрифты Sober не установлены."
        fi
    fi

    ok "Шрифты готовы. Перезапусти Vesktop (и Sober, если он был запущен)."
}

# ---- Serpantinum ------------------------------------------------------------

action_install_serpantinum_presets() {
    resolve_configs || return 1
    local src="$CONFIGS_DIR/themes"
    local dst="$THEME_DIR"
    [[ -d "$src" ]] || { warn "Пресеты не найдены: $src"; return 1; }
    mkdir -p "$dst" || return 1
    local n=0 f
    for f in "$src"/*.json; do
        [[ -f "$f" ]] || continue
        cp -f "$f" "$dst/" || return 1
        n=$((n + 1))
    done
    ok "Скопировано пресетов Serpantinum: $n → $dst"
    warn "Некоторые пресеты содержат settings.display.monitors.eDP-2.enabled=false —"
    warn "если после применения пропадёт встроенный экран, включи его в настройках дисплея."
}

action_configure_serpantinum_apps() {
    has serpantinum || { warn "CLI serpantinum не найден — пропускаю настройку приложений."; return 0; }
    has python3 || { warn "python3 не найден — пропускаю настройку приложений."; return 0; }

    # User override for Serpantinum's built-in `fish` app: it writes the same
    # fish colors plus tide prompt colors generated from the Material You palette.
    local payload="$SCRIPT_DIR/gentoo/payload/serpantinum/fish"
    local fish_dst="$HOME/.config/serpantinum/matugen/apps/fish"
    if has fish && [[ -d "$payload" ]]; then
        mkdir -p "$fish_dst" || return 1
        cp -f "$payload/app.json" "$fish_dst/app.json" || return 1
        cp -f "$payload/serpantinum.fish" "$fish_dst/serpantinum.fish" || return 1
        info "Установлен Serpantinum-шаблон fish/tide."
    fi

    local cur new
    cur="$(serpantinum config get theme.apps 2>/dev/null || true)"
    new="$(python3 - "$cur" <<'PY'
import json, sys
raw = (sys.argv[1] or "").strip()
try:
    apps = json.loads(raw) if raw else ["gtk", "qt", "kitty"]
except Exception:
    apps = ["gtk", "qt", "kitty"]
if not isinstance(apps, list):
    apps = ["gtk", "qt", "kitty"]
for app in ("ghostty", "fish"):
    if app not in apps:
        apps.append(app)
print(json.dumps(apps))
PY
)" || { warn "Не удалось обновить theme.apps."; return 1; }
    serpantinum config set theme.apps "$new" >/dev/null 2>&1 || {
        warn "Не удалось записать theme.apps через CLI Serpantinum."
        return 1
    }

    local helper="" app
    helper="$(find "$HOME/.local/share/serpantinum/versions" -path '*/scripts/theming/apptheme.py' -type f 2>/dev/null | sort -V | tail -1)"
    if [[ -n "$helper" ]]; then
        for app in ghostty fish; do
            QS_SETTINGS="${XDG_CONFIG_HOME:-$HOME/.config}/serpantinum/settings.json" \
            QS_STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum" \
            python3 "$helper" apply --only "$app" --force >/dev/null 2>&1 || true
        done
    fi
    ok "Ghostty и tide добавлены в темизацию Serpantinum."
}

# Backwards-compatible name for the previous action.
action_enable_serpantinum_ghostty() { action_configure_serpantinum_apps "$@"; }

action_install_serpantinum() {
    ensure_sudo || return 1
    if is_interactive; then
        confirm "Запустить официальный установщик Serpantinum?" || return 1
    fi
    info "Serpantinum: официальный установщик (install.serpantinum.dev)…"
    if [[ -r /dev/tty ]]; then
        bash -c 'curl -fsSL https://install.serpantinum.dev | bash' < /dev/tty || {
            err "Установщик Serpantinum завершился с ошибкой."
            return 1
        }
    else
        bash -c 'curl -fsSL https://install.serpantinum.dev | bash' || {
            err "Установщик Serpantinum завершился с ошибкой."
            return 1
        }
    fi
    ok "Serpantinum установлен."
    action_install_serpantinum_presets || true
    action_configure_serpantinum_apps || true
}

# ---- Menus ------------------------------------------------------------------

action_gentoo_full() {
    action_adaptive_setup || true
    action_install_gentoo_essentials || true
    action_install_fonts || true
    action_install_portals || true
    action_install_fish || true
    action_install_neovim lazyvim-stylish || true
    action_install_flatpak || true
    action_install_fetch || true
    action_install_serpantinum || true
    action_apply_gentoo_configs || true
    ok "Gentoo full setup завершён."
}

action_gentoo_menu() {
    while true; do
        menu_select "Gentoo Multitool · действия" \
            "1|🚀 Полная установка (утилиты + fish + nvim + flatpak + Serpantinum + fetch)" \
            "2|📦 Базовые утилиты Gentoo" \
            "3|🐟 Fish + плагины" \
            "4|📝 Neovim + LazyVim preset" \
            "5|📦 Flatpak + Flathub" \
            "6|🎨 Установить Serpantinum + темы ghostty/tide" \
            "7|💾 Сохранить текущий пресет Serpantinum" \
            "8|📥 Скопировать пресеты из репозитория" \
            "9|🧩 Применить конфиги fish/Neovim" \
            "10|🗃  Бэкап конфигов" \
            "11|♻️  Восстановить бэкап" \
            "12|🩺 Doctor / диагностика" \
            "13|⬆️  Обновить систему (emaint + @world)" \
            "14|🌀 3D fetch (areofyl/fetch)" \
            "15|📋 Аудит системы" \
            "16|🎵 Spotify + Telegram + Vesktop" \
            "17|🧩 Spicetify: скачать CLI + ACL + применить" \
            "18|🧠 Адаптивная настройка (GPU, binrepo, Bluetooth, PipeWire)" \
            "19|🌐 XDG Desktop Portal (Hyprland + GTK)" \
            "20|🔤 Шрифты (символы, эмодзи, иконки + FE31)" \
            "21|🎮 Sober: кириллица в полях ввода" \
            "0|🚪 Выход" || return 0
        case "$MENU_CHOICE" in
            1) action_gentoo_full; pause ;;
            2) action_install_gentoo_essentials; pause ;;
            3) action_install_fish; pause ;;
            4) action_install_neovim lazyvim-stylish; pause ;;
            5) action_install_flatpak; pause ;;
            6) action_install_serpantinum; pause ;;
            7) action_save_serpantinum_preset; pause ;;
            8) action_install_serpantinum_presets; pause ;;
            9) action_apply_gentoo_configs; pause ;;
            10) action_backup_configs; pause ;;
            11) action_restore_configs; pause ;;
            12) action_doctor; pause ;;
            13) ensure_sudo && pkg_update; pause ;;
            14) action_install_fetch; pause ;;
            15) audit; pause ;;
            16) action_install_media_apps; pause ;;
            17) action_fix_spicetify; pause ;;
            18) action_adaptive_setup; pause ;;
            19) action_install_portals; pause ;;
            20) action_install_fonts; pause ;;
            21) action_install_sober_fonts; pause ;;
            0) return 0 ;;
        esac
    done
}
