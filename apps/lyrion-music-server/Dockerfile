FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
    DEBIAN_FRONTEND=noninteractive \
    LC_ALL=C.UTF-8 \
    TMPDIR=/tmp

RUN \
  echo "**** install lyrion music server ${VERSION} ****" && \
  case "${TARGETARCH}" in \
    amd64) deb_arch=amd64 ;; \
    *) echo "unsupported arch ${TARGETARCH}: no verified .deb" >&2; exit 1 ;; \
  esac && \
  deb_url="$(curl -fsSL "https://lyrion.org/downloads/" | grep -oE "https://downloads\.lms-community\.org/[^\"']*lyrionmusicserver_${VERSION}(~[0-9]+)?_${deb_arch}\.deb" | head -1)" && \
  [ -n "${deb_url}" ] || { echo "no .deb found for ${VERSION} ${deb_arch}" >&2; exit 1; } && \
  echo "downloading ${deb_url}" && \
  curl -fsSL -o /tmp/lms.deb "${deb_url}" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    lame \
    opus-tools \
    libgomp1 \
    libatomic1 \
    /tmp/lms.deb && \
  mkdir -p /usr/share/licenses/lyrion-music-server && \
  cp /usr/share/doc/lyrionmusicserver/copyright /usr/share/licenses/lyrion-music-server/copyright && \
  rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 3483/tcp 3483/udp 9000/tcp 9090/tcp

VOLUME /config

WORKDIR /config
