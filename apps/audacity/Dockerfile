
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp

RUN echo "*** Installing runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libasound2t64 \
    libatk1.0-0t64 \
    libatk-bridge2.0-0t64 \
    libdbus-1-3 \
    libegl1 \
    libfontconfig1 \
    libgl1 \
    libglx0 \
    libnss3 \
    libopengl0 \
    libportaudio2 \
    libwayland-client0 \
    libwayland-cursor0 \
    libwayland-egl1 \
    libx11-6 \
    libx11-xcb1 \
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
    libxkbcommon0 \
    libxkbcommon-x11-0 \
    xauth \
    xvfb && \
  rm -rf /var/lib/apt/lists/* && \
  echo "*** Installing Audacity ***" && \
  case "$TARGETARCH" in \
    amd64) AUDACITY_ARCH=x86_64 ;; \
    arm64) AUDACITY_ARCH=aarch64 ;; \
    *) echo "unsupported arch: $TARGETARCH" && exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/audacity.AppImage \
    "https://github.com/audacity/audacity/releases/download/Audacity-${VERSION}/audacity-linux-${VERSION}-${AUDACITY_ARCH}.AppImage" && \
  chmod +x /tmp/audacity.AppImage && \
  cd /tmp && /tmp/audacity.AppImage --appimage-extract && \
  mv /tmp/squashfs-root /app/audacity && \
  chown -R apps:apps /app/audacity && chmod -R 755 /app/audacity && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/audacity.AppImage

USER apps
COPY --chmod=0755 . /

VOLUME /config
