FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
