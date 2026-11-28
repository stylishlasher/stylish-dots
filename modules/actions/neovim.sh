#!/usr/bin/env bash

NVIM_PRESET="${NVIM_PRESET:-lazyvim-stylish}"

apply_nvim_config() {
    resolve_configs || return 1
    local preset="${1:-$NVIM_PRESET}" src=""
    case "$preset" in
        lazyvim-stylish)
            [[ -d "$CONFIGS_DIR/nvim-presets/lazyvim-stylish" ]] && src="$CONFIGS_DIR/nvim-presets/lazyvim-stylish"
            [[ -z "$src" && -d "$CONFIGS_DIR/nvim" ]] && src="$CONFIGS_DIR/nvim"
            ;;
        super-easy-casual) src="$CONFIGS_DIR/nvim-presets/super-easy-casual" ;;
        *) src="$CONFIGS_DIR/nvim-presets/$preset" ;;
    esac
    [[ -d "$src" ]] || { err "Nvim preset not found: $preset"; return 1; }
    local dst="$HOME/.config/nvim"; stash_dir "$dst"; mkdir -p "$dst"
    cp -a "$src/." "$dst/"; normalize_paths "$dst"
    if [[ "$preset" == "lazyvim-stylish" ]]; then
        ensure_lazyvim_runtime || true
    fi
    ok "$(t nvim_preset_applied "$preset")"
}

ensure_lazyvim_runtime() {
    command -v nvim >/dev/null 2>&1 || return 0
    local lazy_dir="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/lazy.nvim"
    if [[ ! -d "$lazy_dir" ]]; then
        info "Installing LazyVim/lazy.nvim runtime..."
        git clone --filter=blob:none https://github.com/folke/lazy.nvim.git --branch=stable "$lazy_dir" || warn "lazy.nvim bootstrap failed"
    fi
    nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || warn "LazyVim plugin sync failed (run :Lazy sync in nvim)"
}

action_install_neovim() {
    ensure_sudo || return 1
    case "$PLATFORM" in
        arch) pkg_install neovim wl-clipboard git ;;
        debian) pkg_install neovim wl-clipboard git || pkg_install neovim git ;;
    esac
    apply_nvim_config "${1:-$NVIM_PRESET}" || true
    [[ "${1:-$NVIM_PRESET}" == "lazyvim-stylish" ]] && ensure_lazyvim_runtime || true
    ok "$(t nvim_ready)"
}

action_neovim_menu() {
    require_module lib/menu.sh
    menu_select "Neovim" \
        "1|$(t nvim_old)" \
        "2|$(t nvim_recommended)" \
        "0|$(t menu_back)" || return 0
    case "$MENU_CHOICE" in
        1) action_install_neovim super-easy-casual ;;
        2) action_install_neovim lazyvim-stylish ;;
    esac
}
