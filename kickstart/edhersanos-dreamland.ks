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

services --enabled=NetworkManager,ModemManager

# Live rootfs image partitioning (livemedia-creator container image; 16 GiB headroom for %post C++ UI build)
zerombr
clearpart --all --initlabel
part / --size 16384 --fstype ext4

bootloader --timeout=5 --append="rhgb quiet"

# Repositories: Fedora Everything (45) and Updates (45)
# $releasever is pinned to 45 by scripts/build-live-iso.sh (--releasever=45).
# RPM Fusion Free/Nonfree 45 are installed in %post (matching apply-edhersanos.sh)
# to avoid Anaconda 45 DNF5 repo-name collisions with host /usr/share/dnf5/repos.d/.
url --metalink=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name=updates --metalink=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch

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

# Multimedia codecs available in Fedora Everything (RPM Fusion + full ffmpeg installed in %post)
gstreamer1-plugins-bad-free
gstreamer1-plugins-good
gstreamer1-plugin-libav
lame
%end

%post --nochroot --erroronfail
set -euo pipefail

STAGED_SYSFILES="/tmp/edhersanos-src/system_files"
TARGET_ROOT="${INSTALL_ROOT:-${ANA_INSTALL_PATH:-}}"
if [[ -z "${TARGET_ROOT}" ]]; then
    for candidate in /mnt/sysroot /mnt/sysimage; do
        if [[ -d "${candidate}/usr" && -d "${candidate}/etc" ]]; then
            TARGET_ROOT="${candidate}"
            break
        fi
    done
fi

if [[ -z "${TARGET_ROOT}" || ! -d "${TARGET_ROOT}" ]]; then
    echo "ERROR: Target root directory not found (INSTALL_ROOT/ANA_INSTALL_PATH unset)." >&2
    exit 1
fi

if [[ ! -d "${STAGED_SYSFILES}" ]]; then
    echo "ERROR: Staged system_files not found at ${STAGED_SYSFILES}" >&2
    exit 1
fi

if ! find "${STAGED_SYSFILES}" -mindepth 1 -print -quit | grep -q .; then
    echo "ERROR: Staged system_files directory is empty: ${STAGED_SYSFILES}" >&2
    exit 1
fi

echo "Copying EdhersanOS system_files/ from ${STAGED_SYSFILES} into Live rootfs (${TARGET_ROOT})..."
if command -v rsync >/dev/null 2>&1; then
    rsync -a --keep-dirlinks --no-owner --no-group "${STAGED_SYSFILES}/" "${TARGET_ROOT}/"
else
    cp -r --no-preserve=ownership,context "${STAGED_SYSFILES}/." "${TARGET_ROOT}/"
fi
%end

%post --erroronfail
set -euo pipefail

# Ensure root:root ownership on top-level system directories and EdhersanOS-owned paths
chown root:root / /etc /usr /usr/bin /usr/libexec /usr/share

for owned_path in \
    /etc/skel \
    /etc/plymouth/plymouthd.conf \
    /etc/xdg/autostart/edhersanos-first-boot-theme.desktop \
    /etc/xdg/darklyrc \
    /etc/xdg/kcm-about-distrorc \
    /etc/xdg/kdeglobals \
    /etc/xdg/kicker-extra-favoritesrc \
    /etc/xdg/kscreenlockerrc \
    /etc/xdg/ksplashrc \
    /etc/xdg/kwinrc \
    /usr/lib/plasmalogin \
    /usr/lib/systemd/system/edhersan-grub-multiboot.service \
    /usr/libexec/edhersanos \
    /usr/share/edhersanos \
    /usr/share/grub/themes/edhersanos \
    /usr/share/plymouth/themes/edhersanos \
    /usr/share/sddm/themes/breeze/theme.conf.user \
    /usr/share/backgrounds/default.xml \
    /usr/share/pixmaps/system-logo.png \
    /usr/share/pixmaps/system-logo-white.png; do
    if [[ -e "${owned_path}" ]]; then
        chown -R root:root "${owned_path}"
    fi
