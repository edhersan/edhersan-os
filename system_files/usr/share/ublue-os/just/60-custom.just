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

# Apply EdhersanOS visual identity (shell, Starship, Fastfetch, Konsole, avatar, KDE Look & Feel & wallpaper)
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
    copy_with_backup /etc/skel/.config/kdeglobals "${HOME}/.config/kdeglobals"
    copy_with_backup /etc/skel/.local/share/konsole/EdhersanOS.colorscheme "${HOME}/.local/share/konsole/EdhersanOS.colorscheme"
    copy_with_backup /etc/skel/.local/share/konsole/EdhersanOS.profile "${HOME}/.local/share/konsole/EdhersanOS.profile"
    copy_with_backup /etc/skel/.config/konsolerc "${HOME}/.config/konsolerc"
    copy_with_backup /usr/share/edhersanos/avatar.png "${HOME}/.face.icon"
    copy_with_backup /usr/share/edhersanos/avatar.png "${HOME}/.face"

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage "org.edhersanos.desktop" || true
        kwriteconfig6 --file kdeglobals --group KDE --key ColorScheme "EdhersanOS" || true
        kwriteconfig6 --file kdeglobals --group General --key ColorScheme "EdhersanOS" || true
        kwriteconfig6 --file kdeglobals --group General --key fixed "JetBrainsMono Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" || true
        kwriteconfig6 --file ksplashrc --group KSplash --key Theme "org.edhersanos.desktop" || true
    fi

    if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
        if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
            plasma-apply-lookandfeel -a org.edhersanos.desktop --resetLayout || true
        fi
        if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
            plasma-apply-colorscheme EdhersanOS || true
        fi
        if command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
            plasma-apply-wallpaperimage /usr/share/wallpapers/EdhersanOS || true
        fi
    else
        echo "No active graphical KDE session detected; re-run 'ujust apply-edhersan-theme' inside Plasma to apply the Look & Feel, color scheme, and wallpaper."
    fi

    echo "EdhersanOS theme applied!"

# Install the EdhersanOS GRUB theme into /boot/grub2/themes/edhersanos
apply-edhersan-grub:
    #!/usr/bin/env bash
    set -euo pipefail

    SRC_DIR="/usr/share/grub/themes/edhersanos"
    DEST_DIR="/boot/grub2/themes/edhersanos"

    if [[ ! -d "${SRC_DIR}" ]]; then
        echo "ERROR: GRUB theme source directory not found: ${SRC_DIR}" >&2
        exit 1
    fi

    sudo mkdir -p /boot/grub2/themes
    sudo rm -rf "${DEST_DIR}"
    sudo cp -a "${SRC_DIR}" "${DEST_DIR}"

    if [[ -f /etc/default/grub ]]; then
        if sudo grep -q '^GRUB_THEME=' /etc/default/grub; then
            sudo sed -i 's|^GRUB_THEME=.*|GRUB_THEME="/boot/grub2/themes/edhersanos/theme.txt"|' /etc/default/grub
        else
            echo 'GRUB_THEME="/boot/grub2/themes/edhersanos/theme.txt"' | sudo tee -a /etc/default/grub >/dev/null
        fi
        if command -v grub2-mkconfig >/dev/null 2>&1 && [[ -f /boot/grub2/grub.cfg ]]; then
            echo "Theme copied to ${DEST_DIR} and /etc/default/grub updated."
            echo "Note: Regenerating /boot/grub2/grub.cfg on bootc/ostree systems may overwrite managed bootloader entries; reboot or run 'sudo grub2-mkconfig -o /boot/grub2/grub.cfg' only if using a custom GRUB config."
        fi
    else
        echo "Theme copied to ${DEST_DIR}. /etc/default/grub not found; add GRUB_THEME=\"${DEST_DIR}/theme.txt\" if your bootloader uses it."
    fi

    echo "EdhersanOS GRUB theme installed at ${DEST_DIR}!"
