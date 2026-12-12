FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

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
