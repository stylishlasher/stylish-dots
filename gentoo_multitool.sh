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

TOOL_NAME="Gentoo Multitool"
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
${BOLD}${TOOL_NAME} v${VERSION}${NC} — установка и обслуживание Gentoo

Использование:
  gentoo_multitool.sh [опции]

Опции:
  -h, --help              Эта справка
  -V, --version           Версия
  -y, --yes               Не спрашивать подтверждения
  -f, --full              Полная адаптивная установка без меню
  -a, --audit             Аудит системы
  -d, --doctor            Диагностика (что установлено / что сломано)
      --adaptive          Адаптивная настройка GPU/binrepo/Bluetooth/PipeWire
      --portals           XDG Desktop Portal (Hyprland + GTK)
  -b, --backup            Бэкап fish/nvim/ghostty/fastfetch/Serpantinum
  -r, --restore [FILE]    Восстановить бэкап (или выбрать из списка)
      --fetch             Собрать и установить areofyl/fetch
      --media             Spotify + Telegram + Vesktop
      --spicetify         Скачать/обновить Spicetify, выдать ACL и применить
      --fonts             Шрифты: символы/эмодзи/иконки + FE31 (+ Sober)
      --sober-fonts       Кириллица для полей ввода Sober
      --save-preset [NAME] Сохранить текущий пресет Serpantinum в ~

Примеры:
  gentoo_multitool.sh --doctor
  gentoo_multitool.sh --backup
  gentoo_multitool.sh --restore
  gentoo_multitool.sh --save-preset "Lislash Current"
  gentoo_multitool.sh --full --yes

Bootstrap:
  curl -fsSL https://raw.githubusercontent.com/stylishlasher/stylish-dots/main/install/install_gentoo.sh | bash
EOF
}

ASSUME_YES=0
ARGS=()
while (( $# )); do
    case "$1" in
        -y|--yes) ASSUME_YES=1; shift ;;
        *) ARGS+=("$1"); shift ;;
    esac
done
set -- "${ARGS[@]:-}"
export ASSUME_YES

case "${1:-}" in
    -h|--help) show_help; exit 0 ;;
    -V|--version) echo "${TOOL_NAME} v${VERSION}"; exit 0 ;;
    -a|--audit) audit; exit $? ;;
    -d|--doctor) doctor; exit $? ;;
    -b|--backup) backup_configs; exit $? ;;
    -r|--restore) restore_configs "${2:-}"; exit $? ;;
    -f|--full) action_gentoo_full; exit $? ;;
    --adaptive) action_adaptive_setup; exit $? ;;
    --portals) action_install_portals; exit $? ;;
    --fetch) action_install_fetch; exit $? ;;
    --media) action_install_media_apps; exit $? ;;
    --spicetify) action_fix_spicetify; exit $? ;;
    --fonts) action_install_fonts; exit $? ;;
    --sober-fonts) action_install_sober_fonts; exit $? ;;
    --save-preset) action_save_serpantinum_preset "${2:-}"; exit $? ;;
    "")
        if [[ ! -t 0 ]]; then
            warn "Интерактивный ввод недоступен."
            show_help
            exit 1
        fi
        banner
        action_gentoo_menu
        ;;
    *) err "Неизвестная опция: $1"; show_help; exit 1 ;;
esac
