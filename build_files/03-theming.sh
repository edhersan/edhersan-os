#!/usr/bin/env bash

set -ouex pipefail

# Remove Aurora fastfetch aliases and MOTD banners
rm -f \
    /etc/profile.d/ublue-fastfetch.sh \
    /usr/share/fish/vendor_conf.d/ublue-fastfetch.fish \
    /etc/profile.d/ublue-motd.sh \
    /usr/share/fish/vendor_conf.d/fish_greeting.fish
rm -rf /usr/share/ublue-os/motd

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
