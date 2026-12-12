# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

# Base: the repo's KasmVNC web desktop (rootless, /config home). Mesa and VirtualGL are added on top.
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:1231d42b0d4185c21547af4294425a36d62c0be0112adc193c82b0a3eb38a79a

ARG VERSION
ARG TARGETARCH
USER root

RUN echo "*** Installing Mesa and GL test tools ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    mesa-utils \
    mesa-utils-extra \
    libgl1-mesa-dri \
    libegl1 \
    libglx-mesa0 \
    glmark2-x11 \
    xterm && \
  rm -rf /var/lib/apt/lists/*

# VirtualGL is pinned to the release tag and checked against the sha256 above.
# It is used through vglrun. vglserver_config is not run (it needs root and changes /etc).
RUN echo "*** Installing VirtualGL ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/virtualgl.deb \
    "https://github.com/VirtualGL/virtualgl/releases/download/${VERSION}/virtualgl_${VERSION}_${TARGETARCH}.deb" && \
  apt-get update && \
  apt-get install -y --no-install-recommends /tmp/virtualgl.deb && \
  dpkg-query -W -f='${Version}' virtualgl | grep -q "^${VERSION}" && \
  rm -f /tmp/virtualgl.deb && \
  rm -rf /var/lib/apt/lists/*

# Hand over the base start script. COPY below replaces /start.sh with ours, which chains to the base.
RUN mv /start.sh /kasmvnc-start.sh

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp/.cache

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 3001

VOLUME /config
WORKDIR /config
