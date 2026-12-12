FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS buildstage

# build variables
ARG VERSION
USER root

RUN \
  echo "**** install build packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    unzip && \
  rm -rf /var/lib/apt/lists/*

RUN \
  echo "**** fetch and verify xonotic ${VERSION} ****" && \
  curl -fL -o /tmp/xonotic.zip \
    "https://dl.xonotic.org/xonotic-${VERSION}.zip" && \
  curl -fL -o /tmp/xonotic.sha512 \
    "https://dl.xonotic.org/xonotic-${VERSION}.sha512" && \
  grep " xonotic-${VERSION}.zip\$" /tmp/xonotic.sha512 \
    | awk '{print $1"  /tmp/xonotic.zip"}' > /tmp/xonotic.sha512.one && \
  sha512sum -c /tmp/xonotic.sha512.one && \
  echo "**** extract game files ****" && \
  mkdir -p /app /defaults && \
  unzip -q /tmp/xonotic.zip -d /tmp/xonotic-extract && \
  mv /tmp/xonotic-extract/Xonotic /app/xonotic && \
  chmod +x /app/xonotic/xonotic-linux64-dedicated && \
  echo "**** seed default config ****" && \
  cp /app/xonotic/server/server.cfg /defaults/server.cfg && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/xonotic.zip /tmp/xonotic.sha512 /tmp/xonotic.sha512.one /tmp/xonotic-extract

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
USER root

# add xonotic game files and seed config
COPY --from=buildstage /app/xonotic/ /app/xonotic/
COPY --from=buildstage /defaults/ /defaults/

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 26000/udp

ENV HOME=/config \
    TMPDIR=/tmp

WORKDIR /config
VOLUME /config
