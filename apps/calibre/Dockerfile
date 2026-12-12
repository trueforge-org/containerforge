
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
ARG SHA256_X86_64=7627722d7357a35fa5bf5524ea5f9ae2f11a08b46a9ec58d3120aa6412fa700e
ARG SHA256_ARM64=6c4edc6946a2582281a8759e40b156ae22cf53de357acfc5d8c989205a98661b
USER root

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp

RUN echo "*** Installing calibre ***" && \
  case "$TARGETARCH" in \
    amd64) CALIBRE_ARCH=x86_64; CALIBRE_SHA256="${SHA256_X86_64}" ;; \
    arm64) CALIBRE_ARCH=arm64; CALIBRE_SHA256="${SHA256_ARM64}" ;; \
    *) echo "unsupported arch: $TARGETARCH" && exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/calibre.txz \
    "https://github.com/kovidgoyal/calibre/releases/download/v${VERSION}/calibre-${VERSION}-${CALIBRE_ARCH}.txz" && \
  echo "${CALIBRE_SHA256}  /tmp/calibre.txz" | sha256sum -c - && \
  mkdir -p /opt/calibre && \
  tar -xJf /tmp/calibre.txz -C /opt/calibre && \
  /opt/calibre/calibre_postinstall && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/calibre.txz

RUN echo "*** Installing calibre runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libasound2t64 \
    libdbus-1-3 \
    libdrm2 \
    libegl1 \
    libfontconfig1 \
    libgl1 \
    libice6 \
    libnss3 \
    libopengl0 \
    libpulse0 \
    libsm6 \
    libwayland-client0 \
    libwayland-cursor0 \
    libx11-6 \
    libxcb1 \
    libxcb-cursor0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-shape0 \
    libxcb-xinerama0 \
    libxcb-xkb1 \
    libxi6 \
    libxkbcommon0 \
    libxkbcommon-x11-0 && \
  rm -rf /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
# The content server listens on port 8080; healthcheck.sh reads /container-test.yaml
# and probes tcp 8080 + http GET / inside the container.
HEALTHCHECK CMD ["/healthcheck.sh"]
VOLUME /config
