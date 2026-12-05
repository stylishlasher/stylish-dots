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
)

FETCH_SRC="${FETCH_SRC:-$HOME/src/fetch}"
FETCH_REPO="${FETCH_REPO:-https://github.com/areofyl/fetch.git}"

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
    action_install_gentoo_essentials || true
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
        menu_select "Gentoo Multitool" \
            "1|Полная установка (утилиты + fish + nvim + flatpak + Serpantinum)" \
            "2|Базовые утилиты Gentoo" \
            "3|Fish + плагины" \
            "4|Neovim + LazyVim preset" \
            "5|Flatpak + Flathub" \
            "6|Установить Serpantinum + пресеты + ghostty/tide-темы" \
            "7|Скопировать пресеты Serpantinum" \
            "8|Применить конфиги fish/Neovim из репозитория" \
            "9|Аудит системы" \
            "10|Обновить систему (emaint + @world)" \
            "11|3D fetch (areofyl/fetch): сборка и установка" \
            "0|Выход" || return 0
        case "$MENU_CHOICE" in
            1) action_gentoo_full; pause ;;
            2) action_install_gentoo_essentials; pause ;;
            3) action_install_fish; pause ;;
            4) action_install_neovim lazyvim-stylish; pause ;;
            5) action_install_flatpak; pause ;;
            6) action_install_serpantinum; pause ;;
            7) action_install_serpantinum_presets; pause ;;
            8) action_apply_gentoo_configs; pause ;;
            9) audit; pause ;;
            10) ensure_sudo && pkg_update; pause ;;
            11) action_install_fetch; pause ;;
            0) return 0 ;;
        esac
    done
}
