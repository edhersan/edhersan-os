FROM ghcr.io/ublue-os/aurora-dx-nvidia-open:stable

COPY system_files/ /

RUN --mount=type=bind,source=build_files,target=/tmp/build_files \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    /tmp/build_files/build.sh

RUN bootc container lint
