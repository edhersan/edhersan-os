#!/usr/bin/env bash

set -ouex pipefail

dnf5 install -y \
    fish \
    gamemode \
    gamescope \
    mangohud \
    fastfetch \
    tmux \
    plymouth-plugin-script

# Brave Browser official repository and GPG key
curl -fsSL https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo -o /etc/yum.repos.d/brave-browser.repo
rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc

# Prepare /var/opt and /usr/lib/opt for RPM installation into /opt
mkdir -p /var/opt /usr/lib/opt
dnf5 install -y brave-browser

# Immutability fix for /opt (move /var/opt/brave.com to /usr/lib/opt/brave.com + tmpfiles.d symlink)
if [[ -d /var/opt/brave.com ]]; then
    mv /var/opt/brave.com /usr/lib/opt/brave.com
elif [[ -d /opt/brave.com && ! -L /opt ]]; then
    mv /opt/brave.com /usr/lib/opt/brave.com
else
    echo "ERROR: brave.com directory not found under /var/opt or /opt" >&2
    exit 1
fi

mkdir -p /usr/lib/tmpfiles.d
cat <<'EOF' > /usr/lib/tmpfiles.d/brave.conf
L+ /var/opt/brave.com - - - - /usr/lib/opt/brave.com
EOF
