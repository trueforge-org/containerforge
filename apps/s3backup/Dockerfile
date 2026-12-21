FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

USER root

RUN /app/venv/bin/pip install --no-cache-dir "s3cmd==${VERSION}" && \
    /app/venv/bin/s3cmd --version && \
    mkdir -p /usr/share/licenses/s3cmd /data && \
    curl -fsSL "https://raw.githubusercontent.com/s3tools/s3cmd/v${VERSION}/LICENSE" \
      -o /usr/share/licenses/s3cmd/LICENSE && \
    chown -R root:root /app/venv

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

VOLUME /config
WORKDIR /config

CMD ["/start.sh"]
