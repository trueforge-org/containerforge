
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

USER root
WORKDIR /app

# Upstream publishes no checksum, so the archive is pinned to VERSION only.
RUN echo "*** Installing py-kms ***" && \
  curl -fsSL -o /tmp/py-kms.tar.gz \
    "https://github.com/Py-KMS-Organization/py-kms/archive/refs/tags/v${VERSION}.tar.gz" && \
  mkdir -p /app/py-kms /usr/share/licenses/kms && \
  tar -xzf /tmp/py-kms.tar.gz --strip-components=1 -C /app/py-kms && \
  cp /app/py-kms/LICENSE /usr/share/licenses/kms/LICENSE && \
  rm -f /tmp/py-kms.tar.gz

# Build time only: runtime never writes /app/venv. Minimal requirements (no Flask or gunicorn).
RUN echo "*** Installing py-kms requirements ***" && \
  PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir \
    -r /app/py-kms/docker/docker-py3-kms-minimal/requirements.txt && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 1688

VOLUME /config
