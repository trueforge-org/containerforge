FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
USER root

# Ubuntu only packages an older version, so anope is built from its release tag with the same modules and paths.
RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    gettext \
    libgnutls28-dev \
    libldap-dev \
    libmysqlclient-dev \
    libpcre2-dev \
    libsqlite3-dev && \
  echo "**** build anope ${VERSION} ****" && \
  mkdir -p /src && \
  curl -fsSL "https://github.com/anope/anope/archive/refs/tags/${VERSION}.tar.gz" | \
    tar xz -C /src --strip-components=1 && \
  cd /src/modules && \
  for module in ldap ldap_authentication ldap_oper mysql regex_pcre2 regex_posix sql_authentication sql_log sql_oper sqlite ssl_gnutls; do \
    ln -s "extra/m_${module}.cpp" . || exit 1; \
  done && \
  ln -s extra/stats . && \
  cmake -S /src -B /tmp/build \
    -DCMAKE_BUILD_TYPE=RELEASE \
    -DINSTDIR=/usr \
    -DBIN_DIR=/usr/sbin \
    -DCONF_DIR=/etc/anope \
    -DDB_DIR=/var/lib/anope \
    -DDOC_DIR=/usr/share/doc/anope \
    -DLIB_DIR=/usr/lib/anope \
    -DLOCALE_DIR=/usr/share/anope/locale \
    -DLOGS_DIR=/var/log/anope \
    -DDEFUMASK=022 && \
  cmake --build /tmp/build -j4 && \
  DESTDIR=/out cmake --install /tmp/build && \
  mv /out/usr/sbin/services /out/usr/sbin/anope && \
  cd /out/etc/anope && \
  mv example.conf services.conf && \
  for file in *.example.conf; do mv "${file}" "${file%.example.conf}.conf" || exit 1; done && \
  echo "Welcome to Anope IRC Services" > services.motd && \
  chmod -R u=rwX,go=rX /out && \
  mkdir -p /out/usr/share/licenses/anope && \
  cp /src/docs/COPYING /out/usr/share/licenses/anope/copyright

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

USER root

RUN \
  echo "**** install packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgnutls30t64 \
    libldap2 \
    libmysqlclient24 \
    libpcre2-8-0 \
    libsqlite3-0 && \
  echo "**** config dir ****" && \
  install -d -o apps -g apps /config && \
  echo "**** cleanup ****" && \
  rm -rf \
    /var/lib/apt/lists/* \
    /tmp/*

COPY --from=build /out/ /

ENV HOME=/config

# copy local files
USER apps
COPY --chmod=0755 . /

# no inbound ports: services connect out to the IRC server
VOLUME /config

WORKDIR /config
