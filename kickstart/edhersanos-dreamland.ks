# EdhersanOS (Dreamland) — Mutable Fedora 45 KDE Plasma Live ISO Kickstart
# Target release: Fedora 45 (--releasever=45)
# Build with: sudo ./scripts/build-live-iso.sh
# Validate with: ksvalidator kickstart/edhersanos-dreamland.ks
#
# Target disk installs via Anaconda Live use standard UEFI/GPT + Btrfs.
# The ext4 root partition below is only the temporary image layout used by
# livemedia-creator (--make-iso --no-virt) to assemble the Live SquashFS.

# System configuration
lang en_US.UTF-8
keyboard us
timezone UTC
authselect select sssd
selinux --enforcing
firewall --enabled --service=mdns
network --bootproto=dhcp --device=link --activate
rootpw --lock
shutdown

services --enabled=NetworkManager,ModemManager,sddm,edhersan-grub-multiboot

# Live rootfs image partitioning (livemedia-creator container image)
zerombr
clearpart --all --initlabel
part / --size 12288 --fstype ext4

bootloader --timeout=5 --append="rhgb quiet"

# Repositories: Fedora Everything (45), Updates (45), and RPM Fusion Free/Nonfree (45)
# $releasever is pinned to 45 by scripts/build-live-iso.sh (--releasever=45).
url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-$releasever&arch=$basearch
repo --name=updates --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f$releasever&arch=$basearch
repo --name=rpmfusion-free --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-$releasever&arch=$basearch
repo --name=rpmfusion-free-updates --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-updates-released-$releasever&arch=$basearch
repo --name=rpmfusion-nonfree --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-$releasever&arch=$basearch
repo --name=rpmfusion-nonfree-updates --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-updates-released-$releasever&arch=$basearch

%packages
@core
@standard
@base-graphical
@kde-desktop
@kde-apps
@kde-media
@networkmanager-submodules
@hardware-support
@printing
@multimedia

# Live ISO & Anaconda installer
anaconda
anaconda-live
anaconda-install-env-deps
dracut-live
livesys-scripts

# Kernel & boot (UEFI/GPT, BIOS fallback, multiboot, Btrfs)
kernel
kernel-modules
kernel-modules-extra
grub2-efi-x64
grub2-efi-x64-cdboot
grub2-pc
grub2-tools
shim-x64
efibootmgr
os-prober
ntfs-3g
btrfs-progs

# Display manager & desktop integration
sddm
plasma-welcome
kdialog
konsole

# EdhersanOS base tools & gaming essentials (no NVIDIA baked in so VMs boot cleanly)
just
python3-pyqt6
qt6-qtsvg
playerctl
brightnessctl
fish
fastfetch
tmux
git
curl
rsync
flatpak
plymouth-plugin-script
gamemode
gamescope
mangohud
game-devices-udev

# RPM Fusion release packages & multimedia codecs
rpmfusion-free-release
rpmfusion-nonfree-release
ffmpeg
-ffmpeg-free
gstreamer1-plugins-bad-free
gstreamer1-plugins-good
gstreamer1-plugins-ugly
gstreamer1-plugin-libav
lame
%end

%post --nochroot
set -euo pipefail

STAGED_SYSFILES="/tmp/edhersanos-src/system_files"
if [[ -d "${STAGED_SYSFILES}" ]]; then
    echo "Copying EdhersanOS system_files/ into Live rootfs (${INSTALL_ROOT})..."
    if command -v rsync >/dev/null 2>&1; then
        rsync -a --keep-dirlinks --no-owner --no-group "${STAGED_SYSFILES}/" "${INSTALL_ROOT}/"
    else
        cp -a "${STAGED_SYSFILES}/." "${INSTALL_ROOT}/"
    fi
else
    echo "ERROR: Staged system_files not found at ${STAGED_SYSFILES}" >&2
    exit 1
fi
%end

%post
set -euo pipefail

# Enforce ownership and permissions for EdhersanOS assets
for exe in \
    /usr/bin/edhersan \
    /usr/bin/edhersan-app-manager \
    /usr/bin/edhersan-apps-utiles \
    /usr/bin/edhersan-apps-gaming \
    /usr/libexec/edhersanos/configure-grub-multiboot.sh \
    /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh; do
    if [[ -f "${exe}" ]]; then
        chown root:root "${exe}"
        chmod 0755 "${exe}"
    fi
done

for cfg in \
    /usr/share/edhersanos/justfile \
    /usr/share/applications/edhersanos-apps-utiles.desktop \
    /usr/share/applications/edhersanos-apps-gaming.desktop \
    /usr/lib/systemd/system/edhersan-grub-multiboot.service \
    /usr/share/sddm/themes/breeze/theme.conf.user \
    /etc/xdg/kwinrc \
    /etc/xdg/darklyrc \
    /usr/share/edhersanos/panel-colorizer/edhersanos-liquid-glass-top.json \
    /usr/share/edhersanos/panel-colorizer/edhersanos-liquid-glass-dock.json \
    /etc/skel/.config/panel-colorizer/presets/edhersanos-liquid-glass-top/settings.json \
    /etc/skel/.config/panel-colorizer/presets/edhersanos-liquid-glass-dock/settings.json \
    /usr/share/color-schemes/EdhersanOSLight.colors \
    /usr/share/plasma/look-and-feel/org.edhersanos.light.desktop/metadata.json \
    /usr/share/plasma/look-and-feel/org.edhersanos.light.desktop/contents/defaults \
    /etc/skel/.local/share/konsole/EdhersanOSLight.colorscheme \
    /usr/share/plasma/plasmoids/org.edhersanos.controlcenter/metadata.json; do
    if [[ -f "${cfg}" ]]; then
        chown root:root "${cfg}"
        chmod 0644 "${cfg}"
    fi
