FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG PACKAGE_VERSION

USER root

# hadolint ignore=DL3008,DL3015
RUN test "${PACKAGE_VERSION%%-*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "rmlint=${PACKAGE_VERSION}" && \
    # UNVERIFIED: copyright path of the rmlint package, confirm in the built image
    mkdir -p /usr/share/licenses/rmlint && \
    cp /usr/share/doc/rmlint/copyright /usr/share/licenses/rmlint/ && \
    apt-get purge -y --auto-remove \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp \
    XDG_CONFIG_HOME=/config

USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME /config

CMD ["/start.sh"]
