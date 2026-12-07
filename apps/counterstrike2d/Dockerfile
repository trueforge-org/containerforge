
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

# set version label
ARG VERSION
# SHA256 of cs2d_dedicated_linux.zip, cross-checked against the vendor hash published at
# https://www.cs2d.com/hash.php?f=cs2d_dedicated_linux.zip&algo=sha256
ARG CS2D_SHA256="a1b39e1f0aaca1903dc150dd9dfbfe67fcae67a264de56c3de1a7ba3b20ca7b0"
# The dedicated zip ships only the binary. The server also needs sys/, maps/, bots/, logos/ and gfx/ (map transfer)
# from the client zip.
# SHA256 of the upstream-mirrored cs2d_1008_linux.zip, computed locally (the vendor does not publish it).
ARG CS2D_CLIENT_SHA256="0a6d55499ca527e976e227d2a596ab9d5bed016d48593612509a6e2888e45dbd"
ARG TARGETARCH
USER root

RUN \
  echo "**** download cs2d dedicated server ****" && \
  if [ "${TARGETARCH}" != "amd64" ]; then echo "Only linux/amd64 is supported"; exit 1; fi && \
  apt-get update && apt-get install -y --no-install-recommends \
    unzip && \
  mkdir -p \
    /tmp/cs2d/server && \
  curl -fL -o \
    /tmp/cs2d/cs2d_dedicated_linux.zip \
    "https://www.unrealsoftware.de/files_pub/cs2d_dedicated_linux.zip" && \
  echo "${CS2D_SHA256}  /tmp/cs2d/cs2d_dedicated_linux.zip" | sha256sum -c - && \
  unzip -q \
    /tmp/cs2d/cs2d_dedicated_linux.zip \
    -d /tmp/cs2d/server && \
  echo "**** download cs2d game data ****" && \
  curl -fL -o \
    /tmp/cs2d/cs2d_client_linux.zip \
    "https://github.com/ich777/docker-cs2d-server/raw/master/cs/cs2d_1008_linux.zip" && \
  echo "${CS2D_CLIENT_SHA256}  /tmp/cs2d/cs2d_client_linux.zip" | sha256sum -c - && \
  unzip -q \
    /tmp/cs2d/cs2d_client_linux.zip \
    'sys/*' 'maps/*' 'bots/*' 'logos/*' 'gfx/*' \
    -d /tmp/cs2d/server && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/cs2d/cs2d_dedicated_linux.zip \
    /tmp/cs2d/cs2d_client_linux.zip \
    /var/lib/apt/lists/*

# runtime stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
USER root

# environment variables.
ENV HOME=/tmp

COPY --from=build /tmp/cs2d/server/ /app/counterstrike2d/

RUN \
  echo "**** set permissions ****" && \
  chown -R root:root \
    /app/counterstrike2d && \
  chmod -R a+rX \
    /app/counterstrike2d && \
  chmod 0755 \
    /app/counterstrike2d/cs2d_dedicated && \
  echo "**** license ****" && \
  mkdir -p \
    /usr/share/licenses/counterstrike2d && \
  printf '%s\n' \
    "CS2D dedicated server (version ${VERSION})" \
    "Source: https://www.cs2d.com/" \
    "UNVERIFIED: the vendor freeware terms were not read. Add the upstream license file from the zip here if it has one." \
    > /usr/share/licenses/counterstrike2d/NOTICE

# copy files
USER apps
COPY --chmod=0755 . /


# ports and volumes
VOLUME /config
WORKDIR /config
ENTRYPOINT ["/start.sh"]
