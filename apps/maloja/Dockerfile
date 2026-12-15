FROM python:3.12@sha256:b6c8b3cdda79aab46623f5a2c4a2262cc0f01d430dd5aab7f704c6f39d4bb1ba

ARG VERSION
USER root

RUN set -eux; \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libmagic1 && \
  rm -rf /var/lib/apt/lists/* && \
  mkdir -p /tmp/maloja /app/maloja /usr/share/licenses/maloja && \
  curl -fL -o /tmp/maloja.tar.gz \
    "https://github.com/krateng/maloja/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/maloja.tar.gz -C /tmp/maloja --strip-components=1 && \
  python -m venv /app/maloja/venv && \
  /app/maloja/venv/bin/pip install --requirement /tmp/maloja/requirements.txt && \
  /app/maloja/venv/bin/pip install /tmp/maloja && \
  cp /tmp/maloja/LICENSE /usr/share/licenses/maloja/LICENSE && \
  groupadd -r apps && useradd -r -g apps -d /config -s /bin/sh apps && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /
HEALTHCHECK CMD ["/healthcheck.sh"]

ENV MALOJA_DATA_DIRECTORY=/config \
    MALOJA_SKIP_SETUP=yes

# ports and volumes
EXPOSE 42010
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
