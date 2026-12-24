#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DISK_IMAGE="${1:-${REPO_ROOT}/output/qcow2/disk.qcow2}"
VM_STATE_DIR="$(dirname "${DISK_IMAGE}")"
SERIAL_LOG="${VM_STATE_DIR}/serial.log"
EFIVARS_FILE="${VM_STATE_DIR}/efivars.fd"

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "ERROR: qemu-system-x86_64 not found. Install it with: brew install qemu" >&2
    exit 1
fi

if [[ ! -f "${DISK_IMAGE}" ]]; then
    echo "ERROR: Disk image not found: ${DISK_IMAGE}" >&2
    echo "Generate or download output/qcow2/disk.qcow2 first." >&2
    exit 1
fi

QEMU_BIN="$(command -v qemu-system-x86_64)"
QEMU_PREFIX_SHARE="$(cd "$(dirname "${QEMU_BIN}")/.." && pwd)/share/qemu"

UEFI_CODE=""
for candidate in \
    "/opt/homebrew/share/qemu/edk2-x86_64-code.fd" \
    "/usr/local/share/qemu/edk2-x86_64-code.fd" \
    "${QEMU_PREFIX_SHARE}/edk2-x86_64-code.fd"; do
    if [[ -f "${candidate}" ]]; then
        UEFI_CODE="${candidate}"
        break
    fi
done

if [[ -z "${UEFI_CODE}" ]]; then
    echo "ERROR: Could not find edk2-x86_64-code.fd UEFI firmware." >&2
    exit 1
fi

QEMU_ARGS=(
    -name "EdhersanOS"
    -machine q35
    -accel "tcg,thread=multi"
    -cpu max
    -smp 4
    -m 6144
    -drive "if=pflash,format=raw,readonly=on,file=${UEFI_CODE}"
)

UEFI_VARS_TEMPLATE="$(dirname "${UEFI_CODE}")/edk2-i386-vars.fd"
if [[ -f "${UEFI_VARS_TEMPLATE}" ]]; then
    if [[ ! -f "${EFIVARS_FILE}" ]]; then
        cp "${UEFI_VARS_TEMPLATE}" "${EFIVARS_FILE}"
    fi
    QEMU_ARGS+=(-drive "if=pflash,format=raw,file=${EFIVARS_FILE}")
fi

QEMU_ARGS+=(
    -drive "file=${DISK_IMAGE},format=qcow2,if=virtio"
    -vga virtio
    -display cocoa
    -nic "user,model=virtio-net-pci,hostfwd=tcp::2222-:22"
    -device virtio-rng-pci
    -device qemu-xhci
    -device usb-tablet
    -device usb-kbd
    -serial "file:${SERIAL_LOG}"
)

echo "Starting EdhersanOS VM..."
echo "  Disk:       ${DISK_IMAGE}"
echo "  UEFI code:  ${UEFI_CODE}"
echo "  Serial log: ${SERIAL_LOG}"
echo "  SSH:        ssh -p 2222 edhersan@localhost  (password: edhersan)"

exec "${QEMU_BIN}" "${QEMU_ARGS[@]}"
