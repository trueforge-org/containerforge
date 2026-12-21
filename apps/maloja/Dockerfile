FROM python:3.12@sha256:6a5147c10864953ec4f0bfb231392018cf6eef451f6226a1355f8009864d4a31

ARG VERSION
ARG TARGETARCH
USER root

# renovate: datasource=github-releases depName=trueforge-org/forgetool
ARG FORGETOOL_VERSION=v4.4.0
RUN curl -fsSL --retry 3 -o /forge-healthcheck \
        "https://github.com/trueforge-org/forgetool/releases/download/${FORGETOOL_VERSION}/forge-healthcheck_${FORGETOOL_VERSION#v}_linux_${TARGETARCH}" \
    && chmod 0755 /forge-healthcheck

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
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --start-interval=5s --retries=3 CMD ["/forge-healthcheck"]

ENV MALOJA_DATA_DIRECTORY=/config \
    MALOJA_SKIP_SETUP=yes

# ports and volumes
EXPOSE 42010
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
