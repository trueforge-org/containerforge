
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
# Self-computed: upstream publishes no checksum asset for v9.19.0. These are the sha256 of the release tarballs, computed on download (2026-12-02).
ARG SHA256_X86_64=35c1cbda1a2548aceeb89cb0a4be47a36025b5dc102ac046f7eaf98ba46a452d
ARG SHA256_ARM64=8de5c5d3af3f28e0227e215a27e8d69c14c50a38cc3065b249996997df392a2f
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

# UNVERIFIED: runtime apt libraries. Run ldd on /opt/calibre/calibre-server and /opt/calibre/ebook-convert, then install only what is missing, pinned to 26.04 versions.
# UNVERIFIED: whether calibre_postinstall is needed headless. The upstream linuxserver image runs it.

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
