#!/usr/bin/env bash

DOTFILES_PROFILE="${DOTFILES_PROFILE:-end-4}"
NVIM_PRESET="${NVIM_PRESET:-lazyvim-stylish}"

DOTFILES_UPSTREAM_CLONE_DEPTH="${DOTFILES_UPSTREAM_CLONE_DEPTH:-1}"

dotfiles_profile_name() {
    case "$1" in
        stylish-dots) t profile_stylish ;;
        end-4) t profile_end4 ;;
        end4pc) t profile_end4pc ;;
        glyphrice) t profile_glyphrice ;;
        caelestia) t profile_caelestia ;;
        serpantinum) t profile_serpantinum ;;
        mango) t profile_mango ;;
        macshell) echo "MacShell" ;;
        darkshadowshell) echo "DarkShadowShell" ;;
        stylishshell) echo "StylishShell" ;;
        *) echo "$1" ;;
    esac
}

dotfiles_repo_url() {
    case "$1" in
        end-4) echo "https://github.com/end-4/dots-hyprland.git" ;;
        end4pc) echo "https://github.com/end-4/dots-hyprland.git" ;;
        glyphrice) echo "https://github.com/Nebelung-cloud/glyph-rice.git" ;;
        caelestia) echo "https://github.com/caelestia-dots/caelestia.git" ;;
        mango) echo "https://github.com/stylishlasher/stylish-dots.git" ;;
        serpantinum) echo "https://github.com/Serpantinum/dots-hyprland.git" ;;
        *) return 1 ;;
    esac
}

dotfiles_repo_ref() {
    case "$1" in
        end-4) echo "main" ;;
        end4pc) echo "main" ;;
        glyphrice) echo "main" ;;
        caelestia) echo "main" ;;
        mango) echo "${REPO_BRANCH:-main}" ;;
        serpantinum) echo "main" ;;
        *) echo "main" ;;
    esac
}

dotfiles_backup_targets() {
    local profile="$1"
    case "$profile" in
        end-4)
            printf '%s
'                 "$HOME/.config/hypr/custom"                 "$HOME/.config/hypr/hyprland"                 "$HOME/.config/hypr/hyprland.lua"                 "$HOME/.config/hypr/hyprland.conf"                 "$HOME/.config/hypr/hyprland.conf.old"                 "$HOME/.config/hypr/hyprlock.conf"                 "$HOME/.config/hypr/hypridle.conf"                 "$HOME/.config/illogical-impulse/config.json"                 "$HOME/.config/environment.d/10-cursor.conf"                 "$HOME/.config/gtk-3.0/settings.ini"                 "$HOME/.config/gtk-4.0/settings.ini"                 "$HOME/.icons/default/index.theme" ;;
        caelestia)
            printf '%s
'                 "$HOME/.config/caelestia"                 "$HOME/.config/quickshell/caelestia"                 "$HOME/.local/state/caelestia" ;;
        mango)
            printf '%s
'                 "$HOME/.config/mango"                 "$HOME/.config/waybar"                 "$HOME/.config/foot"                 "$HOME/.config/fuzzel"                 "$HOME/.config/mako"                 "$HOME/.config/matugen"                 "$HOME/.local/bin/mango-settings" ;;
        stylish-dots)
            printf '%s
'                 "$HOME/.config/fish"                 "$HOME/.config/nvim"                 "$HOME/.config/fastfetch"                 "$HOME/README.md" ;;
        serpantinum)
            printf '%s
'                 "$HOME/.local/state/serpantinum"                 "$HOME/.config/quickshell/serpantinum" ;;
        macshell)
            printf '%s
'                 "$HOME/.config/quickshell/MacShell"                 "$HOME/.config/quickshell/MacLock"                 "$HOME/.config/hypr-macshell"                 "$HOME/.local/share/macshell/MacGreeter" ;;
        darkshadowshell)
            printf '%s\n' \
                "$HOME/.config/quickshell/rice-desktop" \
                "$HOME/.config/quickshell/rice-settings" \
                "$HOME/.config/quickshell/rice-lockscreen" \
                "$HOME/.config/quickshell/rice-welcome" \
                "$HOME/.config/quickshell/hyprquickpaper" \
                "$HOME/.config/quickshell/rice-apps" \
                "$HOME/.config/quickshell/rice-scene" \
                "$HOME/.config/hypr/rice-desktop.lua" \
                "$HOME/.config/hypr/rice-dock.lua" \
                "$HOME/.config/hypr/rice-guard.lua" \
                "$HOME/.config/hypr/rice-infinite.lua" \
                "$HOME/.config/hypr/rice-keymap.lua" \
                "$HOME/.config/hypr/rice-keys.lua" \
                "$HOME/.config/hypr/rice-notify.lua" \
                "$HOME/.config/hypr/rice-rofi.lua" \
                "$HOME/.config/hypr/rice-settings.lua" \
                "$HOME/.config/hypr/rice-dashboard.lua" \
                "$HOME/.config/rice" \
                "$HOME/.local/share/rice" \
                "$HOME/.local/share/darkshadowshell" ;;
        stylishshell)
            printf '%s\n' \
                "$HOME/.config/quickshell/StylishShell" \
                "$HOME/.config/stylishshell" \
                "$HOME/.local/share/stylishshell" \
                "$HOME/.local/bin/stylishshell" \
                "$HOME/.local/bin/stylishshell-wallpaper" \
                "$HOME/.local/bin/stylishshell-matugen" ;;
        end4pc)
            printf '%s\n' \
                "$HOME/.config/hypr/custom" \
                "$HOME/.config/hypr/hyprland" \
                "$HOME/.config/hypr/hyprland.lua" \
                "$HOME/.config/hypr/hyprland.conf" \
                "$HOME/.config/hypr/hypridle.conf" \
                "$HOME/.config/illogical-impulse/config.json" \
                "$HOME/.config/quickshell/end4-pC" \
                "$HOME/.config/quickshell/ii" \
                "$HOME/.config/environment.d/10-cursor.conf" \
                "$HOME/.config/gtk-3.0/settings.ini" \
                "$HOME/.config/gtk-4.0/settings.ini" \
                "$HOME/.icons/default/index.theme" ;;
        glyphrice)
            printf '%s\n' \
                "$HOME/.config/hypr" \
                "$HOME/.config/quickshell/glyph" \
                "$HOME/.config/quickshell/rice" \
                "$HOME/.config/kitty" \
                "$HOME/.config/qtengine" \
                "$HOME/.config/starship.toml" \
                "$HOME/.config/fastfetch" \
                "$HOME/.config/btop" \
                "$HOME/.config/cava" \
                "$HOME/.config/fish/config.fish" \
                "$HOME/.config/gtk-3.0/gtk.css" \
                "$HOME/.config/gtk-4.0/gtk.css" \
                "$HOME/.local/bin/rice" \
                "$HOME/.local/share/fonts/glyph" ;;
        *) return 0 ;;
    esac
}

