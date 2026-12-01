FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

USER root

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config

# arkmanager shells out to these tools. Not pinned: they are not the app version.
# UNVERIFIED: package names on ubuntu 26.04, and whether the steamcmd base already has some of them (check dpkg -l).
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
  # The instance file install.sh writes sets arkserverroot=/home/apps/ARK and is sourced after /config/.arkmanager.cfg,
  # so it overrides it. Empty it: every setting comes from /config/.arkmanager.cfg, built by start.sh.
  : > /etc/arkmanager/instances/main.cfg && \
  mkdir -p /config && \
  chown -R apps:apps /config && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 7777/udp 7778/udp 27015/udp 27020/tcp

WORKDIR /config
VOLUME /config
