# The release tarball ships the compiled frontend, translations and a requirements.txt, so no Node build is needed.

ARG VERSION=3.5.1
# SHA-256 of the v3.5.1 release tarball, taken from the GitHub release asset digest (no checksum file is published).
ARG SOURCE_SHA256="51fcc4e9ca436c46b3253fa84e90a5392625213ce09ce301cbcded679f2009cb"

# Source stage: download the release tarball once and verify it.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS source

ARG VERSION
ARG SOURCE_SHA256

USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends xz-utils; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /src; \
    curl -fsSL -o /tmp/paperless.tar.xz \
      "https://github.com/paperless-ngx/paperless-ngx/releases/download/v${VERSION}/paperless-ngx-v${VERSION}.tar.xz"; \
    echo "${SOURCE_SHA256}  /tmp/paperless.tar.xz" | sha256sum -c -; \
    tar -xJf /tmp/paperless.tar.xz --strip-components=1 -C /src; \
    rm -f /tmp/paperless.tar.xz

# Runtime stage.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

ENV \
    PNGX_CONTAINERIZED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    UV_CACHE_DIR=/tmp/uv \
    PAPERLESS_DATA_DIR=/config/data \
    PAPERLESS_MEDIA_ROOT=/config/media \
    PAPERLESS_CONSUMPTION_DIR=/config/consume \
    PAPERLESS_EXPORT_DIR=/config/export \
    PAPERLESS_BIND_ADDR=0.0.0.0 \
    PAPERLESS_PORT=8000

USER root

# Runtime packages from upstream, minus gosu (USER apps replaces the s6 drop).
# UNVERIFIED: the jbig2enc .deb from paperless-ngx/builder is not installed yet (asset name and checksum not fetched).
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        curl \
        tzdata \
        fonts-liberation \
        gettext \
        ghostscript \
        gnupg \
        icc-profiles-free \
        postgresql-client \
        mariadb-client \
        tesseract-ocr \
        tesseract-ocr-eng \
        tesseract-ocr-deu \
        tesseract-ocr-fra \
        tesseract-ocr-ita \
        tesseract-ocr-spa \
        unpaper \
        pngquant \
        jbig2dec \
        libxml2-16 \
        libxslt1.1 \
        qpdf \
        file \
        libmagic1 \
        media-types \
        zlib1g \
        poppler-utils; \
    rm -rf /var/lib/apt/lists/*

COPY --from=source /src /app

# Python dependencies from the release tarball's requirements.txt.
# Build tools are only needed for sdists without wheels (mysqlclient, langdetect, ...) and are purged again.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends build-essential pkg-config libmariadb-dev libpq-dev libxml2-dev libxslt1-dev libmagic-dev libzstd-dev; \
    pip install --no-cache-dir --requirement /app/requirements.txt; \
    apt-get purge -y --auto-remove build-essential pkg-config libmariadb-dev libpq-dev libxml2-dev libxslt1-dev libmagic-dev libzstd-dev; \
    apt-get install -y --no-install-recommends libmariadb3 libpq5; \
    rm -rf /var/lib/apt/lists/* /tmp/*

# collectstatic and compilemessages need settings at build time only. Data goes to /tmp and is removed.
RUN set -eux; \
    mkdir -p /tmp/build-data /tmp/build-media; \
    cd /app/src; \
    PAPERLESS_SECRET_KEY=build-only \
    PAPERLESS_DATA_DIR=/tmp/build-data \
    PAPERLESS_MEDIA_ROOT=/tmp/build-media \
      python manage.py collectstatic --no-input; \
    PAPERLESS_SECRET_KEY=build-only \
    PAPERLESS_DATA_DIR=/tmp/build-data \
    PAPERLESS_MEDIA_ROOT=/tmp/build-media \
      python manage.py compilemessages; \
    rm -rf /tmp/*

RUN set -eux; \
    chown -R root:root /app; \
    chmod -R 755 /app; \
    mkdir -p /config; \
    chown apps:apps /config

USER apps
COPY --chmod=0755 . /

EXPOSE 8000
VOLUME /config

CMD ["/start.sh"]
