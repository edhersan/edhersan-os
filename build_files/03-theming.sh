#!/usr/bin/env bash

set -ouex pipefail

# Install JetBrainsMono Nerd Font from official ryanoasis/nerd-fonts latest release
FONT_DIR="/usr/share/fonts/JetBrainsMonoNerdFont"
TMP_ARCHIVE="/tmp/JetBrainsMono.tar.xz"

mkdir -p "${FONT_DIR}"
curl -fsSL \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" \
    -o "${TMP_ARCHIVE}"
tar -xJf "${TMP_ARCHIVE}" -C "${FONT_DIR}"
rm -f "${TMP_ARCHIVE}"

fc-cache -f "${FONT_DIR}"
