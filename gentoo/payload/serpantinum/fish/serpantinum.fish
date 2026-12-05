status is-interactive; or return

set -g fish_color_normal {{colors.on_surface.default.hex_stripped}}
set -g fish_color_command {{colors.primary.default.hex_stripped}}
set -g fish_color_keyword {{colors.primary.default.hex_stripped}}
set -g fish_color_quote {{colors.tertiary.default.hex_stripped}}
set -g fish_color_redirection {{colors.secondary.default.hex_stripped}}
set -g fish_color_end {{colors.secondary.default.hex_stripped}}
set -g fish_color_error {{colors.error.default.hex_stripped}}
set -g fish_color_param {{colors.on_surface.default.hex_stripped}}
set -g fish_color_option {{colors.secondary_fixed_dim.default.hex_stripped}}
set -g fish_color_valid_path --underline
set -g fish_color_comment {{colors.outline.default.hex_stripped}} --italics
set -g fish_color_operator {{colors.tertiary_fixed_dim.default.hex_stripped}}
set -g fish_color_escape {{colors.secondary_fixed_dim.default.hex_stripped}}
set -g fish_color_autosuggestion {{colors.outline.default.hex_stripped}}
set -g fish_color_cancel {{colors.error.default.hex_stripped}}
set -g fish_color_selection {{colors.on_secondary_container.default.hex_stripped}} --background={{colors.secondary_container.default.hex_stripped}}
set -g fish_color_search_match --background={{colors.secondary_container.default.hex_stripped}}
set -g fish_color_history_current --bold
set -g fish_color_host {{colors.secondary.default.hex_stripped}}
set -g fish_color_host_remote {{colors.tertiary.default.hex_stripped}}
set -g fish_color_user {{colors.primary.default.hex_stripped}}
set -g fish_color_cwd {{colors.primary.default.hex_stripped}}
set -g fish_color_cwd_root {{colors.error.default.hex_stripped}}
set -g fish_color_status {{colors.error.default.hex_stripped}}
set -g fish_pager_color_progress {{colors.on_surface_variant.default.hex_stripped}}
set -g fish_pager_color_prefix {{colors.primary.default.hex_stripped}} --bold
set -g fish_pager_color_completion {{colors.on_surface.default.hex_stripped}}
set -g fish_pager_color_description {{colors.outline.default.hex_stripped}}
set -g fish_pager_color_selected_background --background={{colors.secondary_container.default.hex_stripped}}

# ---- tide prompt colors (generated from the Serpantinum palette) ----
set -g tide_pwd_color_dirs {{colors.primary.default.hex_stripped}}
set -g tide_pwd_color_anchors {{colors.primary.default.hex_stripped}}
set -g tide_pwd_color_truncated_dirs {{colors.outline.default.hex_stripped}}
set -g tide_git_color_branch {{colors.secondary.default.hex_stripped}}
set -g tide_git_color_dirty {{colors.tertiary.default.hex_stripped}}
set -g tide_git_color_conflicted {{colors.error.default.hex_stripped}}
set -g tide_git_color_operation {{colors.error.default.hex_stripped}}
set -g tide_git_color_staged {{colors.tertiary.default.hex_stripped}}
set -g tide_git_color_stash {{colors.secondary.default.hex_stripped}}
set -g tide_git_color_untracked {{colors.secondary_fixed_dim.default.hex_stripped}}
set -g tide_git_color_upstream {{colors.primary.default.hex_stripped}}
set -g tide_character_color {{colors.primary.default.hex_stripped}}
set -g tide_character_color_failure {{colors.error.default.hex_stripped}}
set -g tide_context_color_default {{colors.tertiary.default.hex_stripped}}
set -g tide_context_color_root {{colors.error.default.hex_stripped}}
set -g tide_context_color_ssh {{colors.secondary.default.hex_stripped}}
set -g tide_cmd_duration_color {{colors.outline.default.hex_stripped}}
set -g tide_status_color {{colors.primary.default.hex_stripped}}
set -g tide_status_color_failure {{colors.error.default.hex_stripped}}
set -g tide_os_color {{colors.secondary.default.hex_stripped}}
set -g tide_prompt_color_frame_and_connection {{colors.outline.default.hex_stripped}}
set -g tide_prompt_color_separator_same_color {{colors.outline_variant.default.hex_stripped}}
set -g tide_vi_mode_color_default {{colors.outline.default.hex_stripped}}
set -g tide_vi_mode_color_insert {{colors.primary.default.hex_stripped}}
set -g tide_vi_mode_color_replace {{colors.tertiary.default.hex_stripped}}
set -g tide_vi_mode_color_visual {{colors.secondary.default.hex_stripped}}
