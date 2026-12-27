if status is-interactive
    set -g fish_greeting

    if test -x /home/linuxbrew/.linuxbrew/bin/brew
        eval (/home/linuxbrew/.linuxbrew/bin/brew shellenv)
    end

    if command -q starship
        starship init fish | source
    end

    if command -q zoxide
        zoxide init fish | source
    end

    if command -q eza
        alias ls='eza --icons --group-directories-first'
    end

    if command -q bat
        alias cat='bat --paging=never'
    end
end
