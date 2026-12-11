FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

RUN \
  echo "**** add zerotier apt repository ****" && \
  curl -fsSL -o /usr/share/keyrings/zerotier-archive-keyring.asc \
    "https://raw.githubusercontent.com/zerotier/ZeroTierOne/master/doc/contact%40zerotier.com.gpg" && \
  echo "bc3e1dc91a891aab76d730c3683b3b93515fe52cda4f83980c8694fa782fba3c  /usr/share/keyrings/zerotier-archive-keyring.asc" | sha256sum -c - && \
  echo "deb [signed-by=/usr/share/keyrings/zerotier-archive-keyring.asc] https://download.zerotier.com/debian/resolute resolute main" \
    > /etc/apt/sources.list.d/zerotier.list && \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    zstd \
    zerotier-one=1.16.2 && \
  echo "**** fetch ztncui-aio release ****" && \
  case "${TARGETARCH}" in \
    amd64) arch="x86_64" ;; \
    arm64) arch="aarch64" ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  mkdir -p /tmp/ztncui-stage /tmp/ztncui-rootfs /opt/key-networks/ztncui && \
  curl -fL -o \
    /tmp/ztncui-aio.tar.zst \
    "https://github.com/kmahyyg/ztncui-aio/releases/download/v${VERSION}/ztncui-aio-${arch}.tar.zst" && \
  zstd -d -c /tmp/ztncui-aio.tar.zst | tar -x -C /tmp/ztncui-stage && \
  echo "**** unpack the OCI image layers from the release ****" && \
  for layer in $(grep -o '"Layers":\[[^]]*\]' /tmp/ztncui-stage/manifest.json | grep -o 'blobs/sha256/[0-9a-f]*'); do \
    tar -x -C /tmp/ztncui-rootfs -f "/tmp/ztncui-stage/${layer}"; \
  done && \
  cp -a /tmp/ztncui-rootfs/opt/key-networks/ztncui/ztncui /tmp/ztncui-rootfs/opt/key-networks/ztncui/node_modules /opt/key-networks/ztncui/ && \
  cp -a /tmp/ztncui-rootfs/usr/local/bin/argon2g /tmp/ztncui-rootfs/usr/local/bin/minica /tmp/ztncui-rootfs/usr/local/bin/ztmkworld /usr/local/bin/ && \
  echo "**** link state to config ****" && \
  rm -rf /var/lib/zerotier-one /etc/zt-mkworld /opt/key-networks/ztncui/etc && \
  ln -s /config/zerotier-one /var/lib/zerotier-one && \
  ln -s /config/zt-mkworld /etc/zt-mkworld && \
  ln -s /config/ztncui-etc /opt/key-networks/ztncui/etc && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    $HOME/.cache && \
  rm -rf /var/lib/apt/lists/*

# copy local files
USER apps
COPY --chmod=0755 . /

ENV HOME=/config \
    TMPDIR=/tmp

# ports and volumes
EXPOSE 3443
VOLUME /config

WORKDIR /config
