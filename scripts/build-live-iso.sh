#!/usr/bin/env bash
set -euo pipefail

# EdhersanOS (Dreamland) — Mutable Fedora KDE Plasma Live ISO builder
# Uses livemedia-creator (--make-iso --no-virt) with kickstart/edhersanos-dreamland.ks.
#
# Prerequisites on a Fedora host (or privileged Fedora container):
#   sudo dnf5 install -y lorax-lmc-novirt pykickstart squashfs-tools xorriso rsync

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
KS_FILE="${REPO_ROOT}/kickstart/edhersanos-dreamland.ks"
SYSTEM_FILES_DIR="${REPO_ROOT}/system_files"
STAGE_ROOT="/tmp/edhersanos-src"
STAGED_SYSFILES="${STAGE_ROOT}/system_files"

RELEASEVER="${RELEASEVER:-45}"
OUTPUT_DIR="${REPO_ROOT}/output"
ISO_NAME="edhersanOS-dreamland.iso"
VOLID="EdhersanOS-Dreamland"
DRY_RUN=false

usage() {
    cat <<'EOF'
EdhersanOS (Dreamland) — Live ISO Builder

Usage:
  sudo ./scripts/build-live-iso.sh [OPTIONS]

Options:
  --releasever <ver>   Fedora release version (default: 45, or RELEASEVER env var).
  --output <dir>       Output directory for the ISO (default: ./output).
  --iso-name <name>    ISO filename (default: edhersanOS-dreamland.iso).
  --volid <volid>      ISO volume ID (default: EdhersanOS-Dreamland).
  --dry-run            Validate Kickstart and print the livemedia-creator command without building.
  -h, --help           Show this help message and exit.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --releasever)
            RELEASEVER="$2"
            shift 2
            ;;
        --releasever=*)
            RELEASEVER="${1#*=}"
            shift
            ;;
        --output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --iso-name)
            ISO_NAME="$2"
            shift 2
            ;;
        --volid)
            VOLID="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "ERROR: Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ ! -f "${KS_FILE}" ]]; then
    echo "ERROR: Kickstart file not found at ${KS_FILE}" >&2
    exit 1
fi

if [[ ! -d "${SYSTEM_FILES_DIR}" ]]; then
    echo "ERROR: system_files directory not found at ${SYSTEM_FILES_DIR}" >&2
    exit 1
fi

if ! find "${SYSTEM_FILES_DIR}" -mindepth 1 -print -quit | grep -q .; then
    echo "ERROR: system_files directory is empty at ${SYSTEM_FILES_DIR}" >&2
    exit 1
fi

# Validate required host tools
MISSING_CMDS=()
for cmd in livemedia-creator ksvalidator mksquashfs xorriso rsync; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        MISSING_CMDS+=("${cmd}")
    fi
done

if [[ "${#MISSING_CMDS[@]}" -gt 0 ]]; then
    echo "ERROR: Missing required build tools: ${MISSING_CMDS[*]}" >&2
    echo "Install them on Fedora with:" >&2
    echo "  sudo dnf5 install -y lorax-lmc-novirt pykickstart squashfs-tools xorriso rsync" >&2
    exit 1
fi

# Warn if host OS does not match target Fedora release when using --no-virt
HOST_ID=""
HOST_VER=""
if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    HOST_ID="$(. /etc/os-release && echo "${ID:-}")"
    # shellcheck disable=SC1091
    HOST_VER="$(. /etc/os-release && echo "${VERSION_ID:-}")"
fi
if [[ -z "${HOST_VER}" ]] && command -v rpm >/dev/null 2>&1; then
    RPM_FEDORA="$(rpm -E %fedora 2>/dev/null || true)"
    if [[ -n "${RPM_FEDORA}" && "${RPM_FEDORA}" != "%fedora" ]]; then
        HOST_VER="${RPM_FEDORA}"
    fi
fi

