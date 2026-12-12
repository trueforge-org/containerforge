FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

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
