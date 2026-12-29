#!/usr/bin/env bash
set -euo pipefail

# EdhersanOS (Dreamland) — First-boot Plasma theme & layout autostart wrapper.
# Applies /etc/skel defaults and runs 'edhersan apply-theme' once per user
# (works for both 'liveuser' on the Live ISO and newly created installed users).

CONFIG_DIR="${XDG_CONFIG_HOME:-${HOME}/.config}"
MARKER_FILE="${CONFIG_DIR}/.edhersanos-theme-applied"

# Exit immediately if already applied for this user
if [[ -f "${MARKER_FILE}" ]]; then
    exit 0
fi

# Require an active graphical session
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    exit 0
fi

# Wait safely for plasmashell / DBus to be ready in the graphical session
is_plasmashell_ready() {
    if command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1
    elif command -v busctl >/dev/null 2>&1; then
        busctl --user status org.kde.plasmashell >/dev/null 2>&1
    elif command -v gdbus >/dev/null 2>&1; then
        gdbus call --session \
            --dest org.freedesktop.DBus \
            --object-path /org/freedesktop/DBus \
            --method org.freedesktop.DBus.NameHasOwner \
            org.kde.plasmashell 2>/dev/null | grep -q "true"
    else
        pgrep -u "${UID}" -x plasmashell >/dev/null 2>&1
    fi
}

READY=false
for _ in $(seq 1 60); do
    if is_plasmashell_ready; then
        READY=true
        break
    fi
    sleep 1
done

if [[ "${READY}" != "true" ]]; then
    echo "WARNING: plasmashell/DBus not ready after 60s; deferring EdhersanOS first-boot theme." >&2
    exit 1
fi

# Brief settle delay so Plasma finishes initial containment setup before applying layout
sleep 2

# Copy any missing default files from /etc/skel without overwriting existing user files
if [[ -d /etc/skel ]]; then
    if command -v rsync >/dev/null 2>&1; then
        rsync -a --ignore-existing --no-owner --no-group /etc/skel/ "${HOME}/"
    else
        cp -rn --no-preserve=ownership,context /etc/skel/. "${HOME}/"
    fi
fi

# Apply full EdhersanOS theme (top bar, dock, Panel Colorizer, Darkly, KWin Liquid Glass, wallpaper)
/usr/bin/edhersan apply-theme

# Reconfigure KWin to pick up Darkly decoration and Liquid Glass / Blur effects
if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi

# Restart plasmashell only if needed to reflect newly applied panels, Panel Colorizer presets, and Darkly style
APPLETSRC="${CONFIG_DIR}/plasma-org.kde.plasma.desktop-appletsrc"
if [[ -f "${APPLETSRC}" ]] && grep -qE 'luisbocanegra\.panel\.colorizer|AndromedaLauncher|org\.edhersanos' "${APPLETSRC}" 2>/dev/null; then
    if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet plasma-plasmashell.service; then
        systemctl --user restart plasma-plasmashell.service || true
    elif command -v kquitapp6 >/dev/null 2>&1 && command -v kstart >/dev/null 2>&1; then
        kquitapp6 plasmashell >/dev/null 2>&1 || true
        sleep 2
        nohup kstart plasmashell >/dev/null 2>&1 &
    fi
fi

# Create marker file only after everything succeeds
mkdir -p "${CONFIG_DIR}"
date -Iseconds > "${MARKER_FILE}"
