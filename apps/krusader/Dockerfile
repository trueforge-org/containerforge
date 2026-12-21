# Ubuntu 26.04 (resolute) archive: krusader 2:2.9.0-2build2; xvfb, fluxbox, x11vnc, novnc, websockify, dbus-x11 and fonts-dejavu-core are in the archive for amd64 and arm64.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG PACKAGE_VERSION

USER root

ENV HOME=/config DATA_DIR=/config/krusader

# hadolint ignore=DL3008,DL3015
# The apt epoch ("2:") is not part of the upstream version, so strip it before comparing.
RUN upstream="${PACKAGE_VERSION#*:}" && test "${upstream%%-*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "krusader=${PACKAGE_VERSION}" \
        xvfb \
        fluxbox \
        x11vnc \
        novnc \
        websockify \
        dbus-x11 \
        fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY --chmod=0755 . /

USER apps
WORKDIR /config

EXPOSE 8080
VOLUME /config

CMD ["/start.sh"]
