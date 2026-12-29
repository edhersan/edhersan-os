#!/usr/bin/env bash
set -euo pipefail

# EdhersanOS (Dreamland) — Instalador modular e idempotente para Fedora KDE Plasma mutable (dnf5).
# Uso: sudo ./scripts/apply-edhersanos.sh [opciones]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SYSTEM_FILES_DIR="${REPO_ROOT}/system_files"

WITH_NVIDIA=false
NVIDIA_MODE="open"
BUILD_UI=false
SKIP_BRAVE=false
SKIP_FONTS=false
SKIP_GRUB=false
SKIP_PLYMOUTH_INITRAMFS=false

usage() {
    cat <<'EOF'
EdhersanOS (Dreamland) — Apply script for mutable Fedora KDE Plasma

Usage:
  sudo ./scripts/apply-edhersanos.sh [OPTIONS]

Options:
  --with-nvidia             Install NVIDIA drivers from RPM Fusion Nonfree
                            (uses open kernel modules by default).
  --nvidia-proprietary      When combined with --with-nvidia, use proprietary
                            NVIDIA kernel modules instead of open modules.
  --build-ui                Clone, compile, and install Liquid Glass UI C++ plugins
                            and plasmoids (Darkly, kwin-effects-glass, Andromeda,
                            Plasma Control Centre, Panel Colorizer).
  --skip-brave              Skip adding the Brave Browser repository/package.
  --skip-fonts              Skip downloading JetBrainsMono Nerd Font.
  --skip-grub               Skip running configure-grub-multiboot.sh immediately
                            (the systemd service is still enabled).
  --skip-plymouth-initramfs Set Plymouth theme without rebuilding initramfs.
  -h, --help                Show this help message and exit.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --with-nvidia)
            WITH_NVIDIA=true
            shift
            ;;
        --nvidia-proprietary)
            NVIDIA_MODE="proprietary"
            shift
            ;;
        --build-ui)
            BUILD_UI=true
            shift
            ;;
        --skip-brave)
            SKIP_BRAVE=true
            shift
            ;;
        --skip-fonts)
            SKIP_FONTS=true
            shift
            ;;
        --skip-grub)
            SKIP_GRUB=true
            shift
            ;;
        --skip-plymouth-initramfs)
            SKIP_PLYMOUTH_INITRAMFS=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "ERROR: Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: This script must be run as root (use sudo)." >&2
    exit 1
fi

if [[ ! -d "${SYSTEM_FILES_DIR}" ]]; then
    echo "ERROR: system_files directory not found at ${SYSTEM_FILES_DIR}" >&2
    exit 1
fi

set_os_release_key() {
    local key="$1"
    local value="$2"
    if grep -q "^${key}=" /usr/lib/os-release; then
        sed -i "s|^${key}=.*|${key}=${value}|" /usr/lib/os-release
    else
        echo "${key}=${value}" >> /usr/lib/os-release
    fi
}

echo "============================================================"
echo " EdhersanOS (Dreamland) — Mutable Fedora KDE Setup"
echo "============================================================"

# 1. Detect Fedora version dynamically (target: Fedora 45)
TARGET_FEDORA_VER="45"
FEDORA_VER="$(rpm -E %fedora)"
echo ">> Detected Fedora version: ${FEDORA_VER} (target: Fedora ${TARGET_FEDORA_VER})"
if [[ "${FEDORA_VER}" != "${TARGET_FEDORA_VER}" ]]; then
    echo ">> NOTE: EdhersanOS targets Fedora ${TARGET_FEDORA_VER}; continuing dynamically with Fedora ${FEDORA_VER}."
fi

# 2. Enable RPM Fusion (Free + Nonfree)
if ! rpm -q rpmfusion-free-release >/dev/null 2>&1 || ! rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
    echo ">> Enabling RPM Fusion Free and Nonfree repositories..."
    dnf5 install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm"
else
    echo ">> RPM Fusion repositories already enabled."
fi

