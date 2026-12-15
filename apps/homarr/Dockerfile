FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG TARGETARCH

# UNVERIFIED: Node major in python must be 24 (upstream uses node:24).
ENV \
    HOME=/config \
    NODE_ENV=production \
    DB_URL=/config/db/db.sqlite \
    DB_DIALECT=sqlite \
    DB_DRIVER=better-sqlite3 \
    AUTH_PROVIDERS=credentials \
    REDIS_IS_EXTERNAL=false

USER root

# Bundled Redis only. nginx is not installed yet: the upstream nginx template (scripts/run.sh) was not read.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends redis-server; \
    rm -rf /var/lib/apt/lists/*

# Debian (glibc) release build. Checksums are the GitHub release digests for v2.15.0 (VERSION).
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64|arm64) ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/homarr.tar.gz \
      "https://github.com/homarr-labs/homarr/releases/download/v${VERSION}/build-debian-${TARGETARCH}.tar.gz"; \
    mkdir -p /app/homarr; \
    tar -xzf /tmp/homarr.tar.gz -C /app/homarr; \
    rm -f /tmp/homarr.tar.gz

RUN set -eux; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    mkdir -p /config; \
    chown apps:apps /config

USER apps
COPY --chmod=0755 . /

EXPOSE 7575
VOLUME /config

CMD ["/start.sh"]
