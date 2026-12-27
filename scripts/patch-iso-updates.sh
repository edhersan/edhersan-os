#!/usr/bin/env bash
set -euo pipefail

# Inject /images/updates.img into an Anaconda ISO and re-implant isomd5sum.
# Usage: scripts/patch-iso-updates.sh [ISO_PATH] [UPDATES_IMG_PATH]

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISO_PATH="${1:-${REPO_ROOT}/output/bootiso/install.iso}"
UPDATES_IMG="${2:-${REPO_ROOT}/output/updates.img}"

if [[ ! -f "${ISO_PATH}" ]]; then
    echo "ERROR: ISO not found: ${ISO_PATH}" >&2
    exit 1
fi

if [[ ! -f "${UPDATES_IMG}" ]]; then
    echo "ERROR: updates.img not found: ${UPDATES_IMG}" >&2
    echo "Run scripts/build-anaconda-updates.sh first." >&2
    exit 1
fi

ISO_DIR="$(cd "$(dirname "${ISO_PATH}")" && pwd)"
ISO_NAME="$(basename "${ISO_PATH}")"
UPD_DIR="$(cd "$(dirname "${UPDATES_IMG}")" && pwd)"
UPD_NAME="$(basename "${UPDATES_IMG}")"
TMP_NAME="${ISO_NAME}.patched.tmp"

run_patch() {
    local iso_in="$1"
    local iso_out="$2"
    local upd_in="$3"
    rm -f "${iso_out}"
    xorriso \
        -indev "${iso_in}" \
        -outdev "${iso_out}" \
        -map "${upd_in}" /images/updates.img \
        -boot_image any replay \
        -compliance no_emul_toc
    implantisomd5 --force "${iso_out}"
    mv -f "${iso_out}" "${iso_in}"
}

if command -v xorriso >/dev/null 2>&1 && command -v implantisomd5 >/dev/null 2>&1; then
    run_patch "${ISO_DIR}/${ISO_NAME}" "${ISO_DIR}/${TMP_NAME}" "${UPD_DIR}/${UPD_NAME}"
elif command -v podman >/dev/null 2>&1; then
    podman run --rm \
        -v "${ISO_DIR}:/iso" \
        -v "${UPD_DIR}:/upd:ro" \
        ghcr.io/ublue-os/aurora-dx-nvidia-open:stable \
        bash -c "
            set -euo pipefail
            if ! command -v xorriso >/dev/null 2>&1 || ! command -v implantisomd5 >/dev/null 2>&1; then
                dnf5 install -q -y xorriso isomd5sum >/dev/null
            fi
            rm -f '/iso/${TMP_NAME}'
            xorriso \
                -indev '/iso/${ISO_NAME}' \
                -outdev '/iso/${TMP_NAME}' \
                -map '/upd/${UPD_NAME}' /images/updates.img \
                -boot_image any replay \
                -compliance no_emul_toc
            implantisomd5 --force '/iso/${TMP_NAME}'
            mv -f '/iso/${TMP_NAME}' '/iso/${ISO_NAME}'
        "
else
    echo "ERROR: Neither xorriso/implantisomd5 nor podman is available." >&2
    exit 1
fi

echo "Patched ${ISO_PATH} with /images/updates.img and updated isomd5sum."
