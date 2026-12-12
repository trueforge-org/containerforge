
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

# BLOCKED (plan section 10): Remmina is a GTK client and needs an X display. The display stack (Xvfb plus a VNC or web bridge) is not chosen, and its package names are UNVERIFIED on resolute. Do not build until it is.
ENV \
  HOME=/config \
  XDG_CONFIG_HOME=/config/xdg \
  XDG_CACHE_HOME=/tmp/cache \
  XDG_RUNTIME_DIR=/tmp/runtime

# Pinned to the Ubuntu 26.04 package version (apt pin, plan section 1).
RUN echo "*** Installing Remmina ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    remmina=${VERSION}+dfsg-0ubuntu0.26.04.2 \
    remmina-plugin-rdp \
    remmina-plugin-vnc \
    librsvg2-common \
    xvfb=2:21.1.22-1ubuntu1.3 && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/remmina && \
  cp /usr/share/doc/remmina/copyright /usr/share/licenses/remmina/LICENSE && \
  echo "*** Cleaning Up ***" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

# UNVERIFIED: /usr/share/doc/remmina/copyright is the standard dpkg location; confirm it exists in the package.
# UNVERIFIED: the display stack packages (for example xvfb, x11vnc, novnc) are not listed yet. Add them once section 10 is decided.

USER apps
COPY --chmod=0755 . /

# EXPOSE is left open until the display stack is decided (plan section 4).

VOLUME /config