done

# Default target and services
systemctl set-default graphical.target
systemctl enable sddm.service
if [[ -f /usr/lib/systemd/system/edhersan-grub-multiboot.service ]]; then
    systemctl enable edhersan-grub-multiboot.service
fi

# Enable Flathub system-wide remote
if command -v flatpak >/dev/null 2>&1; then
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
fi

# Set Fish as default shell for new users
if [[ -f /etc/default/useradd ]]; then
    if grep -q '^SHELL=' /etc/default/useradd; then
        sed -i 's|^SHELL=.*|SHELL=/usr/bin/fish|' /etc/default/useradd
    else
        echo 'SHELL=/usr/bin/fish' >> /etc/default/useradd
    fi
fi

# Update /usr/lib/os-release branding
set_os_release_key() {
    local key="$1"
    local value="$2"
    if grep -q "^${key}=" /usr/lib/os-release; then
        sed -i "s|^${key}=.*|${key}=${value}|" /usr/lib/os-release
    else
        echo "${key}=${value}" >> /usr/lib/os-release
    fi
}

FEDORA_VER="$(rpm -E %fedora 2>/dev/null || echo 45)"
if [[ -z "${FEDORA_VER}" || "${FEDORA_VER}" == "%fedora" ]]; then
    FEDORA_VER="45"
fi

if [[ -f /usr/lib/os-release ]]; then
    set_os_release_key NAME '"EdhersanOS"'
    set_os_release_key PRETTY_NAME "\"EdhersanOS ${FEDORA_VER} (Dreamland)\""
    set_os_release_key ID 'edhersanos'
    set_os_release_key ID_LIKE '"fedora"'
    set_os_release_key VARIANT '"EdhersanOS"'
    set_os_release_key VARIANT_ID '"edhersanos"'
    set_os_release_key VERSION "\"${FEDORA_VER} (Dreamland)\""
    set_os_release_key VERSION_ID "${FEDORA_VER}"
    set_os_release_key VERSION_CODENAME '"Dreamland"'
    set_os_release_key CPE_NAME "\"cpe:/o:edhersan:edhersanos:${FEDORA_VER}\""
    set_os_release_key IMAGE_ID '"edhersan-os"'
    set_os_release_key DEFAULT_HOSTNAME '"edhersanos"'
    set_os_release_key LOGO 'edhersanos'
    set_os_release_key HOME_URL '"https://github.com/edhersan/edhersan-os"'
    set_os_release_key DOCUMENTATION_URL '"https://github.com/edhersan/edhersan-os"'
    set_os_release_key SUPPORT_URL '"https://github.com/edhersan/edhersan-os/issues"'
    set_os_release_key BUG_REPORT_URL '"https://github.com/edhersan/edhersan-os/issues"'
fi

if [[ -f /etc/xdg/kcm-about-distrorc ]]; then
    if grep -q '^Version=' /etc/xdg/kcm-about-distrorc; then
        sed -i "s|^Version=.*|Version=${FEDORA_VER} (Dreamland)|" /etc/xdg/kcm-about-distrorc
    else
        sed -i "/^\[General\]/a Version=${FEDORA_VER} (Dreamland)" /etc/xdg/kcm-about-distrorc
    fi
fi

# Wallpaper symlinks
ln -sfn EdhersanOS /usr/share/wallpapers/Default
ln -sfn /usr/share/edhersanos/login-bg.png /usr/share/backgrounds/default.png

# Brave Browser (best-effort; skipped cleanly if offline during build)
if curl -fsSL https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo \
    -o /etc/yum.repos.d/brave-browser.repo; then
    rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc || true
    dnf5 install -y brave-browser || echo "WARNING: Brave Browser installation skipped." >&2
else
    echo "WARNING: Could not download Brave Browser repo." >&2
fi

# JetBrainsMono Nerd Font (best-effort)
FONT_DIR="/usr/share/fonts/JetBrainsMonoNerdFont"
TMP_ARCHIVE="/tmp/JetBrainsMono.tar.xz"
mkdir -p "${FONT_DIR}"
if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" \
    -o "${TMP_ARCHIVE}"; then
    tar -xJf "${TMP_ARCHIVE}" -C "${FONT_DIR}"
    rm -f "${TMP_ARCHIVE}"
    fc-cache -f "${FONT_DIR}" || true
else
    echo "WARNING: Could not download JetBrainsMono Nerd Font." >&2
fi

# Plymouth boot theme
if [[ -f /usr/share/plymouth/themes/edhersanos/edhersanos.plymouth ]] && command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme edhersanos || true
fi

# Refresh icon and desktop caches
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications || true
fi

# Live session defaults (KDE Plasma)
cat <<'EOF' > /etc/sysconfig/livesys
livesys_session="kde"
EOF

# Clean package caches
dnf5 clean all || true
%end
