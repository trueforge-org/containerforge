
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# package versions

# environment variables.
ENV HOME=/config

RUN \
  echo "**** install packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    libicu78 \
    iputils-ping && \
  echo "**** install dotnet sdk ****" && \
  mkdir -p /app/dotnet && \
  curl -o /tmp/dotnet-install.sh -L \
    https://dot.net/v1/dotnet-install.sh && \
  chmod +x /tmp/dotnet-install.sh && \
  /tmp/dotnet-install.sh -c 9.0 --install-dir /app/dotnet --runtime dotnet && \
  echo "**** install webgrabplus ****" && \
  WEBGRAB_URL=$(curl -fsL https://webgrabplus.com/download/sw/v${VERSION} | grep -Eo 'https://[^"]+\.gz' | head -n1) && \
  if [ -z "${WEBGRAB_URL}" ]; then echo "no download for WebGrab+ ${VERSION}"; exit 1; fi && \
  mkdir -p \
    /app/wg++ && \
  curl -o /tmp/wg++.tar.gz -L \
    "${WEBGRAB_URL}" && \
  tar xzf \
    /tmp/wg++.tar.gz -C \
    /app/wg++ --strip-components=1 && \
  echo "**** download siteini.pack ****" && \
  mkdir -p /defaults/ini && \
  curl -o \
    /tmp/ini.zip -L \
    https://www.webgrabplus.com/sites/default/files/download/ini/SiteIniPack_current.zip && \
  unzip -q /tmp/ini.zip -d /defaults/ini/ && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/*

# copy files
USER apps
COPY --chmod=0755 . /


# ports and volumes
VOLUME /config
VOLUME /data

WORKDIR /config
