FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    libdav1d7 \
    libheif1 && \
  echo "**** fetch czkawka cli ****" && \
  case "${TARGETARCH}" in \
    amd64) asset="linux_czkawka_cli_heif_raw_avif_x86_64" ;; \
    arm64) asset="linux_czkawka_cli_heif_raw_avif_arm64" ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o \
    /tmp/czkawka_cli \
    "https://github.com/qarmin/czkawka/releases/download/${VERSION}/${asset}" && \
  mkdir -p /app/czkawka && \
  install -m 0755 /tmp/czkawka_cli /app/czkawka/czkawka_cli && \
  ln -sf /app/czkawka/czkawka_cli /usr/bin/czkawka_cli && \
  echo "**** fetch license ****" && \
  install -d /usr/share/licenses/czkawka && \
  curl -fL -o \
    /usr/share/licenses/czkawka/LICENSE \
    "https://raw.githubusercontent.com/qarmin/czkawka/${VERSION}/LICENSE_MIT_EVERYTHING_OUTSIDE_ANY_CARGO_APP_LIBRARY" && \
  echo "**** cleanup ****" && \
  chown -R apps:apps /app/czkawka && \
  chmod -R 755 /app/czkawka && \
  rm -rf \
    /tmp/* \
    $HOME/.cache && \
  rm -rf /var/lib/apt/lists/*

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache

# copy local files
USER apps
COPY --chmod=0755 . /

VOLUME /config /storage
WORKDIR /config
