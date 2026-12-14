FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TZ=Etc/UTC \
  BIRDNET_MODELPATH=/app/birdnet-go/models \
  LD_LIBRARY_PATH=/app/birdnet-go

# UNVERIFIED: libasound2t64 name on ubuntu 26.04, and whether the base already has tzdata.
RUN set -eu; \
  case "$TARGETARCH" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  echo "*** Installing birdnet-go ${VERSION} ***"; \
  apt-get update; \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    jq \
    libasound2t64 \
    procps \
    tzdata; \
  rm -rf /var/lib/apt/lists/*; \
  curl -fL -o /tmp/birdnet-go.tar.gz \
    "https://github.com/tphakala/birdnet-go/releases/download/${VERSION}/birdnet-go-linux-${TARGETARCH}-${VERSION}.tar.gz"; \
  mkdir -p /app/birdnet-go; \
  tar -xzf /tmp/birdnet-go.tar.gz -C /app/birdnet-go; \
  rm -f /tmp/birdnet-go.tar.gz; \
  curl -fL -o /tmp/birdnet-go.LICENSE "https://raw.githubusercontent.com/tphakala/birdnet-go/${VERSION}/LICENSE"; \
  install -D -m0644 /tmp/birdnet-go.LICENSE /usr/share/licenses/birdnet-go/LICENSE; \
  rm -f /tmp/birdnet-go.LICENSE; \
  mkdir -p /config /data/clips; \
  ln -s /config /home/apps/.config; \
  chown apps:apps /config /data /data/clips

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
VOLUME /data
WORKDIR /config
