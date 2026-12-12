FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG VENDOR

USER root

# Install the release wheel into the base venv at /app/venv.
# UNVERIFIED: no checksum asset is published upstream; this gap is recorded in the PR.
# UNVERIFIED: the wheel's Requires-Python against Python 3.15.2 is not checked.
RUN set -eux; \
    curl -fsSL -o "/tmp/gphotos_sync-${VERSION}-py3-none-any.whl" \
        "https://github.com/gilesknap/gphotos-sync/releases/download/${VERSION}/gphotos_sync-${VERSION}-py3-none-any.whl"; \
    /app/venv/bin/pip install --no-cache-dir "/tmp/gphotos_sync-${VERSION}-py3-none-any.whl"; \
    DIST_INFO="$(find /app/venv/lib -maxdepth 4 -type d -name 'gphotos_sync-*.dist-info' | head -n 1)"; \
    mkdir -p /usr/share/licenses/googlephotossync; \
    find "${DIST_INFO}" -maxdepth 2 -type f -iname 'LICENSE*' -exec cp {} /usr/share/licenses/googlephotossync/ \; ; \
    chown -R apps:apps /app/venv; \
    chmod -R 755 /app/venv; \
    rm -f "/tmp/gphotos_sync-${VERSION}-py3-none-any.whl"

USER apps
COPY --chmod=0755 . /

ENV PATH=/app/venv/bin:$PATH \
    HOME=/config

ENTRYPOINT ["/start.sh"]
CMD ["--version"]

VOLUME /config
