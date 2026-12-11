FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
    DEBIAN_FRONTEND=noninteractive \
    LC_ALL=C.UTF-8 \
    TMPDIR=/tmp

# The .deb URL pattern is confirmed for 9.1.1 (the pinned VERSION in docker-bake.hcl). 9.2.0 returns 404 on this path.
# UNVERIFIED: no vendor checksum yet. Add a sha256 check against a published value before the PR.
# Only amd64 is verified. No arm64 .deb is listed upstream.
RUN \
  echo "**** install lyrion music server ${VERSION} ****" && \
  case "${TARGETARCH}" in \
    amd64) deb_arch=amd64 ;; \
    *) echo "unsupported arch ${TARGETARCH}: no verified .deb" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/lms.deb \
    "https://downloads.lms-community.org/LyrionMusicServer_v${VERSION}/lyrionmusicserver_${VERSION}_${deb_arch}.deb" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    lame \
    opus-tools \
    libgomp1 \
    libatomic1 \
    /tmp/lms.deb

# UNVERIFIED: the .deb's install tree, found by the slimserver.pl entry script. The package's postinst may try to
# create a service user or start a service. Check both in the first build, and do not run them in the image.
RUN \
  echo "**** copy install tree to /app ****" && \
  mkdir -p /app/lyrion-music-server /config && \
  cp -a /usr/share/squeezeboxserver/. /app/lyrion-music-server/ && \
  cp -a /etc/squeezeboxserver/. /app/lyrion-music-server/ && \
  cp -a /usr/sbin/squeezeboxserver-scanner /app/lyrion-music-server/scanner.pl && \
  cp -a /usr/sbin/squeezeboxserver-resized /app/lyrion-music-server/gdresized.pl && \
  cp -a /usr/sbin/squeezeboxserver /app/lyrion-music-server/slimserver.pl && \
  mkdir -p /usr/share/licenses/lyrion-music-server && \
  cp /usr/share/doc/lyrionmusicserver/copyright /usr/share/licenses/lyrion-music-server/copyright && \
  echo "**** cleanup ****" && \
  chown apps:apps /config && \
  chown -R root:root /app && \
  chmod -R 755 /app && \
  rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --start-interval=5s --retries=3 CMD ["/healthcheck.sh"]

EXPOSE 3483/tcp 3483/udp 9000/tcp 9090/tcp

VOLUME /config

WORKDIR /config