dotfiles_env_profiles() {
    printf '%s\n' end-4 end4pc glyphrice caelestia mango stylish-dots serpantinum macshell darkshadowshell stylishshell
}

dotfiles_backup_profile() {
    local profile="$1" tpath
    while IFS= read -r tpath; do
        [[ -n "$tpath" ]] || continue
        stash_dir "$tpath" || return 1
    done < <(dotfiles_backup_targets "$profile")
}

dotfiles_backup_for_swap() {
    local profile="$1" p tpath
    local -A seen=() own=()
    # Always backup selected profile's own targets.
    while IFS= read -r tpath; do
        [[ -n "$tpath" ]] || continue
        own["$tpath"]=1
    done < <(dotfiles_backup_targets "$profile")

    for tpath in "${!own[@]}"; do
        [[ -n "${seen[$tpath]+x}" ]] && continue
        seen[$tpath]=1
        stash_dir "$tpath" || return 1
    done

    # For other profiles, back up only paths that overlap with selected profile targets.
    # This avoids moving unrelated active configs (e.g. end-4 hyprland when installing macshell).
    for p in $(dotfiles_env_profiles); do
        [[ "$p" == "$profile" ]] && continue
        while IFS= read -r tpath; do
            [[ -n "$tpath" ]] || continue
            [[ -n "${own[$tpath]+x}" ]] || continue
            [[ -n "${seen[$tpath]+x}" ]] && continue
            seen[$tpath]=1
            stash_dir "$tpath" || return 1
        done < <(dotfiles_backup_targets "$p")
    done
}

dotfiles_clone_upstream() {
    local profile="$1" url ref dest
    url="$(dotfiles_repo_url "$profile")" || return 1
    ref="$(dotfiles_repo_ref "$profile")"
    ensure_work_dir
    dest="$WORK_DIR/upstream-$profile"
    rm -rf "$dest"
    info "$(t dotfiles_upstream_installing "$profile")" >&2
    if ! git clone --depth "$DOTFILES_UPSTREAM_CLONE_DEPTH" --recurse-submodules --shallow-submodules --branch "$ref" "$url" "$dest" >&2; then
        err "$(t dotfiles_upstream_failed "$profile")"
        return 1
    fi
    printf '%s
' "$dest"
}

dotfiles_run_end4_files() {
    local repo_dir="$1" log="${WORK_DIR:-/tmp}/upstream-end4.log"
    local installer=""
    if [[ -f "$repo_dir/setup" ]]; then installer="$repo_dir/setup"
    elif [[ -f "$repo_dir/install.sh" ]]; then installer="$repo_dir/install.sh"
    fi
    if [[ -z "$installer" ]]; then
        err "$(t dotfiles_upstream_failed end-4) (no setup/install.sh in $repo_dir)"
        return 1
    fi
    chmod +x "$installer" 2>/dev/null || true
    # Dotfiles/profile install: copy configs only, no pacman/sudo/services.
    # Multitool already made backups; --skip-backup avoids duplicate prompts/backup tree.
    local -a cmd=(bash ./setup install-files -f --skip-backup)
    info "Running: ${cmd[*]} (cwd=$repo_dir)"
    local rc=0
    if is_interactive; then
        set +e
        (cd "$repo_dir" && "${cmd[@]}") 2>&1 | tee "$log"
        rc=${PIPESTATUS[0]}
        set -e
    else
        set +e
        (cd "$repo_dir" && "${cmd[@]}") >"$log" 2>&1
        rc=$?
        set -e
        [[ $rc -eq 0 ]] && tail -n 20 "$log" || tail -n 60 "$log" >&2 || true
    fi
    if [[ $rc -ne 0 ]]; then
        err "$(t dotfiles_upstream_failed end-4) (log: $log, rc=$rc)"
        tail -n 60 "$log" >&2 || true
        return 1
    fi
    return 0
}

