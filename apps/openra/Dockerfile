FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# Only amd64 is built here. The AppImage bundles its own runtime libraries, so no apt runtime packages are installed.
RUN \
  echo "**** install openra ${VERSION} ****" && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    *) echo "unsupported arch ${TARGETARCH}: only amd64 is built" >&2; exit 1 ;; \
  esac && \
  mkdir -p /app /tmp/openra && \
  curl -fsSL -o /tmp/openra/OpenRA.AppImage \
    "https://github.com/OpenRA/OpenRA/releases/download/${VERSION}/OpenRA-Red-Alert-x86_64.AppImage" && \
  chmod +x /tmp/openra/OpenRA.AppImage && \
  cd /tmp/openra && \
  ./OpenRA.AppImage --appimage-extract && \
  mv /tmp/openra/squashfs-root /app/openra

RUN \
  echo "**** permissions ****" && \
  mkdir -p /config && \
  chown apps:apps /config && \
  chown -R root:root /app/openra && \
  chmod -R 755 /app/openra && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 1234

VOLUME /config

WORKDIR /app/openra
