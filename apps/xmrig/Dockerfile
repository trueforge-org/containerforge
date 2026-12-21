# Cryptominer image: policy review of this app is still open, see plan.md section 10.
# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG PACKAGE_VERSION

USER root

# hadolint ignore=DL3008,DL3015
RUN test "${PACKAGE_VERSION%%+*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "xmrig=${PACKAGE_VERSION}" \
    && mkdir -p /usr/share/licenses/xmrig \
    && cp /usr/share/doc/xmrig/copyright /usr/share/licenses/xmrig/copyright \
    && apt-get purge -y --auto-remove \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY --chmod=0755 start.sh /start.sh

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME ["/config"]

EXPOSE 8080

CMD ["/start.sh"]
