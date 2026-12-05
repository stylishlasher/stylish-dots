#!/usr/bin/env bash
# Shared helpers for the standalone Gentoo multitool.
# This file intentionally lives outside modules/ so the signed Arch bundle
# (bundle.sha256) stays untouched and verifiable.

: "${REPO_SLUG:=stylishlasher/stylish-dots}"
: "${REPO_BRANCH:=main}"
: "${CONFIG_TARBALL:=https://codeload.github.com/${REPO_SLUG}/tar.gz/refs/heads/${REPO_BRANCH}}"
: "${SERPANTINUM_STATE_DIR:=${XDG_STATE_HOME:-$HOME/.local/state}/serpantinum}"
: "${THEME_DIR:=$SERPANTINUM_STATE_DIR/presets}"
: "${LOG_FILE:=${XDG_STATE_HOME:-$HOME/.local/state}/gentoo_multitool.log}"
: "${FISH_PLUGINS:=jorgebucaran/fisher IlanCosman/tide PatrickF1/fzf.fish jethrokuan/z jorgebucaran/autopair.fish franciscolourenco/done edc/bass jorgebucaran/nvm.fish jhillyerd/plugin-git nickeb96/puffer-fish}"
: "${BACKUP_DIR:=${XDG_STATE_HOME:-$HOME/.local/state}/gentoo-multitool/backups}"
: "${VERSION:=1.1.0}"
export REPO_SLUG REPO_BRANCH CONFIG_TARBALL SERPANTINUM_STATE_DIR THEME_DIR LOG_FILE FISH_PLUGINS BACKUP_DIR VERSION

WORK_DIR=""
SUDO_KEEPALIVE_PID=""
MENU_CHOICE=""
LAST_BACKUP=""

if [[ -t 1 ]]; then
    RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'
    CYAN=$'\033[0;36m'; BOLD=$'\033[1m'; NC=$'\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; CYAN=''; BOLD=''; NC=''
fi

mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true

log()  { printf '%s  %s\n' "$(date '+%F %T')" "$*" >> "$LOG_FILE" 2>/dev/null || true; }
info() { echo -e "${CYAN}$*${NC}"; log "INFO  $*"; }
warn() { echo -e "${YELLOW}$*${NC}"; log "WARN  $*"; }
err()  { echo -e "${RED}[✗] $*${NC}" >&2; log "ERROR $*"; }
ok()   { echo -e "${GREEN}[✓] $*${NC}"; log "OK    $*"; }
has()  { command -v "$1" &>/dev/null; }
pause(){ echo; read -rp "${YELLOW}Нажми Enter…${NC}" _ || true; }
is_interactive(){ [[ -t 0 && -t 1 ]]; }
confirm(){ [[ "${ASSUME_YES:-0}" == "1" ]] && return 0; local ans=""; read -rp "${YELLOW}$1 [y/N]: ${NC}" ans || return 1; [[ "$ans" =~ ^[YyДдDd]$ ]]; }

cleanup() {
    [[ -n "$SUDO_KEEPALIVE_PID" ]] && kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
    [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]] && rm -rf "$WORK_DIR"
    return 0
}
trap cleanup EXIT INT TERM

ensure_sudo() {
    if [[ $EUID -eq 0 ]]; then err "Запусти мультитул от обычного пользователя, не от root."; return 1; fi
    has sudo || { err "sudo не найден."; return 1; }
    sudo -v || return 1
    if [[ -z "$SUDO_KEEPALIVE_PID" ]]; then
        ( while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done ) 2>/dev/null &
        SUDO_KEEPALIVE_PID=$!
    fi
}

ensure_work_dir() {
    [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]] || WORK_DIR="$(mktemp -d /tmp/stylish-gentoo.XXXXXX)"
}

