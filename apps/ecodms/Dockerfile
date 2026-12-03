FROM ghcr.io/trueforge-org/ubuntu:24.04@sha256:fdcc4e24cd12eed53bb1338ab6dd5651f5326bcbb98920aa3e8f0c8f5c9b2458

# set version label
ARG VERSION=26.01-4
ARG TARGETARCH
USER root

# environment settings
ENV DEBIAN_FRONTEND="noninteractive" \
    LD_LIBRARY_PATH="/opt/ecodms/ecodmsserver" \
    PATH="/usr/lib/postgresql/16/bin:${PATH}"

# The vendor repository only publishes noble (Ubuntu 24.04) packages, amd64 only.
# Maintainer scripts are skipped (dpkg-deb -x): they need root, systemd/init, samba and a running PostgreSQL.
RUN \
  echo "**** install packages ****" && \
  apt-get update && \
  apt-get install --no-install-recommends -y \
    libapr1t64 \
    libgcrypt20 \
    libgpg-error0 \
    libidn12 \
    libjbig0 \
    libjpeg8 \
    liblcms2-2 \
    libopenjp2-7 \
    libpng16-16t64 \
    libqt5core5a \
    libqt5gui5t64 \
    libqt5network5t64 \
    libqt5sql5t64 \
    libqt5sql5-psql \
    libqt5widgets5t64 \
    libqt5xml5t64 \
    libssl3t64 \
    libtiff6 \
    libwebpmux3 \
    postgresql-16 \
    postgresql-16-pgvector \
    zlib1g && \
  echo "**** install ecoDMS server ${VERSION} ****" && \
  curl -fsSL -o /tmp/ecodmsserver.deb \
    "https://www.ecodms.de/ecodms_260164/noble/ecodmsserver-${VERSION}_amd64.deb" && \
  echo "cf629936cad0666b52efc2368b44157344b679615421a5a8dec446c570ce8020  /tmp/ecodmsserver.deb" | sha256sum -c - && \
  dpkg-deb -x /tmp/ecodmsserver.deb / && \
  curl -fsSL -o /tmp/vectorizeimage.deb \
    "https://www.ecodms.de/ecodms_260164/noble/postgresql-ecodms-vectorizeimage_1.0-1_amd64.deb" && \
  echo "74dac0ccad41c4988a157970b31332f2446b95412613b0caa892e345a5bcb07a  /tmp/vectorizeimage.deb" | sha256sum -c - && \
  dpkg-deb -x /tmp/vectorizeimage.deb / && \
  echo "**** make the layout read-only-rootfs compatible ****" && \
  rm -rf /etc/init.d/ecodms /var/lib/postgresql/16/main /etc/postgresql/16/main /etc/ssl/private/ssl-cert-snakeoil.key && \
  mkdir -p /usr/share/ecodms/defaults && \
  mv /opt/ecodms/ecodmsserver/ecodms.properties /opt/ecodms/ecodmsserver/ecoDMSLic.elf /usr/share/ecodms/defaults/ && \
  ln -s /config/server/ecodms.properties /opt/ecodms/ecodmsserver/ecodms.properties && \
  ln -s /config/server/ecoDMSLic.elf /opt/ecodms/ecodmsserver/ecoDMSLic.elf && \
  rm -rf /opt/ecodms/contentstore /opt/ecodms/data /opt/ecodms/dupai /opt/ecodms/ecotmp /opt/ecodms/log /opt/ecodms/ocr /opt/ecodms/workdir && \
  ln -s /config/contentstore /opt/ecodms/contentstore && \
  ln -s /config/data /opt/ecodms/data && \
  ln -s /config/dupai /opt/ecodms/dupai && \
  ln -s /tmp/ecotmp /opt/ecodms/ecotmp && \
  ln -s /config/log /opt/ecodms/log && \
  ln -s /config/ocr /opt/ecodms/ocr && \
  ln -s /config/workdir /opt/ecodms/workdir && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/* \
    /var/tmp/*

# add local files
USER apps
COPY --chmod=0755 . /

# Volumes and Ports
WORKDIR /opt/ecodms/ecodmsserver
VOLUME /config
EXPOSE 8080 8180 17001
