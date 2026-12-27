#!/usr/bin/env bash
set -euo pipefail

MARK_CONFIGURED=false
if [[ "${1:-}" == "--mark-configured" ]]; then
    MARK_CONFIGURED=true
fi

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: This script must be run as root." >&2
    exit 1
fi

GRUB_DEFAULT="/etc/default/grub"
GRUB_DIR="/boot/grub2"
GRUB_CFG="${GRUB_DIR}/grub.cfg"
THEME_SRC="/usr/share/grub/themes/edhersanos"
THEME_DEST="${GRUB_DIR}/themes/edhersanos"
MARKER_FILE="/var/lib/edhersanos/.grub-multiboot-configured"

if [[ ! -f "${GRUB_DEFAULT}" ]]; then
    echo "INFO: ${GRUB_DEFAULT} not found; skipping GRUB multiboot configuration."
    exit 0
fi

if [[ ! -d "${GRUB_DIR}" ]]; then
    echo "INFO: ${GRUB_DIR} not found; skipping GRUB multiboot configuration."
    exit 0
fi

set_grub_key() {
    local key="$1"
    local value="$2"
    if grep -qE "^#?${key}=" "${GRUB_DEFAULT}"; then
        sed -i -E "s|^#?${key}=.*|${key}=${value}|" "${GRUB_DEFAULT}"
    else
        echo "${key}=${value}" >> "${GRUB_DEFAULT}"
    fi
}

# Copy EdhersanOS GRUB theme into /boot/grub2/themes/edhersanos for reliable UEFI/Btrfs/LUKS readability
THEME_PATH=""
if [[ -d "${THEME_SRC}" ]]; then
    mkdir -p "${GRUB_DIR}/themes"
    rm -rf "${THEME_DEST}"
    cp -a "${THEME_SRC}" "${THEME_DEST}"
    if [[ -f "${THEME_DEST}/theme.txt" ]]; then
        THEME_PATH="${THEME_DEST}/theme.txt"
    elif [[ -f "${THEME_SRC}/theme.txt" ]]; then
        THEME_PATH="${THEME_SRC}/theme.txt"
    fi
elif [[ -f "${THEME_DEST}/theme.txt" ]]; then
    THEME_PATH="${THEME_DEST}/theme.txt"
fi

# Idempotently configure multiboot and menu visibility
set_grub_key "GRUB_DISABLE_OS_PROBER" "false"
set_grub_key "GRUB_TIMEOUT_STYLE" "menu"
set_grub_key "GRUB_TIMEOUT" "5"
if [[ -n "${THEME_PATH}" ]]; then
    set_grub_key "GRUB_THEME" "\"${THEME_PATH}\""
fi

# Disable Fedora Atomic hidden-menu behavior in grubenv
if command -v grub2-editenv >/dev/null 2>&1; then
    grub2-editenv - set menu_auto_hide=0
    grub2-editenv - unset menu_show_once || true
fi

# Always write to /boot/grub2/grub.cfg (never overwrite the UEFI wrapper stub in /boot/efi/EFI/fedora/grub.cfg)
if command -v grub2-mkconfig >/dev/null 2>&1; then
    grub2-mkconfig -o "${GRUB_CFG}"
else
    echo "ERROR: grub2-mkconfig not found." >&2
    exit 1
fi

if [[ "${MARK_CONFIGURED}" == "true" ]]; then
    mkdir -p "$(dirname "${MARKER_FILE}")"
    date -u +"%Y-%m-%dT%H:%M:%SZ" > "${MARKER_FILE}"
fi

echo "EdhersanOS GRUB theme and multiboot configuration completed."
