FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG PACKAGE_VERSION

USER root

# Check the package is Kodi ${VERSION} (strip the epoch and the +dfsg suffix), then install it pinned.
# hadolint ignore=DL3008,DL3015
RUN V="${PACKAGE_VERSION#*:}" \
    && test "${V%%+*}" = "${VERSION}" \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        "kodi=${PACKAGE_VERSION}" \
        "kodi-bin=${PACKAGE_VERSION}" \
        "kodi-data=${PACKAGE_VERSION}" \
        xvfb \
        libgl1-mesa-dri \
    && mkdir -p /usr/share/licenses/kodi-headless \
    && cp /usr/share/doc/kodi-bin/copyright /usr/share/licenses/kodi-headless/copyright \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENV HOME=/config \
    XDG_RUNTIME_DIR=/tmp/runtime \
    XDG_CACHE_HOME=/tmp/cache \
    DISPLAY=:99

COPY --chmod=0755 . /

USER apps

# 8080 web UI, 9090 websocket, 9777/udp event server
EXPOSE 8080 9090 9777/udp
VOLUME /config

HEALTHCHECK CMD ["/healthcheck.sh"]

CMD ["/start.sh"]
