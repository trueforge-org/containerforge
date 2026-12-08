FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TZ=Etc/UTC

# Double Commander is a GTK2 GUI. It runs on a virtual X display (Xvfb), is exposed over VNC
# (x11vnc, localhost only) and is served to the browser through noVNC (websockify).
RUN echo "*** Installing Double Commander ***" && \
  case "$TARGETARCH" in \
    amd64) DC_ARCH=x86_64 ;; \
    arm64) DC_ARCH=aarch64 ;; \
    *) echo "unsupported arch: $TARGETARCH" && exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/doublecmd.tar.xz \
    "https://github.com/doublecmd/doublecmd/releases/download/v${VERSION}/doublecmd-${VERSION}.gtk2.${DC_ARCH}.tar.xz" && \
  mkdir -p /app/doublecommander && \
  tar -xJf /tmp/doublecmd.tar.xz -C /app/doublecommander --strip-components=1 && \
  rm -rf /app/doublecommander/doublecmd.inf /app/doublecommander/settings && \
  chown -R apps:apps /app/doublecommander && chmod -R 755 /app/doublecommander && \
  echo "*** Installing GUI runtime and display stack ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgtk2.0-0t64 \
    xvfb \
    x11vnc \
    novnc \
    websockify && \
  echo "*** Cleaning Up ***" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* && \
  rm -f /tmp/doublecmd.tar.xz

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