dotfiles_install_end4pc_shell() {
    local pcdir="$HOME/.config/quickshell/end4-pC"
    local tmp="${pcdir}.tmp"
    info "Installing pctrade/end4-pC Quickshell config..."
    rm -rf "$tmp"
    if ! git clone --depth 1 https://github.com/pctrade/end4-pC.git "$tmp" >/dev/null 2>&1; then
        err "Failed to clone pctrade/end4-pC"
        return 1
    fi
    rm -rf "$pcdir"
    mv "$tmp" "$pcdir"
    if [[ "${KEEP_II:-0}" != "1" && -d "$HOME/.config/quickshell/ii" ]]; then
        local bk="$HOME/.config-backup-end4pc-$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$bk/quickshell"
        cp -a "$HOME/.config/quickshell/ii" "$bk/quickshell/ii" 2>/dev/null || true
        rm -rf "$HOME/.config/quickshell/ii"
        info "Removed regular end-4 Quickshell config (backup: $bk)"
    fi
    ok "end4-pC config installed: $pcdir"
}

dotfiles_run_upstream_installer() {
    local profile="$1" repo_dir="$2" mode="${3:-}" log=""
    log="${WORK_DIR:-/tmp}/upstream-${profile}.log"
    case "$profile" in
        end-4)
            dotfiles_run_end4_files "$repo_dir" || return 1
            ;;
        end4pc)
            dotfiles_run_end4_files "$repo_dir" || return 1
            dotfiles_install_end4pc_shell || return 1
            ;;
        glyphrice)
            local -a cmd=(bash ./install.sh)
            if [[ "$mode" == "--dotfiles-only" ]]; then
                cmd+=(--links)
            else
                cmd+=(--with "")
            fi
            info "Running: ${cmd[*]} (cwd=$repo_dir)"
            local rc=0
            if is_interactive; then
                set +e
                (cd "$repo_dir" && "${cmd[@]}") 2>&1 | tee "$log"
                rc=${PIPESTATUS[0]}
                set -e
            else
                set +e
                (cd "$repo_dir" && "${cmd[@]}") >"$log" 2>&1
                rc=$?
                set -e
                [[ $rc -eq 0 ]] && tail -n 20 "$log" || tail -n 60 "$log" >&2 || true
            fi
            if [[ $rc -ne 0 ]]; then
                err "$(t dotfiles_upstream_failed glyphrice) (log: $log, rc=$rc)"
                tail -n 60 "$log" >&2 || true
                return 1
            fi
            ;;
        caelestia)
            # Full system install: Caelestia CLI from AUR, then upstream installer.
            if [[ "$PLATFORM" != "arch" ]]; then
                warn "$(t caelestia_arch_only)"
                info "$(t caelestia_debian_hint)"
                return 1
            fi
            require_module actions/extras.sh
            action_install_caelestia || return 1
            ;;
        serpantinum)
            warn "Serpantinum installer is external; run its official installer, then apply themes from config/themes."
            info "Example: curl -fsSL https://install.serpantinum.dev | bash"
            return 1
            ;;
        mango)
            return 0
            ;;
        *) return 1 ;;
    esac
}

dotfiles_profile_deps_arch() {
    case "$1" in
        macshell)
            printf '%s\n' quickshell hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-hyprland qt6-wayland qt6-svg qt6-shadertools qt6-multimedia-ffmpeg qt6ct pipewire wireplumber pipewire-pulse playerctl wl-clipboard cliphist grim slurp wf-recorder hyprpicker networkmanager bluez bluez-utils brightnessctl upower libnotify gvfs jq python curl rsync imagemagick ffmpeg mpvpaper awww hyprsunset inotify-tools kitty fastfetch zenity inter-font noto-fonts noto-fonts-emoji papirus-icon-theme ;;
        darkshadowshell)
            printf '%s\n' hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk hyprpolkitagent qt5-wayland qt6-wayland qt6ct quickshell qt6-multimedia waybar swaync awww cava kitty fish fastfetch nautilus matugen wf-recorder grim slurp wl-clipboard cliphist wtype libnotify xdg-user-dirs jq curl python playerctl brightnessctl pamixer imagemagick ffmpeg mpvpaper zenity networkmanager bluez bluez-utils pipewire pipewire-pulse pipewire-audio wireplumber btop cmatrix peaclock pavucontrol gnome-calendar hyprsunset upower power-profiles-daemon ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols noto-fonts noto-fonts-emoji inter-font papirus-icon-theme gnome-themes-extra adw-gtk-theme adwaita-cursors ;;
        mango)
            printf '%s\n' xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr waybar fuzzel foot fzf mako swaybg swaylock grim slurp wl-clipboard cliphist brightnessctl playerctl pavucontrol python jq matugen networkmanager bluez bluez-utils pipewire pipewire-pulse wireplumber libnotify xdg-user-dirs ;;
        stylishshell)
            printf '%s\n' quickshell hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-hyprland qt6-wayland qt6-svg qt6-shadertools qt6-multimedia-ffmpeg qt6ct pipewire wireplumber pipewire-pulse playerctl wl-clipboard cliphist grim slurp wf-recorder hyprpicker networkmanager bluez bluez-utils brightnessctl upower libnotify jq python curl rsync imagemagick ffmpeg mpvpaper awww hyprsunset matugen kitty fastfetch inter-font noto-fonts noto-fonts-emoji papirus-icon-theme ;;
        *) return 0 ;;
    esac
}

