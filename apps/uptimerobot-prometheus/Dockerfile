FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG UPTIMEROBOT_COMMIT=a64c74a3690080b2bfb65c947b050d8a76bef15b

ENV \
  PYTHONUNBUFFERED=1 \
  PYTHONDONTWRITEBYTECODE=1 \
  HOME=/tmp

USER root

# Upstream publishes no releases or tags, so the exporter is pinned to a commit.
RUN echo "*** Installing uptimerobot-prometheus ***" && \
  mkdir -p /app/exporter /usr/share/licenses/uptimerobot-prometheus && \
  curl -fsSL -o /app/exporter/exporter.py \
    "https://raw.githubusercontent.com/lekpamartin/uptimerobot_exporter/${UPTIMEROBOT_COMMIT}/files/exporter.py" && \
  curl -fsSL -o /usr/share/licenses/uptimerobot-prometheus/LICENSE \
    "https://raw.githubusercontent.com/lekpamartin/uptimerobot_exporter/${UPTIMEROBOT_COMMIT}/LICENSE" && \
  /app/venv/bin/pip install --no-cache-dir "requests==2.34.2" && \
  chown -R root:root /app/exporter && chmod -R a+rX /app/exporter && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9705
VOLUME /config
WORKDIR /config
