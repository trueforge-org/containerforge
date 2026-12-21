# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG PACKAGE_VERSION

USER root

# Pinned Ubuntu package, guarded against VERSION like apps/valkey.
# hadolint ignore=DL3008,DL3015
RUN test "${PACKAGE_VERSION%%-*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "apache2=${PACKAGE_VERSION}" \
    && apt-get purge -y --auto-remove \
    && test -f /usr/lib/apache2/modules/mod_dav_fs.so \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

USER apps

ENV AUTH_TYPE=Basic \
    LOCATION=/ \
    PUMASK=0022 \
    REALM=WebDAV \
    SERVER_NAMES=localhost

COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 8080
VOLUME /config
VOLUME /data

CMD ["/start.sh"]
