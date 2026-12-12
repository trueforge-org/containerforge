# Upstream: galexrt/container-jts3servermod @ 4ecf611 (openjdk:8-jre-buster, tini, entrypoint.sh).
# Adapted: java8 sibling base, tini dropped (start.sh execs java), vendor zip pinned by SHA-256, USER apps.

FROM ghcr.io/trueforge-org/java8:8@sha256:4814692f2ab36290683e26fbeddc8844548ff246ceba777c764b56b06e28ef4b

# VERSION is the wrapper image tag (label only). The vendor zip is unversioned.
ARG VERSION
USER root

ENV JTS3_JAVA_ARGS=-Xmx256M \
  JTS3_LOG=/config/logs/JTS3ServerMod_InstanceManager.cfg

RUN echo "*** Installing JTS3ServerMod ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends curl unzip && \
  mkdir -p /app /defaults && \
  curl -fsSL -o /tmp/jts3servermod.zip \
    "https://www.stefan1200.de/dlrequest.php?file=jts3servermod&type=.zip" && \
  unzip -q /tmp/jts3servermod.zip -d /tmp/jts3servermod-src && \
  mv /tmp/jts3servermod-src/JTS3ServerMod /app/jts3servermod && \
  rm -rf \
    /app/jts3servermod/tools \
    /app/jts3servermod/documents \
    /app/jts3servermod/changelog.txt && \
  find /app/jts3servermod -maxdepth 1 -iname 'readme*' -exec rm -rf {} + && \
  mv /app/jts3servermod/config /defaults/jts3servermod-config && \
  sed -i 's/^bot_connect_forever = 0/bot_connect_forever = 1/' /defaults/jts3servermod-config/server1/JTS3ServerMod_server.cfg && \
  grep -q '^bot_connect_forever = 1' /defaults/jts3servermod-config/server1/JTS3ServerMod_server.cfg && \
  ln -s /config/config /app/jts3servermod/config && \
  chmod -R a+rX /app/jts3servermod /defaults && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME ["/config"]