if [[ "${HOST_ID}" != "fedora" || "${HOST_VER}" != "${RELEASEVER}" ]]; then
    echo "============================================================" >&2
    echo " WARNING: Host mismatch detected for livemedia-creator --no-virt" >&2
    echo "   Target release: Fedora ${RELEASEVER}" >&2
    echo "   Detected host:  ${HOST_ID:-unknown} ${HOST_VER:-unknown}" >&2
    echo "   livemedia-creator --no-virt requires a matching Fedora ${RELEASEVER}" >&2
    echo "   environment to avoid package/anaconda incompatibilities." >&2
    echo "   Recommended: build inside mock or a Fedora ${RELEASEVER} host/VM/container:" >&2
    echo "     mock -r fedora-${RELEASEVER}-x86_64 --init" >&2
    echo "============================================================" >&2
fi

# Validate Kickstart syntax
echo ">> Validating Kickstart: ${KS_FILE} (target: Fedora ${RELEASEVER})"
if ! ksvalidator -v "F${RELEASEVER}" "${KS_FILE}" 2>/dev/null; then
    echo ">> NOTE: Host pykickstart does not recognize -v F${RELEASEVER}; validating with default dialect..."
    ksvalidator "${KS_FILE}"
fi

# Prepare temporary result directory on /var/tmp (disk-backed, avoiding 16 GiB /tmp tmpfs)
RESULT_DIR="$(mktemp -d -p /var/tmp edhersanos-lmc-XXXXXX)"
STAGED_BY_SCRIPT=false
cleanup() {
    if [[ "${STAGED_BY_SCRIPT}" == "true" ]]; then
        rm -rf "${STAGE_ROOT}"
    fi
    rm -rf "${RESULT_DIR}"
}
trap cleanup EXIT

LMC_CMD=(
    livemedia-creator
    --ks "${KS_FILE}"
    --no-virt
    --resultdir "${RESULT_DIR}"
    --project "EdhersanOS-dreamland"
    --make-iso
    --volid "${VOLID}"
    --iso-only
    --iso-name "${ISO_NAME}"
    "--releasever=${RELEASEVER}"
    --nomacboot
)

if [[ "${DRY_RUN}" == "true" ]]; then
    echo ""
    echo ">> Dry run complete. Staging target: ${STAGED_SYSFILES}"
    echo ">> Command that would be executed:"
    printf '  %q' "${LMC_CMD[@]}"
    echo ""
    exit 0
fi

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: Building the Live ISO requires root privileges (use sudo)." >&2
    exit 1
fi

# Stage system_files/ with clean root:root ownership and without user SELinux contexts
echo ">> Staging system_files/ into ${STAGED_SYSFILES}..."
rm -rf "${STAGE_ROOT}"
mkdir -p "${STAGED_SYSFILES}"
chmod 0755 "${STAGE_ROOT}" "${STAGED_SYSFILES}"
STAGED_BY_SCRIPT=true
rsync -a --keep-dirlinks --no-owner --no-group --no-acls --no-xattrs \
    "${SYSTEM_FILES_DIR}/" "${STAGED_SYSFILES}/"

if ! find "${STAGED_SYSFILES}" -mindepth 1 -print -quit | grep -q .; then
    echo "ERROR: Staged system_files directory is empty at ${STAGED_SYSFILES}" >&2
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"
# livemedia-creator requires --resultdir not to exist when invoked
rmdir "${RESULT_DIR}"

# Clear any stale Anaconda 45 error state from a previous --no-virt run on this host
rm -f /run/anaconda/installation-error-msg

echo ">> Running livemedia-creator..."
"${LMC_CMD[@]}"

ISO_SRC="${RESULT_DIR}/${ISO_NAME}"
ISO_DEST="${OUTPUT_DIR}/${ISO_NAME}"
if [[ ! -f "${ISO_SRC}" ]]; then
    echo "ERROR: Expected ISO not found at ${ISO_SRC}" >&2
    exit 1
fi

mv -f "${ISO_SRC}" "${ISO_DEST}"
(
    cd "${OUTPUT_DIR}"
    sha256sum "${ISO_NAME}" > "${ISO_NAME}.sha256"
)

echo ""
echo "============================================================"
echo " Live ISO built successfully!"
echo "   ISO:      ${ISO_DEST}"
echo "   Checksum: ${ISO_DEST}.sha256"
echo "============================================================"
