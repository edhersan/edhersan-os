#!/usr/bin/env bash
set -euo pipefail

# EdhersanOS (Dreamland) — Liquid Glass UI builder for Fedora 45 Plasma 6
# Clones, builds, and installs into /usr:
#   - Darkly (Bali10050/Darkly)
#   - kwin-effects-glass (4v3ngR/kwin-effects-glass)
#   - Plasma Control Centre (cesarconte/plasma-control-center)
#   - Andromeda Launcher (EliverLara/AndromedaLauncher)
#   - Panel Colorizer (luisbocanegra/plasma-panel-colorizer)

PLASMOIDS_ONLY=false
SKIP_DEPS=false
JOBS="$(nproc 2>/dev/null || echo 4)"

usage() {
    cat <<'EOF'
EdhersanOS — Liquid Glass UI Builder

Usage:
  sudo /usr/share/edhersanos/scripts/build-liquid-glass-ui.sh [OPTIONS]

Options:
  --plasmoids-only   Install only QML plasmoids (skip C++ builds & devel deps).
  --skip-deps        Skip installing Fedora 45 build dependencies via dnf5.
  --jobs <N>         Number of parallel build jobs (default: nproc).
  -h, --help         Show this help message and exit.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --plasmoids-only)
            PLASMOIDS_ONLY=true
            shift
            ;;
        --skip-deps)
            SKIP_DEPS=true
            shift
            ;;
        --jobs)
            JOBS="$2"
            shift 2
            ;;
        --jobs=*)
            JOBS="${1#*=}"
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

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: This script must be run as root (use sudo)." >&2
    exit 1
fi

if [[ "${PLASMOIDS_ONLY}" == "false" && "${SKIP_DEPS}" == "false" ]]; then
    echo ">> Installing Fedora 45 Plasma 6 / Qt6 / KF6 / KWin build dependencies..."
    dnf5 install -y --skip-unavailable \
        git \
        cmake \
        ninja-build \
        gcc-c++ \
        extra-cmake-modules \
        qt6-qtbase-devel \
        qt6-qtdeclarative-devel \
        qt6-qtsvg-devel \
        kf6-kcmutils-devel \
        kf6-kcolorscheme-devel \
        kf6-kconfig-devel \
        kf6-kconfigwidgets-devel \
        kf6-kcoreaddons-devel \
        kdecoration-devel \
        kf6-frameworkintegration-devel \
        kf6-kguiaddons-devel \
        kf6-ki18n-devel \
        kf6-kiconthemes-devel \
        kf6-kio-devel \
        kf6-kirigami-devel \
        kf6-kitemmodels-devel \
        kf6-kjobwidgets-devel \
        kf6-kstatusnotifieritem-devel \
        kf6-kwindowsystem-devel \
        kf6-kxmlgui-devel \
        kwin-devel \
        layer-shell-qt-devel \
        libdrm-devel \
        libepoxy-devel \
        libplasma-devel \
        plasma-workspace-devel \
        qt6-qtbase-private-devel \
        gettext \
        python3
fi

WORKDIR="$(mktemp -d -t edhersanos-ui-XXXXXX)"
FAILED_COMPONENTS=()
cleanup() {
    rm -rf "${WORKDIR}"
}
trap cleanup EXIT

cmake_build_install() {
    local name="$1"
    local repo="$2"
    shift 2
    local src="${WORKDIR}/${name}"
    echo ""
    echo ">> Building ${name} (${repo})..."
    if ! git clone --depth=1 "${repo}" "${src}"; then
        echo "ERROR: Could not clone ${repo}; skipping ${name}." >&2
        FAILED_COMPONENTS+=("${name}")
        return 0
    fi
    mkdir -p "${src}/build"
    if cmake -S "${src}" -B "${src}/build" \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_BUILD_TYPE=Release \
        "$@" \
        && cmake --build "${src}/build" --parallel "${JOBS}" \
        && cmake --install "${src}/build"; then
        echo "[OK] Installed ${name}."
    else
        echo "ERROR: Failed building ${name}." >&2
        FAILED_COMPONENTS+=("${name}")
    fi
}

install_andromeda() {
    local src="${WORKDIR}/AndromedaLauncher"
    echo ""
    echo ">> Installing AndromedaLauncher (EliverLara/AndromedaLauncher)..."
    if git clone --depth=1 https://github.com/EliverLara/AndromedaLauncher.git "${src}"; then
        local target="/usr/share/plasma/plasmoids/AndromedaLauncher"
        rm -rf "${target}"
        mkdir -p /usr/share/plasma/plasmoids
        if [[ -d "${src}/package" ]]; then
            cp -a "${src}/package" "${target}"
        else
            cp -a "${src}" "${target}"
            rm -rf "${target}/.git"
        fi
        chmod -R a+rX "${target}"
        echo "[OK] Installed AndromedaLauncher to ${target}."
    else
        echo "ERROR: Could not clone AndromedaLauncher." >&2
        FAILED_COMPONENTS+=("AndromedaLauncher")
    fi
}

# QML plasmoids
install_andromeda

if [[ "${PLASMOIDS_ONLY}" == "true" ]]; then
    echo ""
    echo ">> Plasmoids-only mode complete."
    exit 0
fi

# C++ Plasma 6 / KWin Liquid Glass components
cmake_build_install "Darkly" "https://github.com/Bali10050/Darkly.git" \
    -DBUILD_QT5=OFF -DBUILD_QT6=ON

cmake_build_install "kwin-effects-glass" "https://github.com/4v3ngR/kwin-effects-glass.git"

cmake_build_install "plasma-control-center" "https://github.com/cesarconte/plasma-control-center.git"

cmake_build_install "plasma-panel-colorizer" "https://github.com/luisbocanegra/plasma-panel-colorizer.git" \
    -DBUILD_PLUGIN=ON -DINSTALL_PLASMOID=ON

# Mirror EdhersanOS presets into Panel Colorizer built-in preset directory
PC_PRESETS_DIR="/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer/contents/ui/presets"
if [[ -d "${PC_PRESETS_DIR}" ]]; then
    for preset in edhersanos-liquid-glass-top edhersanos-liquid-glass-dock; do
        src_json="/usr/share/edhersanos/panel-colorizer/${preset}.json"
        if [[ -f "${src_json}" ]]; then
            mkdir -p "${PC_PRESETS_DIR}/${preset}"
            cp -a "${src_json}" "${PC_PRESETS_DIR}/${preset}/settings.json"
            chmod 0644 "${PC_PRESETS_DIR}/${preset}/settings.json"
            echo "[OK] Installed Panel Colorizer preset: ${preset}"
        fi
    done
fi

echo ""
if [[ "${#FAILED_COMPONENTS[@]}" -gt 0 ]]; then
    echo "============================================================" >&2
    echo " ERROR: Liquid Glass UI build failed for: ${FAILED_COMPONENTS[*]}" >&2
    echo "============================================================" >&2
    exit 1
fi
echo "============================================================"
echo " Liquid Glass UI components build finished (all 5 OK)."
echo " Run 'edhersan apply-theme' in Plasma and log out/in to apply."
echo "============================================================"
