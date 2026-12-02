# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG PACKAGE_VERSION

USER root

# UNVERIFIED: Redis apt repository URL, keyring path, sources line and package names come from the plan.
# Confirm them against the official Redis install docs before merge.
# hadolint ignore=DL3008,DL3015
RUN upstream="${PACKAGE_VERSION#*:}" && test "${upstream%%-*}" = "${VERSION}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg && \
    curl -fsSL https://packages.redis.io/gpg | gpg --dearmor -o /usr/share/keyrings/redis-archive-keyring.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/redis-archive-keyring.gpg] https://packages.redis.io/deb $(. /etc/os-release && echo "$VERSION_CODENAME") main" > /etc/apt/sources.list.d/redis.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        "redis-server=${PACKAGE_VERSION}" \
        "redis-tools=${PACKAGE_VERSION}" \
    && redis-server --version | grep -q "v=${VERSION}" \
    && apt-get purge -y --auto-remove \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY --chmod=0755 start.sh /start.sh

ENV REDIS_PORT=6379 \
    REDIS_DATA_DIR=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 6379
VOLUME /config

CMD ["/start.sh"]