dotfiles_profile_deps_debian() {
    case "$1" in
        macshell)
            printf '%s\n' hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-hyprland qt6-wayland qt6-svg qt6-shadertools qml6-module-qtmultimedia pipewire wireplumber pipewire-pulse playerctl wl-clipboard cliphist grim slurp wf-recorder network-manager bluez brightnessctl upower libnotify-bin jq python3 curl rsync imagemagick ffmpeg zenity fonts-inter fonts-noto-core fonts-noto-color-emoji papirus-icon-theme ;;
        darkshadowshell)
            printf '%s\n' hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt6-wayland waybar sway-notification-center cava kitty fish fastfetch nautilus wf-recorder grim slurp wl-clipboard cliphist wtype libnotify-bin xdg-user-dirs jq curl python3 playerctl brightnessctl pamixer imagemagick ffmpeg zenity network-manager bluez pipewire pipewire-pulse wireplumber btop pavucontrol gnome-calendar upower power-profiles-daemon fonts-noto-core fonts-noto-color-emoji fonts-inter papirus-icon-theme ;;
        stylishshell)
            printf '%s\n' hyprland hyprlock hypridle xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-hyprland qt6-wayland qt6-svg qt6-shadertools qml6-module-qtmultimedia pipewire wireplumber pipewire-pulse playerctl wl-clipboard cliphist grim slurp wf-recorder network-manager bluez brightnessctl upower libnotify-bin jq python3 curl rsync imagemagick ffmpeg zenity fonts-inter fonts-noto-core fonts-noto-color-emoji papirus-icon-theme ;;
        *) return 0 ;;
    esac
}

dotfiles_profile_deps_critical() {
    case "$1" in
        macshell) printf '%s\n' quickshell hyprland hyprlock hypridle pipewire wireplumber ;;
        darkshadowshell) printf '%s\n' quickshell hyprland hyprlock hypridle waybar swaync pipewire wireplumber ;;
        stylishshell) printf '%s\n' quickshell hyprland hyprlock hypridle pipewire wireplumber ;;
        *) return 0 ;;
    esac
}

dotfiles_profile_deps_warn_banner() {
    local profile="$1" name
    name="$(dotfiles_profile_name "$profile")"
    echo
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo -e "${RED}${BOLD}!!  WARNING: $name MAY NOT LAUNCH WITHOUT DEPENDENCIES            !!${NC}"
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo -e "${YELLOW}Profile:${NC} $name"
    echo -e "${YELLOW}Critical deps (missing = likely broken/blank shell):${NC}"
    local c; while IFS= read -r c; do [[ -n "$c" ]] && echo -e "  ${RED}*${NC} $c"; done < <(dotfiles_profile_deps_critical "$profile")
    echo -e "${YELLOW}Also needed:${NC} Qt/Wayland modules, portals, audio, screenshots/clipboard, fonts, icons, tools."
    echo -e "${RED}${BOLD}If you skip dependency installation, the profile config will be copied but the shell may NOT start.${NC}"
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo
}

