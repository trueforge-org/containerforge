FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d AS jbig2enc

# Pinned to the 0.32 tag (commit 309b2d55c7dfdcf0ab6afccb6d88834afc0bf2c0).
USER root
WORKDIR /tmp/jbig2enc
RUN apt-get update && apt-get install -y --no-install-recommends \
        autoconf \
        automake \
        build-essential \
        ca-certificates \
        git \
        libleptonica-dev \
        libtool \
        pkg-config \
    && rm -rf /var/lib/apt/lists/* \
    && git clone https://github.com/agl/jbig2enc . \
    && git checkout 309b2d55c7dfdcf0ab6afccb6d88834afc0bf2c0 \
    && ./autogen.sh \
    && ./configure \
    && make \
    && install -Dm755 src/jbig2 /usr/local/bin/jbig2enc

USER apps

FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

ARG VERSION=1.0.2

ENV \
    FLASK_APP=/app/prpdf/prpdf.py \
    FLASK_RUN_HOST=0.0.0.0 \
    FLASK_RUN_PORT=5000 \
    WORKDIR=/config

USER root
WORKDIR /app

# Replaces the upstream builder stage (Ghostscript 10.03.1 and jbig2enc were compiled from source).
# jbig2enc is not in the Ubuntu 26.04 archive, so it is built from source in its own stage at a pinned tag.
# UNVERIFIED: apt versions of ghostscript on this base; compare output with upstream before opening the PR.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ghostscript \
        libopenjp2-7 \
        poppler-utils \
        qpdf \
        tesseract-ocr \
        tesseract-ocr-deu \
    && rm -rf /var/lib/apt/lists/*

COPY --from=jbig2enc /usr/local/bin/jbig2enc /usr/local/bin/jbig2enc

# Fetch the source at the release tag. No checksum is published, so the tag is the pin.
# Python deps are installed at build time into /app/venv (read-only at runtime).
# requirements.txt is unpinned upstream; pinning is an open decision (see plan section 10).
RUN mkdir -p /tmp/src /app/prpdf \
    && curl -fsSL "https://github.com/maschhoff/pdfscanexplorer/archive/refs/tags/${VERSION}.tar.gz" \
        | tar -xz -C /tmp/src --strip-components=1 \
    && cp -a /tmp/src/. /app/prpdf/ \
    && /app/venv/bin/pip install --requirement /app/prpdf/requirements.txt \
    && install -Dm644 /tmp/src/LICENSE /usr/share/licenses/prpdf/LICENSE \
    && chown -R root:root /app && chmod -R 755 /app \
    && ln -s /config/Archiv /Archiv \
    && rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 5000
VOLUME /config
