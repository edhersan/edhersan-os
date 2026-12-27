#!/usr/bin/env bash

set -ouex pipefail

# Set Fish as the default shell for new users
if grep -q '^SHELL=' /etc/default/useradd; then
    sed -i 's|^SHELL=.*|SHELL=/usr/bin/fish|' /etc/default/useradd
else
    echo 'SHELL=/usr/bin/fish' >> /etc/default/useradd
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

set_os_release_key NAME '"EdhersanOS"'
set_os_release_key PRETTY_NAME '"EdhersanOS"'
set_os_release_key ID 'edhersanos'
set_os_release_key ID_LIKE '"fedora"'
set_os_release_key VARIANT '"EdhersanOS"'
set_os_release_key VARIANT_ID '"edhersanos"'
set_os_release_key VERSION_CODENAME '"Dreamland"'
set_os_release_key CPE_NAME '"cpe:/o:edhersan:edhersanos:45"'
set_os_release_key IMAGE_ID '"edhersan-os"'
set_os_release_key DEFAULT_HOSTNAME '"edhersanos"'
set_os_release_key LOGO 'edhersanos'
set_os_release_key HOME_URL '"https://github.com/edhersan/edhersan-os"'
set_os_release_key DOCUMENTATION_URL '"https://github.com/edhersan/edhersan-os"'
set_os_release_key SUPPORT_URL '"https://github.com/edhersan/edhersan-os/issues"'
set_os_release_key BUG_REPORT_URL '"https://github.com/edhersan/edhersan-os/issues"'

# Refresh hicolor icon cache so the EdhersanOS logo is indexed
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor
fi