dotfiles_remove_illogical_impulse_pkgs() {
    local profile="$1"
    [[ "$PLATFORM" == "arch" ]] || return 0
    local -a pkgs=()
    mapfile -t pkgs < <(pacman -Qq 2>/dev/null | grep '^illogical-impulse-' || true)
    (( ${#pkgs[@]} )) || return 0

    echo
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo -e "${RED}${BOLD}!!  illogical-impulse packages detected (${#pkgs[@]})                         !!${NC}"
    echo -e "${RED}${BOLD}!!  These are custom deps for end-4/illogical-impulse.                !!${NC}"
    echo -e "${RED}${BOLD}!!  Keeping them may conflict or leave stale packages after switching. !!${NC}"
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    printf '  - %s
' "${pkgs[@]}"
    echo

    if ! is_interactive; then
        warn "Non-interactive: not removing illogical-impulse packages automatically."
        return 0
    fi
    if confirm "Remove these illogical-impulse packages for $profile? (recommended when leaving end-4)"; then
        ensure_sudo || return 1
        # -Rdd avoids cascading removal of system deps (networkmanager, gvfs, etc.) that meta-packages may pull.
        sudo pacman -Rdd --noconfirm "${pkgs[@]}" || {
            warn "Failed to remove some illogical-impulse packages; remove manually if needed."
            return 1
        }
        ok "Removed illogical-impulse packages"
    else
        warn "Keeping illogical-impulse packages; conflicts/stale deps may remain."
    fi
    return 0
}

dotfiles_handle_quickshell_conflict() {
    local profile="$1"
    case "$profile" in macshell|darkshadowshell|stylishshell) ;; *) return 0 ;; esac
    [[ "$PLATFORM" == "arch" ]] || return 0

    pacman -Q quickshell >/dev/null 2>&1 && return 0
    pacman -Q illogical-impulse-quickshell-git >/dev/null 2>&1 || return 0

    echo
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo -e "${RED}${BOLD}!!  quickshell conflict: illogical-impulse-quickshell-git is installed !!${NC}"
    echo -e "${RED}${BOLD}!!  It is used by end-4/illogical-impulse. Removing it may break it.  !!${NC}"
    echo -e "${RED}${BOLD}!!  MacShell/DarkShadowShell can use existing qs, but repo quickshell !!${NC}"
    echo -e "${RED}${BOLD}!!  package cannot be installed while the fork is present.            !!${NC}"
    echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
    echo
    if ! is_interactive; then
        warn "Non-interactive: keeping illogical-impulse-quickshell-git; skipping repo quickshell package."
        return 2
    fi
    if confirm "Remove illogical-impulse-quickshell-git and install repo quickshell for $profile?"; then
        ensure_sudo || return 1
        if sudo pacman -Rdd --noconfirm illogical-impulse-quickshell-git; then
            ok "Removed illogical-impulse-quickshell-git"
            return 0
        fi
        warn "Failed to remove illogical-impulse-quickshell-git"
        return 1
    fi
    warn "Keeping illogical-impulse-quickshell-git; will use existing qs and skip repo quickshell package."
    return 2
}

dotfiles_install_profile_deps() {
    local profile="$1" mode="${2:-}" force="${3:-}"
    case "$profile" in macshell|darkshadowshell|stylishshell|mango) ;; *) return 0 ;; esac

    if [[ "${SKIP_PROFILE_DEPS:-0}" == "1" || "${DOTFILES_SKIP_DEPS:-0}" == "1" ]]; then
        dotfiles_profile_deps_warn_banner "$profile"
        warn "Skipping dependency install for $profile (SKIP_PROFILE_DEPS/DOTFILES_SKIP_DEPS=1). Shell may not launch."
        return 0
    fi

    local -a pkgs=()
    case "$PLATFORM" in
        arch) mapfile -t pkgs < <(dotfiles_profile_deps_arch "$profile") ;;
        debian) mapfile -t pkgs < <(dotfiles_profile_deps_debian "$profile") ;;
        *)
            dotfiles_profile_deps_warn_banner "$profile"
            warn "Auto dependency install not supported for platform: $PLATFORM. Install dependencies manually."
            return 0
            ;;
    esac
    (( ${#pkgs[@]} )) || return 0

    dotfiles_profile_deps_warn_banner "$profile"
    info "Auto-install can install ${#pkgs[@]} packages for $profile ($PLATFORM, best-effort)."

    if is_interactive && [[ "$force" != "--force" && "${DOTFILES_FORCE_DEPS:-0}" != "1" ]]; then
        local ans=""
        echo -e "${BOLD}${YELLOW}Install dependencies now? [Y/n]${NC}"
        echo -e "${RED}Choose 'n' only if you know deps are already installed. Without them $profile may NOT launch.${NC}"
        read -rp "> " ans || ans="y"
        if [[ "$ans" =~ ^[Nn]$ ]]; then
            echo
            echo -e "${RED}${BOLD}*** YOU CHOSE TO SKIP DEPENDENCIES ***${NC}"
            echo -e "${RED}${BOLD}*** $profile CONFIG WILL BE APPLIED, BUT IT MAY NOT LAUNCH ***${NC}"
            echo -e "${RED}${BOLD}*** Install missing packages manually before logging in. ***${NC}"
            echo
            if confirm "Continue WITHOUT dependency installation?"; then
                warn "Proceeding without dependency installation for $profile."
                return 0
            fi
            info "Dependency installation accepted."
        fi
    elif [[ "$force" == "--force" || "${DOTFILES_FORCE_DEPS:-0}" == "1" ]]; then
        info "Dependency installation confirmed."
    else
        info "Non-interactive mode: installing dependencies automatically."
    fi

    ensure_sudo || { warn "Cannot get sudo; skipping dependency install. $profile may not launch."; return 0; }

    # end-4/illogical-impulse custom packages/fork can conflict when switching shells.
    dotfiles_remove_illogical_impulse_pkgs "$profile" || warn "Could not clean all illogical-impulse packages"
    local qs_conflict=0
    dotfiles_handle_quickshell_conflict "$profile" || qs_conflict=$?

    info "Installing dependencies for $profile (${#pkgs[@]} packages)..."
    local -a failed=() missing_critical=()
    local p
    for p in "${pkgs[@]}"; do
        if [[ "$p" == "quickshell" && "$qs_conflict" -eq 2 ]]; then
            warn "Skipping repo quickshell package due to illogical-impulse-quickshell-git conflict."
            continue
        fi
        pkg_install "$p" || failed+=("$p")
    done
    if (( ${#failed[@]} )); then
        warn "Some dependencies were not installed for $profile: ${failed[*]}"
    fi
    local c cmd
    while IFS= read -r c; do
        [[ -n "$c" ]] || continue
        cmd="$c"
        [[ "$c" == "quickshell" ]] && cmd="qs"
        if command -v "$cmd" >/dev/null 2>&1 || pkg_is_installed "$c" >/dev/null 2>&1; then
            continue
        fi
        # illogical-impulse-quickshell-git provides qs; acceptable if present
        if [[ "$c" == "quickshell" ]] && pacman -Q illogical-impulse-quickshell-git >/dev/null 2>&1; then
            warn "Using illogical-impulse-quickshell-git (qs present). Repo quickshell not installed due to conflict."
            continue
        fi
        missing_critical+=("$c")
    done < <(dotfiles_profile_deps_critical "$profile")
    if (( ${#missing_critical[@]} )); then
        echo
        echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
        echo -e "${RED}${BOLD}!! CRITICAL DEPENDENCIES STILL MISSING: ${missing_critical[*]}${NC}"
        echo -e "${RED}${BOLD}!! $profile WILL LIKELY NOT LAUNCH UNTIL THESE ARE INSTALLED.${NC}"
        echo -e "${RED}${BOLD}!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!${NC}"
        warn "Install missing critical deps manually, then relogin/reload."
        return 1
    fi
    ok "Dependencies installed for $profile"
    return 0
}


dotfiles_ensure_end4_quickshell() {
    local end4_dir="${1:-}"
    [[ "$PLATFORM" == "arch" ]] || return 0
    pacman -Q illogical-impulse-quickshell-git >/dev/null 2>&1 && return 0

    # A manually built/installed fork is fine even without the pacman package.
    if command -v qs >/dev/null 2>&1 && ! pacman -Q quickshell >/dev/null 2>&1; then
        return 0
    fi

    # The AUR package was removed; end-4 ships its own pinned PKGBUILD.
    local pkgdir="" tmp=""
    if [[ -n "$end4_dir" && -d "$end4_dir/sdata/dist-arch/illogical-impulse-quickshell-git" ]]; then
        pkgdir="$end4_dir/sdata/dist-arch/illogical-impulse-quickshell-git"
    else
        tmp="$(mktemp -d /tmp/end4-quickshell.XXXXXX)" || return 1
        if ! git clone --depth 1 https://github.com/end-4/dots-hyprland.git "$tmp/end-4" >/dev/null 2>&1; then
            warn "Failed to clone end-4 for its bundled Quickshell PKGBUILD"
            rm -rf "$tmp"; return 1
        fi
        pkgdir="$tmp/end-4/sdata/dist-arch/illogical-impulse-quickshell-git"
    fi

    if [[ ! -f "$pkgdir/PKGBUILD" ]]; then
        warn "end-4 Quickshell PKGBUILD not found in $pkgdir"
        [[ -n "$tmp" ]] && rm -rf "$tmp"
        return 1
    fi

    info "end-4 needs its pinned Quickshell build; building illogical-impulse-quickshell-git (Qt 6.12)..."
    ensure_sudo || { [[ -n "$tmp" ]] && rm -rf "$tmp"; return 1; }

    if pacman -Q quickshell >/dev/null 2>&1; then
        warn "Repo quickshell conflicts with end-4's build; removing it first."
        sudo pacman -Rdd --noconfirm quickshell || warn "Failed to remove repo quickshell; continuing."
    fi

    # Build in a writable copy: the clone may live in a read-only/reused work dir.
    local build="$pkgdir"
    if [[ -n "$end4_dir" ]]; then
        build="$(mktemp -d /tmp/end4-qs-build.XXXXXX)" || return 1
        cp -a "$pkgdir/." "$build/" || { rm -rf "$build"; return 1; }
    fi
    local rc=0
    (cd "$build" && makepkg -Afsi --noconfirm) || rc=$?
    [[ -n "$tmp" && "$build" == "$pkgdir" ]] || rm -rf "$build"
    [[ -n "$tmp" ]] && rm -rf "$tmp"
    if [[ $rc -ne 0 ]]; then
        warn "Failed to build/install end-4 Quickshell (rc=$rc)"
        return 1
    fi
    ok "Installed illogical-impulse-quickshell-git from end-4's PKGBUILD"
    return 0
}
dotfiles_apply_profile_config() {
    local profile="$1"
    resolve_configs || return 1
    case "$profile" in
        end-4) apply_end4_config ;;
        end4pc)
            if [[ -f "$CONFIGS_DIR/end4pc/install.sh" ]]; then
                bash "$CONFIGS_DIR/end4pc/install.sh" || return 1
            else
                warn "end4-pC config payload not found in $CONFIGS_DIR/end4pc"
                return 1
            fi
            ;;
        glyphrice)
            if [[ -f "$CONFIGS_DIR/glyphrice/install.sh" ]]; then
                bash "$CONFIGS_DIR/glyphrice/install.sh" || return 1
            fi
            return 0
            ;;
        mango) action_apply_mango ;;
        stylish-dots) action_apply_stylish "$NVIM_PRESET" ;;
        caelestia)
            if [[ -f "$CONFIGS_DIR/caelestia/install.sh" ]]; then
                bash "$CONFIGS_DIR/caelestia/install.sh" || return 1
            else
                warn "Caelestia config payload not found in $CONFIGS_DIR/caelestia"
                return 1
            fi
            ;;
        serpantinum)
            # Themes/presets only; upstream installer is separate.
            if [[ -d "$CONFIGS_DIR/themes" ]]; then info "Serpantinum themes available in $CONFIGS_DIR/themes"; fi
            return 0
            ;;
        macshell)
            if [[ -f "$CONFIGS_DIR/macshell/install.sh" ]]; then
                bash "$CONFIGS_DIR/macshell/install.sh" || return 1
            else
                warn "MacShell config payload not found in $CONFIGS_DIR/macshell"
                return 1
            fi
            ;;
        darkshadowshell)
            if [[ -f "$CONFIGS_DIR/darkshadowshell/install.sh" ]]; then
                bash "$CONFIGS_DIR/darkshadowshell/install.sh" || return 1
            else
                warn "DarkShadowShell config payload not found in $CONFIGS_DIR/darkshadowshell"
                return 1
            fi
            ;;
        stylishshell)
            if [[ -f "$CONFIGS_DIR/stylishshell/install.sh" ]]; then
                bash "$CONFIGS_DIR/stylishshell/install.sh" || return 1
            else
                warn "StylishShell config payload not found in $CONFIGS_DIR/stylishshell"
                return 1
            fi
            ;;
        *) err "Unknown profile: $profile"; return 1 ;;
    esac
}

