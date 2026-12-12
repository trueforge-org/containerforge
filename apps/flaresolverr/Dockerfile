FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION

# UNVERIFIED: the chromium profile and crash-report location under HOME (upstream used /app).
ENV \
    HOME=/config \
    PIP_CACHE_DIR=/tmp/pip \
    PYTHONDONTWRITEBYTECODE=1

USER root

# Ubuntu ships chromium only as a snap stub, so chromium and chromium-driver come from the Debian trixie
# archive, as in apps/chromium. Only these two packages are pinned to Debian.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends debian-archive-keyring; \
    printf '%s\n' \
        'Types: deb' \
        'URIs: http://deb.debian.org/debian' \
        'Suites: trixie trixie-updates' \
        'Components: main' \
        'Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg' \
        '' \
        'Types: deb' \
        'URIs: http://deb.debian.org/debian-security' \
        'Suites: trixie-security' \
        'Components: main' \
        'Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg' \
        > /etc/apt/sources.list.d/debian-trixie.sources; \
    printf '%s\n' \
        'Package: *' \
        'Pin: release o=Debian' \
        'Pin-Priority: 100' \
        '' \
        'Package: chromium chromium-common chromium-driver chromium-sandbox' \
        'Pin: release o=Debian' \
        'Pin-Priority: 600' \
        > /etc/apt/preferences.d/debian-chromium; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        chromium \
        chromium-driver \
        dumb-init \
        procps \
        xauth \
        xvfb; \
    rm -f /etc/apt/sources.list.d/debian-trixie.sources /etc/apt/preferences.d/debian-chromium; \
    mkdir -p /app; \
    cp -L /usr/bin/chromedriver /app/chromedriver; \
    rm -f /usr/bin/chromedriver; \
    rm -rf /var/lib/apt/lists/*

# Source build from the release tag. Upstream publishes no arm64 asset, so both arches build from source.
# UNVERIFIED: archive URL pattern and extracted directory name for the v-prefixed tag.
RUN set -eux; \
    mkdir -p /app; \
    curl -fsSL -o /tmp/flaresolverr.tar.gz \
      "https://github.com/FlareSolverr/FlareSolverr/archive/refs/tags/v${VERSION}.tar.gz"; \
    tar -xzf /tmp/flaresolverr.tar.gz -C /tmp; \
    mv "/tmp/FlareSolverr-${VERSION}" /app/flaresolverr; \
    rm -f /tmp/flaresolverr.tar.gz

# Build-time venv inside /app (not the base's /app/venv). Runtime only reads it.
# undetected_chromedriver patches /app/chromedriver in place at runtime, which a read-only rootfs forbids,
# so the same patch is applied here at build time (it is skipped once the binary carries its marker).
# UNVERIFIED: Python 3.15 (upstream uses 3.11). selenium and undetected-chromedriver compatibility is untested.
RUN set -eux; \
    /usr/local/bin/python -m venv /app/flaresolverr/venv; \
    /app/flaresolverr/venv/bin/pip install --no-cache-dir -r /app/flaresolverr/requirements.txt; \
    HOME=/tmp /app/flaresolverr/venv/bin/python -c "import sys; sys.path.insert(0, '/app/flaresolverr/src'); from undetected_chromedriver.patcher import Patcher; Patcher(executable_path='/app/chromedriver').patch_exe()"; \
    mkdir -p /usr/share/licenses/flaresolverr; \
    cp /app/flaresolverr/LICENSE /usr/share/licenses/flaresolverr/LICENSE; \
    mkdir -p /config; \
    chown apps:apps /config; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    rm -rf /tmp/* /root/.cache

USER apps
COPY --chmod=0755 . /

WORKDIR /app/flaresolverr
EXPOSE 8191
VOLUME /config

ENTRYPOINT ["/usr/bin/dumb-init", "--"]
CMD ["/start.sh"]
