if status is-interactive
    set -g fish_greeting ""

    # Prompt: starship if available, else clean built-in
    if type -q starship
        function starship_transient_prompt_func
            starship module character
        end
        if test "$TERM" != "linux"
            starship init fish | source
            enable_transience
        end
    else
        function fish_prompt
            set_color --bold cyan
            printf '%s' (prompt_pwd)
            set_color normal
            printf ' ❯ '
        end
    end

    # Aliases
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias .. 'cd ..'
    alias ... 'cd ../..'
    alias gs 'git status -sb'
    alias ga 'git add'
    alias gc 'git commit'
    alias gp 'git push'
    alias gl 'git log --oneline --decorate -20'
    alias gdiff 'git diff'
    alias ll 'ls -lah --color=auto'
    if type -q eza
        alias ls 'eza --icons=auto'
        alias ll 'eza -lah --icons=auto'
        alias lt 'eza --tree --level=2 --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
end
