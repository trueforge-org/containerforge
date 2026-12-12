FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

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
