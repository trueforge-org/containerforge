FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH

USER root

# Desktop stack: Xvfb (virtual X display), openbox (window manager), x11vnc (VNC server
# on localhost only), websockify + novnc (browser client served on port 3000).
RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    novnc \
    openbox \
    websockify \
    x11-xserver-utils \
    x11vnc \
    xfonts-base \
    xvfb && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

ENV HOME=/config \
    TITLE="Ubuntu Openbox"

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3000
VOLUME /config