resolve_configs() {
    local c
    for c in "${SCRIPT_DIR:-}/config" "$PWD/config"; do
        [[ -n "$c" && -d "$c" ]] && { CONFIGS_DIR="$c"; return 0; }
    done
    ensure_work_dir
    local tar="$WORK_DIR/repo.tar.gz"
    info "Скачиваю конфиги репозитория…"
    curl -fsSL "$CONFIG_TARBALL" -o "$tar" || { err "Не удалось скачать конфиги."; return 1; }
    mkdir -p "$WORK_DIR/repo"
    tar -xzf "$tar" -C "$WORK_DIR/repo" --strip-components=1 || { err "Не удалось распаковать конфиги."; return 1; }
    CONFIGS_DIR="$WORK_DIR/repo/config"
    [[ -d "$CONFIGS_DIR" ]]
}

stash_dir() {
    local dst="$1"
    [[ -e "$dst" || -L "$dst" ]] || return 0
    local bk="${dst}.bak.$(date +%Y%m%d-%H%M%S)"
    local n=0
    while [[ -e "$bk" || -L "$bk" ]]; do n=$((n+1)); bk="${dst}.bak.$(date +%Y%m%d-%H%M%S).$n"; done
    mv "$dst" "$bk" || { err "Не удалось сделать бэкап: $dst"; return 1; }
    info "Бэкап: $bk"
}

normalize_paths() {
    local target="$1"
    [[ -d "$target" ]] || return 0
    while IFS= read -r -d '' f; do
        sed -i "s#/home/[^/\"' ]*#${HOME}#g" "$f" 2>/dev/null || true
    done < <(find "$target" -type f -size -2M -print0 2>/dev/null)
}

menu_select() {
    local title="$1"; shift
    local -a items=("$@")
    local i k v c
    while true; do
        echo
        echo -e "${BOLD}${CYAN}== $title ==${NC}"
        for i in "${items[@]}"; do
            k="${i%%|*}"; v="${i#*|}"
            echo -e "  ${GREEN}${k})${NC} $v"
        done
        read -rp "${CYAN}Выбор: ${NC}" c || return 1
        for i in "${items[@]}"; do
            k="${i%%|*}"
            [[ "$c" == "$k" ]] && { MENU_CHOICE="$c"; return 0; }
        done
        warn "Неверный выбор."
    done
}

# ---- Portage helpers --------------------------------------------------------