dotfiles_end4_post_install_fix() {
    # Upstream install-files may rewrite hyprland/custom/keybinds; keep launcher scripts and sane defaults.
    local hl="$HOME/.config/hypr/hyprland"
    local launcher="$hl/scripts/launch_first_available.sh"
    if [[ ! -x "$launcher" && -f "$launcher" ]]; then chmod +x "$launcher" 2>/dev/null || true; fi
    if command -v hyprctl >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1 || true
    fi
}

action_install_dotfiles_profile() {
    local profile="${1:-$DOTFILES_PROFILE}"
    local assume_yes="${2:-}"
    local mode="${3:-}" # --dotfiles-only: configs only, no package/system installers
    local name repo_dir=""
    name="$(dotfiles_profile_name "$profile")"

    case "$profile" in
        stylish-dots|end-4|end4pc|glyphrice|caelestia|serpantinum|mango|macshell|darkshadowshell|stylishshell) ;;
        *) err "Unknown profile: $profile"; return 1 ;;
    esac

    if [[ "$profile" == "serpantinum" ]]; then
        warn "Serpantinum installer is external; run its official installer, then apply themes from config/themes."
        info "Example: curl -fsSL https://install.serpantinum.dev | bash"
        return 1
    fi
    if [[ "$profile" == "caelestia" && "$PLATFORM" != "arch" ]]; then
        warn "$(t caelestia_arch_only)"
        info "$(t caelestia_debian_hint)"
        return 1
    fi

    if is_interactive && [[ "$assume_yes" != "--yes" ]]; then
        warn "$(t dotfiles_backup_note)"
        if [[ "$profile" == "macshell" || "$profile" == "darkshadowshell" || "$profile" == "stylishshell" ]]; then
            echo -e "${YELLOW}${BOLD}Notice:${NC} $name installs its own Quickshell config and Hyprland helper files."
            echo -e "${YELLOW}It will backup only its own targets and overlapping paths, not your whole end-4/illogical-impulse setup.${NC}"
            echo -e "${YELLOW}If you use illogical-impulse-quickshell-git, installer can ask to replace it with repo quickshell because they conflict.${NC}"
        else
            warn "Upstream installer may modify Hyprland/session config; backup/rollback is available."
        fi
        confirm "$(t dotfiles_swap_confirm "$name")" || return 1
    fi

    if [[ "$mode" != "--dotfiles-only" ]]; then
        dotfiles_install_profile_deps "$profile" "$mode" || warn "Dependency install had issues for $profile"
    else
        case "$profile" in
            macshell|darkshadowshell|stylishshell)
                if is_interactive; then
                    dotfiles_profile_deps_warn_banner "$profile"
                    echo -e "${RED}${BOLD}Dotfiles-only mode skips packages, but $profile needs dependencies to launch.${NC}"
                    if confirm "Install required dependencies now? (recommended)"; then
                        dotfiles_install_profile_deps "$profile" "$mode" --force || warn "Dependency install had issues for $profile"
                    else
                        echo
                        echo -e "${RED}${BOLD}**********************************************************************${NC}"
                        echo -e "${RED}${BOLD}*  DEPENDENCIES NOT INSTALLED - $profile MAY NOT LAUNCH             *${NC}"
                        echo -e "${RED}${BOLD}*  Config files will be applied, but missing packages can cause       *${NC}"
                        echo -e "${RED}${BOLD}*  a blank screen, missing shell, or startup failure.                 *${NC}"
                        echo -e "${RED}${BOLD}**********************************************************************${NC}"
                        echo
                        warn "Continuing without dependencies for $profile."
                    fi
                else
                    dotfiles_profile_deps_warn_banner "$profile"
                    warn "Dotfiles-only non-interactive: dependencies not installed for $profile; it may not launch."
                fi
                ;;
        esac
    fi
    dotfiles_backup_for_swap "$profile" || return 1

    case "$profile" in
        stylish-dots)
            action_apply_stylish "$NVIM_PRESET" || return 1
            ;;
        mango|macshell|darkshadowshell|stylishshell)
            dotfiles_apply_profile_config "$profile" || return 1
            ;;
        end-4|caelestia)
            if [[ "$mode" == "--dotfiles-only" ]]; then
                info "Dotfiles-only: skipping upstream/system installer for $profile; applying local config."
                if [[ "$profile" == "end-4" ]]; then
                    dotfiles_ensure_end4_quickshell || warn "Failed to restore end-4 quickshell dependency"
                fi
                dotfiles_apply_profile_config "$profile" || { err "$(t dotfiles_upstream_failed "$profile")"; return 1; }
            else
                if ! repo_dir="$(dotfiles_clone_upstream "$profile")"; then
                    err "$(t dotfiles_upstream_failed "$profile")"
                    return 1
                fi
                if ! dotfiles_run_upstream_installer "$profile" "$repo_dir" "$mode"; then
                    return 1
                fi
                if [[ "$profile" == "end-4" ]]; then
                    ok "$(t dotfiles_upstream_installed "$profile")"
                    dotfiles_ensure_end4_quickshell "$repo_dir" || warn "Failed to restore end-4 quickshell dependency"
                fi
                dotfiles_apply_profile_config "$profile" || warn "$(t dotfiles_upstream_failed "$profile")"
            fi
            [[ "$profile" == "end-4" ]] && dotfiles_end4_post_install_fix || true
            ;;
        end4pc)
            if ! repo_dir="$(dotfiles_clone_upstream end4pc)"; then
                err "$(t dotfiles_upstream_failed end4pc)"
                return 1
            fi
            if ! dotfiles_run_upstream_installer end4pc "$repo_dir" "$mode"; then
                return 1
            fi
            dotfiles_ensure_end4_quickshell "$repo_dir" || warn "Failed to restore end-4 quickshell dependency"
            dotfiles_apply_profile_config end4pc || warn "$(t dotfiles_upstream_failed end4pc)"
            dotfiles_end4_post_install_fix || true
            ;;
        glyphrice)
            if ! repo_dir="$(dotfiles_clone_upstream glyphrice)"; then
                err "$(t dotfiles_upstream_failed glyphrice)"
                return 1
            fi
            if ! dotfiles_run_upstream_installer glyphrice "$repo_dir" "$mode"; then
                return 1
            fi
            dotfiles_apply_profile_config glyphrice || warn "$(t dotfiles_upstream_failed glyphrice)"
            ;;
    esac

    ok "$(t dotfiles_config_applied "$name")"
    ok "$(t dotfiles_swap_done "$name")"
}

