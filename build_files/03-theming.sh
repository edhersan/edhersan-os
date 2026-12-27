#!/usr/bin/env bash

set -ouex pipefail

# Remove Aurora fastfetch aliases and MOTD banners
rm -f \
    /etc/profile.d/ublue-fastfetch.sh \
    /usr/share/fish/vendor_conf.d/ublue-fastfetch.fish \
    /etc/profile.d/ublue-motd.sh \
    /usr/share/fish/vendor_conf.d/fish_greeting.fish
rm -rf /usr/share/ublue-os/motd

# Remove Aurora wallpapers and backgrounds (fixes plasma-setup & wallpaper picker)
rm -rf \
    /usr/share/backgrounds/aurora \
    /usr/share/backgrounds/default.jxl \
    /usr/share/backgrounds/default-dark.jxl \
    /usr/share/wallpapers/Aurora \
    /usr/share/wallpapers/aurora-wallpaper-* \
    /usr/share/wallpapers/greg-rakozy-aurora \
    /usr/share/wallpapers/jonatan-pie-aurora \
    /usr/share/wallpapers/looking_towards_the_future \
    /usr/share/wallpapers/xe_clouds \
    /usr/share/wallpapers/xe_foothills \
    /usr/share/wallpapers/xe_space_needle \
    /usr/share/wallpapers/xe_sunset
ln -sfn EdhersanOS /usr/share/wallpapers/Default
ln -sfn /usr/share/edhersanos/login-bg.png /usr/share/backgrounds/default.png

# Remove Aurora donation page from plasma-welcome
rm -f /usr/share/plasma/plasma-welcome/extra-pages/02-Donate.qml

# Remove Aurora offline docs, online docs, and discussions desktop entries
rm -f \
    /usr/share/applications/dev.getaurora.offline-docs.desktop \
    /usr/share/applications/dev.getaurora.documentation.desktop \
    /usr/share/applications/dev.getaurora.discussions.desktop
rm -rf /usr/share/doc/aurora

# Remove residual Aurora SVG icons, distributor-logo SVGs, pixmaps, ASCII logo, and look-and-feel themes
rm -f \
    /usr/share/icons/hicolor/scalable/apps/aurora-discussions.svg \
    /usr/share/icons/hicolor/scalable/apps/aurora-docs.svg \
    /usr/share/icons/hicolor/scalable/apps/aurora-update.svg \
    /usr/share/icons/hicolor/scalable/places/auroralogo-*.svg \
    /usr/share/icons/hicolor/scalable/places/distributor-logo*.svg \
    /usr/share/icons/hicolor/scalable/distributor-logo.svg \
    /usr/share/pixmaps/aurora-banner.svg \
    /usr/share/pixmaps/fedora-logo.svg \
    /usr/share/pixmaps/fedora_whitelogo.svg \
    /usr/share/ublue-os/aurora-ascii-logo.txt
rm -rf \
    /usr/share/plasma/look-and-feel/dev.getaurora.aurora.desktop \
    /usr/share/plasma/look-and-feel/dev.getaurora.auroralight.desktop

# Ensure GRUB multiboot helper script is executable and enable first-boot service
if [[ -f /usr/libexec/edhersanos/configure-grub-multiboot.sh ]]; then
    chmod 0755 /usr/libexec/edhersanos/configure-grub-multiboot.sh
fi
if [[ -f /usr/lib/systemd/system/edhersan-grub-multiboot.service ]]; then
    chmod 0644 /usr/lib/systemd/system/edhersan-grub-multiboot.service
    systemctl enable edhersan-grub-multiboot.service
fi
if [[ -f /usr/lib/systemd/system/flatpak-preinstall.service.d/10-edhersanos-retry.conf ]]; then
    chmod 0644 /usr/lib/systemd/system/flatpak-preinstall.service.d/10-edhersanos-retry.conf
fi
if [[ -f /usr/bin/edhersan-apps-utiles ]]; then
    chmod 0755 /usr/bin/edhersan-apps-utiles
fi
if [[ -f /usr/share/applications/edhersanos-apps-utiles.desktop ]]; then
    chmod 0644 /usr/share/applications/edhersanos-apps-utiles.desktop
fi
if [[ -f /usr/bin/edhersan-apps-gaming ]]; then
    chmod 0755 /usr/bin/edhersan-apps-gaming
fi
if [[ -f /usr/share/applications/edhersanos-apps-gaming.desktop ]]; then
    chmod 0644 /usr/share/applications/edhersanos-apps-gaming.desktop
fi

# Refresh hicolor icon cache after icon replacements/removals
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor
fi

# Install JetBrainsMono Nerd Font from official ryanoasis/nerd-fonts latest release
FONT_DIR="/usr/share/fonts/JetBrainsMonoNerdFont"
TMP_ARCHIVE="/tmp/JetBrainsMono.tar.xz"

mkdir -p "${FONT_DIR}"
curl -fsSL \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" \
    -o "${TMP_ARCHIVE}"
tar -xJf "${TMP_ARCHIVE}" -C "${FONT_DIR}"
rm -f "${TMP_ARCHIVE}"

fc-cache -f "${FONT_DIR}"

# Enable EdhersanOS Plymouth boot theme and rebuild initramfs
if [[ -f /usr/share/plymouth/themes/edhersanos/edhersanos.plymouth ]]; then
    plymouth-set-default-theme edhersanos

    QUALIFIED_KERNEL="$(basename "$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n 1)")"
    if [[ -z "${QUALIFIED_KERNEL}" ]]; then
        echo "ERROR: No kernel directory found under /usr/lib/modules" >&2
        exit 1
    fi

    dracut --no-hostonly --kver "${QUALIFIED_KERNEL}" --reproducible -v --add ostree -f "/usr/lib/modules/${QUALIFIED_KERNEL}/initramfs.img"
    chmod 0600 "/usr/lib/modules/${QUALIFIED_KERNEL}/initramfs.img"
    rm -rf /var/tmp/dracut.* /tmp/dracut.*
fi