done

for owned_glob in \
    /usr/share/applications/edhersanos-*.desktop \
    /usr/share/color-schemes/EdhersanOS*.colors \
    /usr/share/plasma/look-and-feel/org.edhersanos.* \
    /usr/share/plasma/plasmoids/org.edhersanos.* \
    /usr/share/wallpapers/EdhersanOS*; do
    if [[ -e "${owned_glob}" ]]; then
        chown -R root:root "${owned_glob}"
    fi
done

# Enforce root:root and 0755 on EdhersanOS scripts and binaries in /usr/bin and /usr/libexec/edhersanos/
for exe in \
    /usr/bin/edhersan \
    /usr/bin/edhersan-app-manager \
    /usr/bin/edhersan-apps-utiles \
    /usr/bin/edhersan-apps-gaming \
    /usr/libexec/edhersanos/configure-grub-multiboot.sh \
    /usr/libexec/edhersanos/first-boot-theme.sh \
    /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh; do
    if [[ -f "${exe}" ]]; then
        chown root:root "${exe}"
        chmod 0755 "${exe}"
    fi
done

if [[ -d /usr/libexec/edhersanos ]]; then
    find /usr/libexec/edhersanos -type f -exec chown root:root {} + -exec chmod 0755 {} +
fi
if [[ -d /usr/share/edhersanos/scripts ]]; then
    find /usr/share/edhersanos/scripts -type f -name '*.sh' -exec chown root:root {} + -exec chmod 0755 {} +
fi

for cfg in \
    /usr/share/edhersanos/justfile \
    /usr/share/applications/edhersanos-apps-utiles.desktop \
    /usr/share/applications/edhersanos-apps-gaming.desktop \
    /usr/lib/systemd/system/edhersan-grub-multiboot.service \
    /usr/share/sddm/themes/breeze/theme.conf.user \
    /usr/lib/plasmalogin/defaults.conf \
    /usr/share/wallpapers/EdhersanOS-DevWorld/contents/images/2688x1512.png \
    /usr/share/backgrounds/default.xml \
    /etc/xdg/autostart/edhersanos-first-boot-theme.desktop \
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

# Default target and services (use --force on sddm to override Fedora 45's plasmalogin alias)
systemctl set-default graphical.target
systemctl enable --force sddm.service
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
    set_os_release_key NAME '"EdhersanOS-dreamland"'
    set_os_release_key PRETTY_NAME '"EdhersanOS-dreamland"'
    set_os_release_key ID 'edhersanos'
    set_os_release_key ID_LIKE '"fedora"'
    set_os_release_key VARIANT '"Dreamland"'
    set_os_release_key VARIANT_ID '"dreamland"'
    set_os_release_key VERSION '"Dreamland"'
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
        sed -i "s|^Version=.*|Version=Dreamland|" /etc/xdg/kcm-about-distrorc
    else
        sed -i "/^\[General\]/a Version=Dreamland" /etc/xdg/kcm-about-distrorc
    fi
fi

# Wallpaper symlinks (Desktop: EdhersanOS, Login screen: EdhersanOS DEV-WORLD Map)
ln -sfn EdhersanOS /usr/share/wallpapers/Default
ln -sfn /usr/share/wallpapers/EdhersanOS-DevWorld/contents/images/2688x1512.png /usr/share/backgrounds/default.png

# RPM Fusion Free/Nonfree + full ffmpeg & multimedia codecs (matching apply-edhersanos.sh)
if ! rpm -q rpmfusion-free-release >/dev/null 2>&1 || ! rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
    dnf5 install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm" \
        || echo "WARNING: RPM Fusion release installation skipped." >&2
fi
dnf5 swap -y ffmpeg-free ffmpeg --allowerasing || true
dnf5 install -y --skip-unavailable gstreamer1-plugins-ugly || true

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

