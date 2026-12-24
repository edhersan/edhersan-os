#!/usr/bin/env bash

set -ouex pipefail

/tmp/build_files/01-packages.sh
/tmp/build_files/02-branding-shell.sh
/tmp/build_files/03-theming.sh

dnf5 clean all
rm -rf /run/dnf /var/lib/dnf/repos/*/countme /var/lib/dnf/repos
find /tmp -mindepth 1 -maxdepth 1 ! -name build_files -exec rm -rf {} +
rm -rf /var/tmp/*
