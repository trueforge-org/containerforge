FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH

ENV TITLE=Firefox \
    HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache \
    MOZ_CRASHREPORTER_DISABLE=1 \
    MOZ_DISABLE_AUTO_SAFE_MODE=1

USER root

# Install the Mozilla tarball for the target arch.
RUN set -eux; \
    mkdir -p /app; \
    case "${TARGETARCH}" in \
      amd64) MOZ_ARCH=linux-x86_64 ;; \
      arm64) MOZ_ARCH=linux-aarch64 ;; \
      *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/firefox.tar.xz \
      "https://archive.mozilla.org/pub/firefox/releases/${VERSION}/${MOZ_ARCH}/en-US/firefox-${VERSION}.tar.xz"; \
    tar -xJf /tmp/firefox.tar.xz -C /app; \
    ln -s /app/firefox/firefox /usr/local/bin/firefox; \
    rm -f /tmp/firefox.tar.xz

COPY --chmod=0755 . /

# Telemetry and first-run prefs.
RUN set -eux; \
    install -D -m 0644 /defaults/firefox.js /app/firefox/browser/defaults/preferences/firefox.js; \
    rm -rf /tmp/*

USER apps

EXPOSE 3001

VOLUME /config

CMD [""]
