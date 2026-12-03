FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

# renovate: datasource=pypi depName=owi2plex versioning=pep440
ARG VERSION=0.1a14
# Set from docker-bake.hcl (supercronic release digests). With an empty value the build fails closed.
ARG SUPERCRONIC_VERSION
ARG SUPERCRONIC_SHA256_AMD64=""
ARG SUPERCRONIC_SHA256_ARM64=""
ARG TARGETARCH

ENV \
    HOME=/config \
    TZ=Etc/UTC \
    PATH="/app/venv/bin:${PATH}"

USER root

COPY defaults/requirements.txt /tmp/requirements.txt

# Build deps are kept as a fallback for any pin without a wheel. They are purged in the same RUN.
# owi2plex is installed with --no-deps because its exact requires_dist pins (click 7.0, lxml 4.3.2, pyyaml 5.1.2) conflict with requirements.txt; requirements.txt owns the dependency set.
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        libxml2-16 \
        libxml2-dev \
        libxslt1-dev \
        libxslt1.1 \
    && /app/venv/bin/pip install --no-cache-dir \
        --requirement /tmp/requirements.txt \
    && /app/venv/bin/pip install --no-cache-dir --no-deps \
        "owi2plex==${VERSION}" \
    && apt-get purge -y --auto-remove build-essential libxml2-dev libxslt1-dev \
    && rm -rf /var/lib/apt/lists/* /tmp/*

# Scheduler that runs as a normal user (no root needed, unlike the Debian cron daemon).
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) sha="${SUPERCRONIC_SHA256_AMD64}" ;; \
        arm64) sha="${SUPERCRONIC_SHA256_ARM64}" ;; \
        *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /usr/local/bin/supercronic \
        "https://github.com/aptible/supercronic/releases/download/${SUPERCRONIC_VERSION}/supercronic-linux-${TARGETARCH}"; \
    echo "${sha}  /usr/local/bin/supercronic" | sha256sum -c -; \
    chmod 0755 /usr/local/bin/supercronic; \
    chown -R root:root /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

VOLUME /config
WORKDIR /config
