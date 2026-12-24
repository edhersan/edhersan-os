#!/usr/bin/env bash

set -ouex pipefail

/tmp/build_files/01-packages.sh
/tmp/build_files/02-branding-shell.sh

dnf5 clean all
find /tmp -mindepth 1 -maxdepth 1 ! -name build_files -exec rm -rf {} +
rm -rf /var/tmp/*