# 3. Install base packages via dnf5
echo ">> Installing base EdhersanOS packages via dnf5..."
dnf5 install -y --skip-unavailable \
    just \
    python3-pyqt6 \
    qt6-qtsvg \
    playerctl \
    brightnessctl \
    kdialog \
    konsole \
    fish \
    fastfetch \
    tmux \
    git \
    curl \
    rsync \
    flatpak \
    os-prober \
    grub2-tools \
    efibootmgr \
    ntfs-3g \
    plymouth-plugin-script \
    gamemode \
    gamescope \
    mangohud \
    game-devices-udev

# 4. Enable Flathub system-wide remote
echo ">> Configuring Flathub remote..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# 5. Install RPM Fusion multimedia codecs
echo ">> Installing RPM Fusion multimedia codecs..."
dnf5 swap -y ffmpeg-free ffmpeg --allowerasing || true
dnf5 install -y --skip-unavailable \
    gstreamer1-plugins-bad-free \
    gstreamer1-plugins-good \
    gstreamer1-plugins-ugly \
    gstreamer1-plugin-libav \
    lame

# 6. Brave Browser (optional, native /opt/brave.com)
if [[ "${SKIP_BRAVE}" == "false" ]]; then
    echo ">> Ensuring Brave Browser is installed..."
    if [[ ! -f /etc/yum.repos.d/brave-browser.repo ]]; then
        curl -fsSL https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo \
            -o /etc/yum.repos.d/brave-browser.repo
        rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
    fi
    dnf5 install -y brave-browser
else
    echo ">> Skipping Brave Browser (--skip-brave)."
fi

# 7. Optional NVIDIA drivers from RPM Fusion Nonfree
if [[ "${WITH_NVIDIA}" == "true" ]]; then
    echo ">> Installing NVIDIA drivers from RPM Fusion Nonfree (mode: ${NVIDIA_MODE})..."
    if [[ "${NVIDIA_MODE}" == "open" ]]; then
        mkdir -p /etc/rpm
        echo "%_with_kmod_nvidia_open 1" > /etc/rpm/macros.nvidia-kmod
    else
        rm -f /etc/rpm/macros.nvidia-kmod
    fi
    dnf5 install -y \
        kernel-devel \
        kernel-headers \
        akmod-nvidia \
        xorg-x11-drv-nvidia-cuda \
        xorg-x11-drv-nvidia-cuda-libs \
        nvidia-vaapi-driver \
        libva-utils \
        vdpauinfo
    echo ">> NOTE: Wait for akmods to finish compiling before rebooting (check: modinfo -F version nvidia)."
else
    echo ">> Skipping NVIDIA drivers (pass --with-nvidia or run 'edhersan install-nvidia' later)."
fi

# 8. Copy system_files/ onto /
echo ">> Deploying system_files/ to /..."
if command -v rsync >/dev/null 2>&1; then
    rsync -a --keep-dirlinks --no-owner --no-group "${SYSTEM_FILES_DIR}/" "/"
else
    cp -a "${SYSTEM_FILES_DIR}/." "/"
fi

# Enforce ownership and permissions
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

# Mirror Panel Colorizer presets into built-in plasmoid preset directory if present
PC_PRESETS_DIR="/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer/contents/ui/presets"
if [[ -d "${PC_PRESETS_DIR}" ]]; then
    for preset in edhersanos-liquid-glass-top edhersanos-liquid-glass-dock; do
        src_json="/usr/share/edhersanos/panel-colorizer/${preset}.json"
        if [[ -f "${src_json}" ]]; then
            mkdir -p "${PC_PRESETS_DIR}/${preset}"
            cp -a "${src_json}" "${PC_PRESETS_DIR}/${preset}/settings.json"
            chmod 0644 "${PC_PRESETS_DIR}/${preset}/settings.json"
        fi
    done
fi

if [[ "${BUILD_UI}" == "true" ]]; then
    echo ">> Building Liquid Glass UI C++ plugins and plasmoids (--build-ui)..."
    /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh
else
    echo ">> Skipping C++ Liquid Glass UI build (pass --build-ui or run 'edhersan rebuild-ui' later)."
fi

