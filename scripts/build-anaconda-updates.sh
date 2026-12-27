#!/usr/bin/env bash
set -euo pipefail

# Build output/updates.img (cpio newc + gzip -9) from installer/updates/
# Anaconda auto-loads /images/updates.img on Fedora 45 (see anaconda-lib.sh).

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${1:-${REPO_ROOT}/installer/updates}"
OUT_FILE="${2:-${REPO_ROOT}/output/updates.img}"

if [[ ! -d "${SRC_DIR}" ]]; then
    echo "ERROR: Source overlay directory not found: ${SRC_DIR}" >&2
    exit 1
fi

mkdir -p "$(dirname "${OUT_FILE}")"

if command -v cpio >/dev/null 2>&1 && command -v gzip >/dev/null 2>&1; then
    (
        cd "${SRC_DIR}"
        find . -mindepth 1 | sort | cpio -o -H newc --quiet | gzip -9 > "${OUT_FILE}"
    )
elif command -v podman >/dev/null 2>&1; then
    OUT_DIR="$(cd "$(dirname "${OUT_FILE}")" && pwd)"
    OUT_BASE="$(basename "${OUT_FILE}")"
    podman run --rm \
        -v "${SRC_DIR}:/src:ro" \
        -v "${OUT_DIR}:/out" \
        localhost/edhersan-os:local \
        bash -c "cd /src && find . -mindepth 1 | sort | cpio -o -H newc --quiet | gzip -9 > '/out/${OUT_BASE}'"
else
    echo "ERROR: Neither cpio/gzip nor podman is available." >&2
    exit 1
fi

echo "Built ${OUT_FILE} ($(du -h "${OUT_FILE}" | cut -f1))"
