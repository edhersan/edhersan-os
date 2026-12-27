#!/usr/bin/env bash
set -ouex pipefail

KCM_VERSION="0.6.1"
SRC_URL="https://github.com/ledif/kcm_ublue/archive/refs/tags/v${KCM_VERSION}.tar.gz"
BUILD_DIR="/tmp/kcm_ublue"

dnf5 install -y \
    cmake \
    gcc-g++ \
    extra-cmake-modules \
    kf6-kauth-devel \
    kf6-kcmutils-devel \
    kf6-kcodecs-devel \
    kf6-kcolorscheme-devel \
    kf6-kconfig-devel \
    kf6-kconfigwidgets-devel \
    kf6-kcoreaddons-devel \
    kf6-ki18n-devel \
    kf6-kservice-devel \
    kf6-kwidgetsaddons-devel \
    qt6-qtbase-devel \
    qt6-qtdeclarative-devel \
    qt6-qttools-devel \
    gtest-devel

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"
curl -fsSL "${SRC_URL}" | tar -xz --strip-components=1 -C "${BUILD_DIR}"

cp -f /tmp/build_files/kcm_ublue.json "${BUILD_DIR}/src/kcm_ublue.json"

cmake -S "${BUILD_DIR}" -B "${BUILD_DIR}/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "${BUILD_DIR}/build" --target kcm_ublue -j"$(nproc)"

install -Dm0755 \
    "${BUILD_DIR}/build/bin/plasma/kcms/systemsettings/kcm_ublue.so" \
    /out/kcm_ublue.so

rm -rf "${BUILD_DIR}"
dnf5 clean all
