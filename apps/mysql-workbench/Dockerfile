FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# Oracle publishes an amd64 deb only (arm64 returns 404), so fail fast elsewhere
RUN set -eux; \
  if [ "$TARGETARCH" != "amd64" ]; then \
    echo "mysql-workbench: no ${TARGETARCH} deb from Oracle" >&2; exit 1; \
  fi

RUN set -eux; \
  curl -fsSL -o /tmp/mysql-workbench.deb \
    "https://cdn.mysql.com/Downloads/MySQLGUITools/mysql-workbench-community_${VERSION}-1ubuntu24.04_amd64.deb"

# Oracle builds the deb for Ubuntu 24.04. Libraries that newer releases dropped (libmysqlclient21, libpython3.12t64,
# libzip4t64) come from the 24.04 archive. Its low priority keeps every other package on the release of the base.
RUN printf 'Types: deb\nURIs: http://archive.ubuntu.com/ubuntu\nSuites: noble noble-updates noble-security\nComponents: main universe\nSigned-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg\n' \
    > /etc/apt/sources.list.d/noble.sources && \
  printf 'Package: *\nPin: release n=noble*\nPin-Priority: 100\n' > /etc/apt/preferences.d/noble && \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    /tmp/mysql-workbench.deb \
    xvfb && \
  dpkg -s mysql-workbench-community >/dev/null && \
  rm -f /tmp/mysql-workbench.deb /etc/apt/sources.list.d/noble.sources /etc/apt/preferences.d/noble && \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN mkdir -p /usr/share/licenses/mysql-workbench && \
  cp /usr/share/doc/mysql-workbench-community/copyright /usr/share/licenses/mysql-workbench/LICENSE

ENV HOME=/config \
  XDG_CACHE_HOME=/tmp/.cache

USER apps
COPY --chmod=0755 . /

EXPOSE 3001
VOLUME /config
WORKDIR /config
