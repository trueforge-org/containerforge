
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

ENV \
  HOME=/config \
  PYTHONUNBUFFERED=1

RUN \
  echo "**** download hass-configurator ****" && \
  mkdir -p /tmp/hc /usr/share/licenses/hass-configurator && \
  curl -fsSL -o /tmp/hc/hc.tar.gz \
    "https://files.pythonhosted.org/packages/source/h/hass-configurator/hass_configurator-${VERSION}.tar.gz" && \
  tar xzf /tmp/hc/hc.tar.gz -C /tmp/hc --strip-components=1 && \
  cp /tmp/hc/LICENSE.txt /usr/share/licenses/hass-configurator/ && \
  echo "**** install pip packages ****" && \
  /app/venv/bin/pip install --no-cache-dir /tmp/hc/hc.tar.gz && \
  echo "**** cleanup ****" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  install -d -o apps -g apps /hass-config && \
  rm -rf /tmp/hc /root/.cache

# copy local files
USER apps
COPY --chmod=0755 . /

EXPOSE 3218

VOLUME /config
VOLUME /hass-config

WORKDIR /config
