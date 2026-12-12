# UNVERIFIED: the plan cited ubuntu digest f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a...; the repo's ubuntu:26.04 siblings use f01a4295... (used here).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH

USER root

# kdenlive is pinned to the Ubuntu archive version; VERSION must match the pin (bake VERSION).
# UNVERIFIED package names: melt, frei0r-plugins, ffmpeg (plan section 4).
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      "kdenlive=4:${VERSION}-0ubuntu1.1" \
      melt \
      frei0r-plugins \
      ffmpeg \
      xvfb \
      openbox \
      x11vnc \
      novnc \
      websockify \
 && mkdir -p /usr/share/licenses/kdenlive \
 && cp /usr/share/doc/kdenlive/copyright /usr/share/licenses/kdenlive/COPYING \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/* /tmp/*

# start.sh runs Xvfb, openbox, x11vnc and websockify (noVNC on 3001), then kdenlive.
ENV HOME=/config \
    TITLE=Kdenlive

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3001
VOLUME /config
