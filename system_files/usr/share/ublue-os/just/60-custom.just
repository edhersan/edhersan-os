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

    echo "EdhersanOS setup complete!"
