# Setup EdhersanOS CLI tools (Homebrew) and GUI/Gaming apps (Flatpak)
setup-edhersan:
    #!/usr/bin/env bash
    set -euo pipefail

    echo "Removing Firefox Flatpak if installed..."
    flatpak uninstall -y --noninteractive org.mozilla.firefox || true

    echo "Installing CLI tools via Homebrew..."
    if ! command -v brew >/dev/null 2>&1 && [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
        eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    fi
    brew bundle --file=/usr/share/edhersanos/Brewfile

    echo "Installing Flatpak applications from Flathub..."
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y --noninteractive flathub \
        com.valvesoftware.Steam \
        net.lutris.Lutris \
        net.davidotek.pupgui2 \
        com.github.tchx84.Flatseal \
        io.dbeaver.DBeaverCommunity \
        com.discordapp.Discord \
        org.remmina.Remmina \
        md.obsidian.Obsidian

    echo "EdhersanOS setup complete! Applying visual theme..."
    ujust apply-edhersan-theme

# Apply EdhersanOS visual identity (shell, Starship, Fastfetch, Konsole, KDE theme & wallpaper)
apply-edhersan-theme:
    #!/usr/bin/env bash
    set -euo pipefail

    timestamp="$(date +%Y%m%d-%H%M%S)"

    copy_with_backup() {
        local src="$1"
        local dest="$2"
        if [[ ! -f "${src}" ]]; then
            echo "WARNING: Template file not found: ${src}" >&2
            return 0
        fi
        mkdir -p "$(dirname "${dest}")"
        if [[ -f "${dest}" ]]; then
            cp -a "${dest}" "${dest}.bak.${timestamp}"
            echo "Backed up ${dest} -> ${dest}.bak.${timestamp}"
        fi
        cp -a "${src}" "${dest}"
        echo "Applied ${dest}"
    }

    copy_with_backup /etc/skel/.config/fish/config.fish "${HOME}/.config/fish/config.fish"
    copy_with_backup /etc/skel/.config/starship.toml "${HOME}/.config/starship.toml"
    copy_with_backup /etc/skel/.config/fastfetch/config.jsonc "${HOME}/.config/fastfetch/config.jsonc"
    copy_with_backup /etc/skel/.local/share/konsole/EdhersanOS.colorscheme "${HOME}/.local/share/konsole/EdhersanOS.colorscheme"
    copy_with_backup /etc/skel/.local/share/konsole/EdhersanOS.profile "${HOME}/.local/share/konsole/EdhersanOS.profile"
    copy_with_backup /etc/skel/.config/konsolerc "${HOME}/.config/konsolerc"

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group General --key fixed "JetBrainsMono Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" || true
    fi

    if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
        if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
            plasma-apply-colorscheme EdhersanOS || true
        fi
        if command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
            plasma-apply-wallpaperimage /usr/share/wallpapers/EdhersanOS || true
        fi
    else
        echo "No active graphical KDE session detected; re-run 'ujust apply-edhersan-theme' inside Plasma to apply the color scheme and wallpaper."
    fi

    echo "EdhersanOS theme applied!"
