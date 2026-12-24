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

set_os_release_key PRETTY_NAME '"EdhersanOS (Aurora DX)"'
set_os_release_key NAME '"EdhersanOS"'
set_os_release_key ID 'edhersanos'
set_os_release_key ID_LIKE '"aurora fedora"'
