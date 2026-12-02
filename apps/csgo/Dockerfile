
# steamcmd is not published as a base image (ghcr.io/trueforge-org/steamcmd:20180105-5build1 is not found).
# Build on the ubuntu base instead and install steamcmd the same way apps/steamcmd does.
FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# UNVERIFIED: this list of 32-bit libs is a candidate set; confirm with ldd on srcds_linux at build time and trim or extend it.
RUN echo "*** Installing steamcmd and 32-bit runtime libraries ***" && \
  dpkg --add-architecture i386 && \
  apt-get update && \
  add-apt-repository -y multiverse && \
  apt-get update && \
  echo steamcmd steam/question select "I AGREE" | debconf-set-selections && \
  echo steamcmd steam/license note '' | debconf-set-selections && \
  apt-get install -y --no-install-recommends \
    steamcmd:i386=0~${VERSION} \
    lib32gcc-s1 \
    lib32stdc++6 \
    lib32z1 && \
  mkdir -p /usr/local/share/steamcmd && \
  ln -sf /usr/games/steamcmd /usr/local/share/steamcmd/steamcmd.sh && \
  mkdir -p /config/serverfiles /config/steamcmd /config/.steam/sdk32 && \
  chown -R apps:apps /config && \
  echo "*** Cleaning Up ***" && \
  rm -rf /var/lib/apt/lists/*

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  GAME_ID=740 \
  GAME_NAME=csgo \
  GAME_PORT=27015 \
  GAME_PARAMS="" \
  VALIDATE=false

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 27015/udp 27015/tcp

VOLUME /config

CMD ["/start.sh"]