# Build and install Liquid Glass UI C++ plugins & plasmoids (Fedora 45 / Plasma 6.8.4)
# Installs Qt6/KF6/KWin devel deps via dnf5 and compiles Darkly, kwin-effects-glass,
# AndromedaLauncher, Plasma Control Centre, and Panel Colorizer into /usr.
if [[ -x /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh ]]; then
    echo "Building Liquid Glass UI C++ plugins and plasmoids..."
    /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh
    ldconfig || true
else
    echo "ERROR: /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh not found or not executable." >&2
    exit 1
fi

# Mirror EdhersanOS presets into Panel Colorizer built-in preset directory
PC_PRESETS_DIR="/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer/contents/ui/presets"
if [[ ! -d "${PC_PRESETS_DIR}" ]]; then
    echo "ERROR: Panel Colorizer presets directory not found at ${PC_PRESETS_DIR}" >&2
    exit 1
fi

for preset in edhersanos-liquid-glass-top edhersanos-liquid-glass-dock; do
    src_json="/usr/share/edhersanos/panel-colorizer/${preset}.json"
    if [[ ! -f "${src_json}" ]]; then
        echo "ERROR: Missing EdhersanOS Panel Colorizer preset source: ${src_json}" >&2
        exit 1
    fi
    install -d -o root -g root -m 0755 "${PC_PRESETS_DIR}/${preset}"
    install -o root -g root -m 0644 "${src_json}" "${PC_PRESETS_DIR}/${preset}/settings.json"
done

# Ensure root:root ownership on newly installed third-party plasmoids
for plasmoid_path in \
    /usr/share/plasma/plasmoids/AndromedaLauncher \
    /usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer \
    /usr/share/plasma/plasmoids/org.cesar.plasmacontrolcenter.*; do
    if [[ -e "${plasmoid_path}" ]]; then
        chown -R root:root "${plasmoid_path}"
    fi
done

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

# Restore SELinux contexts so sudo, chage, polkit, and EdhersanOS files are cleanly labeled
SELINUX_TARGETS=(
    /etc
    /usr/bin
    /usr/libexec/edhersanos
    /usr/lib/systemd/system
    /usr/lib/plasmalogin
    /usr/lib64/qt6/plugins
    /usr/lib64/qt6/qml
    /usr/share/edhersanos
    /usr/share/applications
    /usr/share/backgrounds
    /usr/share/color-schemes
    /usr/share/grub
    /usr/share/icons
    /usr/share/pixmaps
    /usr/share/plasma
    /usr/share/plymouth
    /usr/share/sddm
    /usr/share/wallpapers
)
EXISTING_SELINUX_TARGETS=()
for target in "${SELINUX_TARGETS[@]}"; do
    if [[ -e "${target}" ]]; then
        EXISTING_SELINUX_TARGETS+=("${target}")
    fi
done

if command -v restorecon >/dev/null 2>&1 && [[ -d /sys/fs/selinux ]]; then
    restorecon -F / /usr || true
    if [[ "${#EXISTING_SELINUX_TARGETS[@]}" -gt 0 ]]; then
        restorecon -R -F "${EXISTING_SELINUX_TARGETS[@]}" || true
    fi
elif command -v setfiles >/dev/null 2>&1 && [[ -f /etc/selinux/targeted/contexts/files/file_contexts ]]; then
    if [[ "${#EXISTING_SELINUX_TARGETS[@]}" -gt 0 ]]; then
        setfiles -F /etc/selinux/targeted/contexts/files/file_contexts "${EXISTING_SELINUX_TARGETS[@]}" || true
    fi
fi

# Clean temporary build directories and dnf5 caches to keep the Live ISO lean
rm -rf /tmp/edhersanos-ui-* /tmp/JetBrainsMono.tar.xz /var/tmp/* /root/.cache
dnf5 clean all || true
rm -rf /var/cache/dnf/* /var/cache/libdnf5/*
%end
