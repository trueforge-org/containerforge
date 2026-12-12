FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG TARGETARCH
# sha256 of the amd64 .deb. Upstream publishes no checksum, so this was computed from the v0.8.6 release asset (14344966 bytes).
ARG SEEDSYNC_DEB_SHA256=e6908237b7ff1cdeb1a6deb66baa54b74fb3107ee1e1147bc31dbd3376eea12a

ENV HOME=/tmp
USER root

# Only packages missing from the base (verify with dpkg -l on the first build).
# Ubuntu resolute (26.04) ships p7zip as 7zip (provides p7zip-full) and the RAR codec as 7zip-rar (multiverse).
RUN apt-get update && apt-get install -y --no-install-recommends \
        lftp \
        openssh-client \
        7zip \
        7zip-rar \
        bzip2 \
        curl \
        libnss-wrapper \
    && rm -rf /var/lib/apt/lists/*

# Route A: amd64 .deb (arm64 has no upstream .deb, so image-all is amd64 only).
# The deb installs a PyInstaller bundle to /usr/lib/seedsync (seedsync executable, scanfs, html/), so it
# carries its own interpreter and needs no /app/venv. The bundle is moved to /app/seedsync.
RUN curl -fsSL -o /tmp/seedsync.deb "https://github.com/ipsingh06/seedsync/releases/download/v${VERSION}/seedsync_${VERSION}_${TARGETARCH}.deb" \
    && echo "${SEEDSYNC_DEB_SHA256}  /tmp/seedsync.deb" | sha256sum -c - \
    && dpkg-deb -x /tmp/seedsync.deb /tmp/seedsync-root \
    && mv /tmp/seedsync-root/usr/lib/seedsync /app/seedsync \
    && rm -rf /tmp/seedsync-root /tmp/seedsync.deb

# Default config: generated at build time, then the upstream sed sets local_path to /downloads/.
# The binary writes the default settings.cfg on startup, then exits non-zero with "Config is incomplete" (the
# default has placeholder remote values and --exit turns that into an error). That is expected, so ignore the exit
# code and require the file instead.
RUN mkdir -p /tmp/seedsync-defaults /app/seedsync/defaults \
    && { /app/seedsync/seedsync -c /tmp/seedsync-defaults --html / --scanfs / --exit || true; } \
    && test -s /tmp/seedsync-defaults/settings.cfg \
    && sed 's|local_path = <replace me>|local_path = /downloads/|' /tmp/seedsync-defaults/settings.cfg > /app/seedsync/defaults/settings.cfg \
    && rm -rf /tmp/seedsync-defaults

RUN chown -R root:root /app && chmod -R 755 /app \
    && rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8800
VOLUME /config
WORKDIR /config
