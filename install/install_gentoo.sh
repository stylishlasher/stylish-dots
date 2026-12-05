#!/usr/bin/env bash
# ==============================================================================
# GENTOO MULTITOOL — bootstrap
# ==============================================================================
# Клонирует/обновляет репозиторий и запускает gentoo_multitool.sh.
#
# Быстрый запуск:
#   curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash
#
# Полная установка без меню:
#   curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash -s -- -f
#
# Обновить кэш и запустить:
#   bash install/install_gentoo.sh --refresh
# ==============================================================================
set -euo pipefail

REPO_SLUG="${REPO_SLUG:-stylishlasher/stylish-dots}"
REPO_BRANCH="${REPO_BRANCH:-main}"
REPO_URL="https://github.com/${REPO_SLUG}.git"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/gentoo-multitool"

if [[ -t 2 ]]; then
    C=$'\033[0;36m'; G=$'\033[0;32m'; Y=$'\033[1;33m'; R=$'\033[0;31m'; B=$'\033[1m'; N=$'\033[0m'
else
    C=''; G=''; Y=''; R=''; B=''; N=''
fi
say()  { printf '%s\n' "${C}$*${N}" >&2; }
ok()   { printf '%s\n' "${G}$*${N}" >&2; }
warn() { printf '%s\n' "${Y}$*${N}" >&2; }
die()  { printf '%s\n' "${R}$*${N}" >&2; exit 1; }

ensure_git() {
    command -v git >/dev/null 2>&1 && return 0
    say "git не найден — устанавливаю dev-vcs/git…"
    if command -v sudo >/dev/null 2>&1; then
        sudo emerge --ask=n --usepkg dev-vcs/git || die "Не удалось установить git."
    else
        die "Нет git и sudo. Установи dev-vcs/git вручную."
    fi
}

banner() {
    printf '%s' "${B}${C}" >&2
    cat >&2 <<'ASCII'
  ╔═══════════════════════════════════════════════╗
  ║          G E N T O O   M U L T I T O O L      ║
  ║      установка · настройка · Serpantinum      ║
  ╚═══════════════════════════════════════════════╝
ASCII
    printf '%s' "${N}" >&2
    echo >&2
}

[[ "$(uname -s)" == "Linux" ]] || die "Скрипт предназначен для Linux."
[[ $EUID -ne 0 ]] || die "Запусти от обычного пользователя, не от root."
command -v emerge >/dev/null 2>&1 || die "emerge не найден — нужен Gentoo (или совместимый дистрибутив)."
command -v curl   >/dev/null 2>&1 || die "curl не найден — установи net-misc/curl."
ensure_git

banner
export STYLISH_BOOTSTRAPPED=1

REFRESH=0
ARGS=()
for a in "$@"; do
    if [[ "$a" == "--refresh" ]]; then REFRESH=1; else ARGS+=("$a"); fi
done
if (( ${#ARGS[@]} )); then set -- "${ARGS[@]}"; else set --; fi

# Используем локальную копию репозитория, если bootstrap запускают из него.
LOCAL_DIR=""
SELF="${BASH_SOURCE[0]:-}"
if [[ -n "$SELF" && -f "$SELF" ]]; then
    self_dir="$(cd -- "$(dirname -- "$SELF")" && pwd -P)"
    for cand in "$self_dir" "$self_dir/.."; do
        if [[ -f "$cand/gentoo_multitool.sh" && -f "$cand/gentoo/lib.sh" && -f "$cand/gentoo/actions.sh" ]]; then
            LOCAL_DIR="$(cd -- "$cand" && pwd -P)"
            break
        fi
    done
fi

if [[ -n "$LOCAL_DIR" ]]; then
    say "Использую локальную копию: $LOCAL_DIR"
    MULTITOOL="$LOCAL_DIR/gentoo_multitool.sh"
else
    if [[ "$REFRESH" == "1" ]]; then
        rm -rf "$INSTALL_DIR"
    fi
    if [[ -d "$INSTALL_DIR/.git" ]]; then
        say "Обновляю $INSTALL_DIR…"
        git -C "$INSTALL_DIR" fetch --depth 1 origin "$REPO_BRANCH"
        git -C "$INSTALL_DIR" reset --hard "origin/$REPO_BRANCH"
    else
        say "Клонирую ${REPO_SLUG} в $INSTALL_DIR…"
        rm -rf "$INSTALL_DIR"
        mkdir -p "$(dirname "$INSTALL_DIR")"
        git clone --depth 1 --branch "$REPO_BRANCH" "$REPO_URL" "$INSTALL_DIR"
    fi
    MULTITOOL="$INSTALL_DIR/gentoo_multitool.sh"
fi

[[ -f "$MULTITOOL" ]] || die "Не найден $MULTITOOL"
chmod +x "$MULTITOOL" 2>/dev/null || true
ok "Мультитул готов: $MULTITOOL"
echo >&2

if [[ -t 0 ]]; then
    bash "$MULTITOOL" "$@"
elif { : < /dev/tty; } 2>/dev/null; then
    bash "$MULTITOOL" "$@" < /dev/tty
elif (( $# )); then
    bash "$MULTITOOL" "$@"
else
    warn "Интерактивный ввод недоступен — запускаю в текущем режиме."
    bash "$MULTITOOL" "$@"
fi
