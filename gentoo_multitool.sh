#!/usr/bin/env bash
# Gentoo launcher for the stylish-dots multitool.
# Self-contained: uses gentoo/lib.sh + gentoo/actions.sh, so the signed
# modules/ bundle used by the Arch installer is not modified.
set -uo pipefail
if [[ "${STYLISH_BOOTSTRAPPED:-}" != "1" ]]; then
    printf '%s\n' \
        "Прямой запуск мультитула отключён — используй bootstrap:" \
        "  curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash" >&2
    exit 1
fi

TOOL_NAME="Gentoo Multitool v1"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LIB="$SCRIPT_DIR/gentoo/lib.sh"
ACTIONS="$SCRIPT_DIR/gentoo/actions.sh"

# Fallback for a partially downloaded checkout: fetch the Gentoo libraries.
if [[ ! -f "$LIB" || ! -f "$ACTIONS" ]]; then
    mkdir -p "$SCRIPT_DIR/gentoo"
    curl -fsSL "https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/gentoo/lib.sh" -o "$LIB" || exit 1
    curl -fsSL "https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/gentoo/actions.sh" -o "$ACTIONS" || exit 1
fi

# shellcheck disable=SC1090
source "$LIB"
# shellcheck disable=SC1090
source "$ACTIONS"

show_help() {
    cat <<EOF
${BOLD}${TOOL_NAME}${NC}
  -h, --help   Показать эту справку
  -a, --audit  Быстрый аудит системы
  -f, --full   Полная установка без меню
Без опций открывается интерактивное меню.

Bootstrap:
  curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash
EOF
}

gentoo_multitool_main() {
    case "${1:-}" in
        -h|--help) show_help; exit 0 ;;
        -a|--audit) audit; exit 0 ;;
        -f|--full) action_gentoo_full; exit 0 ;;
        "")
            if [[ ! -t 0 ]]; then
                warn "Интерактивный ввод недоступен."
                show_help
                exit 1
            fi
            action_gentoo_menu
            ;;
        *) err "Неизвестная опция: $1"; show_help; exit 1 ;;
    esac
}

gentoo_multitool_main "$@"
