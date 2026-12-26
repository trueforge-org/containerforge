# UNVERIFIED: base tag and digest copied from the openaudible plan (ghcr.io manifest read 2026-11-24); re-check before building.
# Inherits KasmVNC (openbox, 3000/3001, /config as HOME) from apps/kasmvnc, which owns /start.sh.
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:a610a86223e782a96f89dacd9a8deed1ba720cf60db70c70cdddf871a01c433d

ARG VERSION
ARG PACKAGE_VERSION
USER root

# hadolint ignore=DL3008,DL3015
# Debian versions carry "+dfsg" before the "-revision", so strip both "+" and "-" to compare the upstream version.
RUN test "${PACKAGE_VERSION%%[+-]*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "prusa-slicer=${PACKAGE_VERSION}" && \
    mkdir -p /usr/share/licenses/prusaslicer-novnc && \
    cp /usr/share/doc/prusa-slicer/copyright /usr/share/licenses/prusaslicer-novnc/ && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENV MESA_SHADER_CACHE_DIR=/tmp/mesa \
    XDG_CACHE_HOME=/tmp/.cache

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 3001
