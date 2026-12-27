FROM ghcr.io/ublue-os/aurora-dx-nvidia-open:stable AS kcm-builder

RUN --mount=type=bind,source=build_files,target=/tmp/build_files \
    --mount=type=cache,dst=/var/cache \
    /tmp/build_files/build-kcm-ublue.sh

FROM ghcr.io/ublue-os/aurora-dx-nvidia-open:stable

COPY system_files/ /
COPY --from=kcm-builder /out/kcm_ublue.so /usr/lib64/qt6/plugins/plasma/kcms/systemsettings/kcm_ublue.so

RUN --mount=type=bind,source=build_files,target=/tmp/build_files \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    /tmp/build_files/build.sh

RUN bootc container lint