# 9. System branding and defaults
echo ">> Configuring Fish default shell for new users..."
if [[ -f /etc/default/useradd ]]; then
    if grep -q '^SHELL=' /etc/default/useradd; then
        sed -i 's|^SHELL=.*|SHELL=/usr/bin/fish|' /etc/default/useradd
    else
        echo 'SHELL=/usr/bin/fish' >> /etc/default/useradd
    fi
fi

echo ">> Updating /usr/lib/os-release branding..."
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

echo ">> Configuring wallpaper symlinks..."
ln -sfn EdhersanOS /usr/share/wallpapers/Default
ln -sfn /usr/share/wallpapers/EdhersanOS-DevWorld/contents/images/2688x1512.png /usr/share/backgrounds/default.png

# JetBrainsMono Nerd Font
FONT_DIR="/usr/share/fonts/JetBrainsMonoNerdFont"
if [[ "${SKIP_FONTS}" == "false" ]]; then
    if [[ ! -d "${FONT_DIR}" || -z "$(ls -A "${FONT_DIR}" 2>/dev/null)" ]]; then
        echo ">> Installing JetBrainsMono Nerd Font..."
        TMP_ARCHIVE="$(mktemp --suffix=.tar.xz)"
        mkdir -p "${FONT_DIR}"
        if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "${TMP_ARCHIVE}"; then
            tar -xJf "${TMP_ARCHIVE}" -C "${FONT_DIR}"
            fc-cache -f "${FONT_DIR}" || true
        else
            echo "WARNING: Could not download JetBrainsMono Nerd Font." >&2
        fi
        rm -f "${TMP_ARCHIVE}"
    else
        echo ">> JetBrainsMono Nerd Font already installed."
    fi
else
    echo ">> Skipping JetBrainsMono Nerd Font (--skip-fonts)."
fi

# 10. Enable GRUB multiboot service and refresh desktop/icon caches
echo ">> Enabling edhersan-grub-multiboot.service..."
if [[ -f /usr/lib/systemd/system/edhersan-grub-multiboot.service ]]; then
    systemctl enable edhersan-grub-multiboot.service
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications || true
fi

# 11. Apply GRUB theme and multiboot configuration immediately (unless skipped)
if [[ "${SKIP_GRUB}" == "false" ]]; then
    if [[ -f /etc/default/grub && -d /boot/grub2 ]]; then
        echo ">> Applying GRUB theme and multiboot configuration..."
        /usr/libexec/edhersanos/configure-grub-multiboot.sh --mark-configured
    else
        echo ">> INFO: /etc/default/grub or /boot/grub2 not present; service will run on next boot."
    fi
else
    echo ">> Skipping immediate GRUB configuration (--skip-grub)."
fi

# 12. Plymouth boot theme
if [[ -f /usr/share/plymouth/themes/edhersanos/edhersanos.plymouth ]] && command -v plymouth-set-default-theme >/dev/null 2>&1; then
    echo ">> Setting EdhersanOS Plymouth boot theme..."
    if [[ "${SKIP_PLYMOUTH_INITRAMFS}" == "false" ]]; then
        plymouth-set-default-theme -R edhersanos || plymouth-set-default-theme edhersanos || true
    else
        plymouth-set-default-theme edhersanos || true
    fi
fi

# 13. Summary
echo ""
echo "============================================================"
echo " EdhersanOS (Dreamland) applied successfully!"
echo "============================================================"
echo "Next steps (as your normal user inside KDE Plasma):"
echo "  edhersan apply-theme        # Apply KDE Look & Feel, Darkly, KWin Liquid Glass & wallpaper"
echo "  edhersan rebuild-ui         # Build/install Darkly, kwin-effects-glass, Andromeda, Control Centre & Panel Colorizer"
echo "  edhersan apps-utiles        # Open Liquid Glass App Manager (Apps útiles tab)"
echo "  edhersan apps-gaming        # Open Liquid Glass App Manager (Apps Gaming tab)"
echo "  edhersan install-nvidia     # Install NVIDIA drivers (if not passed --with-nvidia)"
echo "  edhersan update-multiboot   # Re-scan Windows / other Linux OS entries for GRUB"
echo "  edhersan fix-dualboot-clock # Set RTC to local time for Windows dual-boot"
echo "============================================================"