apply_mango_config() {
    # Prefer the live checkout in ~/stylish-dots (pull it first), so
    # dotfiles-only installs use the repo's MangoWC files instead of a
    # possibly stale multitool cache.
    local repo="${MANGO_REPO_DIR:-$HOME/stylish-dots}"
    if [[ -d "$repo/config/mango" ]]; then
        if [[ -d "$repo/.git" ]]; then
            git -C "$repo" pull --ff-only --quiet || warn "MangoWC: git pull failed, using $repo as-is"
        else
            git clone --depth 1 https://github.com/stylishlasher/stylish-dots.git "$repo" || {
                warn "MangoWC: clone failed, falling back to the multitool cache"
                repo=""
            }
        fi
        if [[ -n "$repo" && -f "$repo/config/mango/install.sh" ]]; then
            bash "$repo/config/mango/install.sh"
            return $?
        fi
    fi

    resolve_configs || return 1
    if [[ -f "$CONFIGS_DIR/mango/install.sh" ]]; then
        bash "$CONFIGS_DIR/mango/install.sh"
        return $?
    fi
    err "MangoWC config not found ($CONFIGS_DIR/mango/install.sh)"; return 1
}

action_apply_end4() { apply_end4_config "$@"; }

apply_end4_config() {
    resolve_configs || return 1
    if [[ -f "$CONFIGS_DIR/end4/install.sh" ]]; then
        bash "$CONFIGS_DIR/end4/install.sh"
        return $?
    fi
    err "end-4 config not found ($CONFIGS_DIR/end4/install.sh)"; return 1
}

