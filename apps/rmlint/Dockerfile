FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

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
