FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a

ARG VERSION
ARG STEAMCMD_VERSION

USER root

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config

# Same SteamCMD install as apps/steamcmd (the steamcmd image is not published at its tag). Pinned to STEAMCMD_VERSION, not VERSION.
RUN echo "*** Installing SteamCMD ${STEAMCMD_VERSION} ***" && \
  dpkg --add-architecture i386 && \
  apt-get update && \
  add-apt-repository -y multiverse && \
  apt-get update && \
  echo steamcmd steam/question select "I AGREE" | debconf-set-selections && \
  echo steamcmd steam/license note '' | debconf-set-selections && \
  apt-get install -y --no-install-recommends steamcmd:i386=0~${STEAMCMD_VERSION} && \
  mkdir -p /usr/local/share/steamcmd && \
  ln -sf /usr/games/steamcmd /usr/local/share/steamcmd/steamcmd.sh && \
  rm -rf /var/lib/apt/lists/*

# arkmanager shells out to these tools. Not pinned: they are not the app version.
RUN echo "*** Installing arkmanager runtime deps ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    bzip2 \
    lsof \
    perl-modules \
    rsync \
    libc6-i386 && \
  rm -rf /var/lib/apt/lists/*

# Clone the release tag (no checksum is published for the tag tarball).
# install.sh takes <user> or --me, and refuses --me as root, so pass the runtime user. Upstream v1.6.69
# installs to /usr/local/bin and /etc/arkmanager and installs no sudoers, cron or service files by default.
RUN echo "*** Installing arkmanager ${VERSION} ***" && \
  cd /tmp && \
  git clone --depth 1 --branch "v${VERSION}" https://github.com/arkmanager/ark-server-tools.git ast && \
  cd ast/tools && \
  ./install.sh apps && \
  mkdir -p /usr/share/licenses/arksurvivalevolved && \
  cp /tmp/ast/LICENSE /usr/share/licenses/arksurvivalevolved/LICENSE && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 7777/udp 7778/udp 27015/udp 27020/tcp

WORKDIR /config
VOLUME /config