apply_stylish_kitty_config() {
    resolve_configs || return 1
    local src="$CONFIGS_DIR/kitty/kitty.conf" dst="$HOME/.config/kitty/kitty.conf"
    [[ -f "$src" ]] || return 0
    stash_dir "$HOME/.config/kitty"; mkdir -p "$HOME/.config/kitty"
    cp -a "$src" "$dst"
    ok "Kitty config applied"
}

apply_stylish_configs_only() {
    local nvim_choice="${1:-3}"
    require_module actions/fish.sh
    has fish && { apply_fish_config || warn "fish config not applied"; } || warn "$(t fish_missing)"
    apply_stylish_kitty_config || warn "kitty config not applied"
    if [[ "$nvim_choice" != "3" ]]; then
        require_module actions/neovim.sh
        local preset="lazyvim-stylish"; [[ "$nvim_choice" == "2" ]] && preset="super-easy-casual"
        apply_nvim_config "$preset" || warn "nvim config not applied"
    fi
}

action_apply_stylish() { apply_stylish_configs "$@"; }
action_apply_stylish_configs_only() { apply_stylish_configs_only "$@"; }

apply_stylish_configs() {
    local preset="${1-$NVIM_PRESET}"
    require_module actions/fish.sh
    require_module actions/neovim.sh
    require_module actions/fetches.sh
    apply_fish_config || warn "fish config not applied"
    apply_stylish_kitty_config || warn "kitty config not applied"
    action_build_rust_fetches || warn "Rust fetches not built"
    install_fish_plugins || true
    [[ -z "$preset" ]] || apply_nvim_config "$preset" || warn "nvim config not applied"
}

action_apply_mango() { apply_mango_config; }