gentoo_atom() {
    local p="$1"
    case "$p" in
        */*) printf '%s' "$p"; return 0 ;;
    esac
    case "$p" in
        fish) echo app-shells/fish ;;
        neovim|nvim) echo app-editors/neovim ;;
        flatpak) echo sys-apps/flatpak ;;
        git) echo dev-vcs/git ;;
        curl) echo net-misc/curl ;;
        wget) echo net-misc/wget ;;
        unzip) echo app-arch/unzip ;;
        zip) echo app-arch/zip ;;
        tar) echo app-arch/tar ;;
        htop) echo sys-process/htop ;;
        fastfetch) echo app-misc/fastfetch ;;
        wl-clipboard) echo gui-apps/wl-clipboard ;;
        mpv) echo media-video/mpv ;;
        gpu-screen-recorder|gpu-screen-recorder-ui) echo media-video/gpu-screen-recorder ;;
        sddm) echo x11-misc/sddm ;;
        bibata-cursor-theme|bibata-cursor-theme-bin) echo x11-themes/bibata-xcursors ;;
        xarchiver) echo app-arch/xarchiver ;;
        7zip|p7zip) echo app-arch/7zip ;;
        zstd) echo app-arch/zstd ;;
        xz-utils) echo app-arch/xz-utils ;;
        bzip2) echo app-arch/bzip2 ;;
        base-devel|build-essential) echo dev-build/make ;;
        ripgrep) echo sys-apps/ripgrep ;;
        fd) echo sys-apps/fd ;;
        fzf) echo app-shells/fzf ;;
        zoxide) echo app-shells/zoxide ;;
        bat) echo sys-apps/bat ;;
        eza) echo sys-apps/eza ;;
        btop) echo sys-process/btop ;;
        lazygit) echo dev-vcs/lazygit ;;
        yazi) echo app-misc/yazi ;;
        ghostty) echo gui-terms/ghostty ;;
        tree-sitter-cli) echo dev-util/tree-sitter-cli ;;
        qtmultimedia) echo dev-qt/qtmultimedia ;;
        quickshell) echo gui-apps/quickshell ;;
        matugen) echo x11-misc/matugen ;;
        pipewire) echo media-video/pipewire ;;
        wireplumber) echo media-video/wireplumber ;;
        *) printf '%s' "$p" ;;
    esac
}

pkg_is_installed() {
    portageq has_version / "$(gentoo_atom "$1")" >/dev/null 2>&1
}

pkg_install() {
    local -a pkgs=("$@")
    (( ${#pkgs[@]} )) || return 0
    local -a atoms=() p binflags=()
    for p in "${pkgs[@]}"; do atoms+=("$(gentoo_atom "$p")"); done
    # Prefer a configured binary host; otherwise --getbinpkg would error on
    # systems without binrepos.conf.
    if [[ -s /etc/portage/binrepos.conf ]] || [[ -n "$(portageq envvar BINHOST 2>/dev/null || true)" ]]; then
        binflags=(--getbinpkg --usepkg)
    else
        binflags=(--usepkg)
    fi
    # --autounmask-continue accepts required ~amd64 keywords / USE changes
    # automatically.
    sudo emerge --ask=n "${binflags[@]}" \
        --autounmask=y --autounmask-write=y --autounmask-continue=y \
        "${atoms[@]}"
}

pkg_update() {
    sudo emaint sync -a || return 1
    sudo emerge -uDN --ask=n @world
}

# ---- Misc -------------------------------------------------------------------

audit() {
    echo -e "${BOLD}== Аудит системы ==${NC}"
    echo "Host: $(hostname 2>/dev/null || echo unknown)"
    if [[ -f /etc/os-release ]]; then . /etc/os-release; echo "OS: ${PRETTY_NAME:-unknown}"; fi
    echo "Kernel: $(uname -r)"
    echo "Disk:"; df -h / | tail -1
    echo "Mem:"; free -h | awk '/Mem:/ {print $3 "/" $2}'
    has emerge && echo "Portage pkgs: $(find /var/db/pkg -mindepth 2 -maxdepth 2 -type d 2>/dev/null | wc -l)"
    has flatpak && echo "Flatpak: $(flatpak list --app 2>/dev/null | wc -l) apps"
    has ghostty && echo "Ghostty: $(ghostty +version 2>/dev/null | awk '/- version:/ {print $3; exit}')"
    has serpantinum && echo "Serpantinum: $(serpantinum --version 2>/dev/null | head -1)"
}

banner() {
    local host pkgs
    host="$(hostname 2>/dev/null || echo gentoo)"
    pkgs="?"
    has emerge && pkgs="$(find /var/db/pkg -mindepth 2 -maxdepth 2 -type d 2>/dev/null | wc -l)"
    printf '%s\n' \
        "${CYAN}${BOLD}  ╭──────────────────────────────────────────────────────╮${NC}" \
        "${CYAN}${BOLD}  │  GENTOO MULTITOOL  ·  stylish-dots  ·  v${VERSION}         │${NC}" \
        "${CYAN}  │  emerge · fish · neovim · ghostty · Serpantinum       │${NC}" \
        "${CYAN}  ╰──────────────────────────────────────────────────────╯${NC}" \
        "   ${BOLD}Host:${NC} $host   ${BOLD}Kernel:${NC} $(uname -r)   ${BOLD}Portage:${NC} $pkgs pkg"
}

doctor() {
    local okc=0 warnc=0 failc=0 c apps avail
    echo -e "${BOLD}${CYAN}╭─ Doctor ──────────────────────────────────────────────╮${NC}"
    _doc_ok()   { printf "  ${GREEN}✓${NC} %-15s %s\n" "$1" "${2:-}"; okc=$((okc + 1)); }
    _doc_warn() { printf "  ${YELLOW}⚠${NC} %-15s %s\n" "$1" "${2:-}"; warnc=$((warnc + 1)); }
    _doc_bad()  { printf "  ${RED}✗${NC} %-15s %s\n" "$1" "${2:-}"; failc=$((failc + 1)); }

    for c in emerge portageq git fish nvim ghostty flatpak serpantinum fastfetch; do
        if has "$c"; then _doc_ok "$c" "$(command -v "$c")"; else _doc_warn "$c" "не найден"; fi
    done
    if has fetch; then _doc_ok fetch "$(fetch --version 2>/dev/null | head -1)"; else _doc_warn fetch "3D fetch не установлен"; fi

    [[ -s /etc/portage/binrepos.conf ]] && _doc_ok binhost "/etc/portage/binrepos.conf" || _doc_warn binhost "не настроен"
    [[ -f "$HOME/.config/ghostty/themes/serpantinum" ]] && _doc_ok ghostty-theme "сгенерирована" || _doc_warn ghostty-theme "нет темы"
    [[ -f "$HOME/.config/fish/conf.d/serpantinum.fish" ]] && _doc_ok tide-theme "сгенерирована" || _doc_warn tide-theme "нет темы"

    if has serpantinumd && serpantinumd status >/dev/null 2>&1; then
        _doc_ok serpantinumd "запущен"
    else
        _doc_warn serpantinumd "не запущен"
    fi

    if has serpantinum; then
        apps="$(serpantinum config get theme.apps 2>/dev/null || true)"
        if [[ "$apps" == *ghostty* && "$apps" == *fish* ]]; then
            _doc_ok theme-apps "ghostty + fish включены"
        else
            _doc_warn theme-apps "ghostty/fish не включены"
        fi
    fi

    avail="$(df -h / | awk 'NR==2 {print $4}')"
    _doc_ok disk "свободно $avail"

    echo -e "${CYAN}╰──────────────────────────────────────────────────────╯${NC}"
    echo -e "  ${GREEN}OK: $okc${NC}   ${YELLOW}WARN: $warnc${NC}   ${RED}FAIL: $failc${NC}"
    (( failc == 0 ))
}

backup_configs() {
    local ts archive p
    ts="$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR" || return 1
    archive="$BACKUP_DIR/$ts.tar.gz"
    local -a paths=(.config/fish .config/nvim .config/ghostty .config/fastfetch \
        .config/serpantinum/settings.json .config/serpantinum/matugen \
        .local/state/serpantinum/presets)
    local -a existing=()
    for p in "${paths[@]}"; do
        [[ -e "$HOME/$p" || -L "$HOME/$p" ]] && existing+=("$p")
    done
    (( ${#existing[@]} )) || { warn "Нечего бэкапить."; return 1; }
    tar -czf "$archive" -C "$HOME" "${existing[@]}" || { err "Не удалось создать бэкап."; return 1; }
    LAST_BACKUP="$archive"
    ok "Бэкап создан: $archive"
}

restore_configs() {
    local archive="${1:-}" f
    if [[ -z "$archive" ]]; then
        local -a items=() files=()
        local i=1
        while IFS= read -r f; do
            files+=("$f")
            items+=("$i|$(basename "$f")")
            i=$((i + 1))
        done < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.tar.gz' -printf '%p\n' 2>/dev/null | sort -r)
        (( ${#items[@]} )) || { warn "Бэкапов нет: $BACKUP_DIR"; return 1; }
        menu_select "Восстановить бэкап" "${items[@]}" || return 0
        archive="${files[$((MENU_CHOICE - 1))]}"
    fi
    [[ -f "$archive" ]] || { err "Файл не найден: $archive"; return 1; }
    confirm "Восстановить $archive поверх текущих конфигов?" || return 1
    tar -xzf "$archive" -C "$HOME" || { err "Не удалось восстановить."; return 1; }
    ok "Восстановлено: $archive"
}
