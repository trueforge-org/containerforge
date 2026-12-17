# Same published base as apps/steamcmd (ghcr.io/trueforge-org/steamcmd is not published at the bake tag).
FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

# set version label
ARG VERSION
ARG TARGETARCH
# steamcmd apt package version, aligned with apps/steamcmd/docker-bake.hcl VERSION
ARG STEAMCMD_VERSION=20180105-5build1
USER root

RUN \
  echo "**** check architecture ****" && \
  test "${TARGETARCH}" = "amd64" || { echo "amd64 only (Wine based)" >&2; exit 1; } && \
  echo "**** install steamcmd, wine and xvfb ****" && \
  dpkg --add-architecture i386 && \
  apt-get update && \
  add-apt-repository -y multiverse && \
  apt-get update && \
  echo steamcmd steam/question select "I AGREE" | debconf-set-selections && \
  echo steamcmd steam/license note '' | debconf-set-selections && \
  apt-get install -y --no-install-recommends \
    steamcmd:i386=0~${STEAMCMD_VERSION} \
    wine64 \
    xvfb \
    xauth \
    lib32gcc-s1 && \
  ln -sf /usr/games/steamcmd /usr/local/bin/steamcmd && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* && \
  rm -rf /var/lib/apt/lists/*

# steamcmd is installed at /usr/games/steamcmd (start.sh calls it directly).
# The game files go to /config; HOME, caches and the Wine prefix go to /tmp.
ENV SERVER_DIR=/config/serverfiles

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
VOLUME /config

WORKDIR /config

ENTRYPOINT ["/start.sh"]
