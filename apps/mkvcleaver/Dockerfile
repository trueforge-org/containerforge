# MKVCleaver is a Windows x64 app run under Wine. There is no arm64 build (plan section 1).
# Upstream is the jlesage Alpine GUI base with s6. This image runs as apps on the trueforge Ubuntu base (plan section 3).

FROM jlesage/mkvcleaver:v26.11.2@sha256:b021b93269019be70dc301f626e9aac179be9261eab7c49e4a94cb1caab020b8 AS mkvcleaver-src

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION

USER root
# UNVERIFIED: package names on 26.04 (plan section 4). Pin the Wine version once it is checked.
RUN echo "*** Installing Wine and the GUI stack ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    wine xvfb x11-utils x11vnc novnc websockify fonts-dejavu-core && \
  rm -rf /var/lib/apt/lists/*

# blogs.sapib.ca blocks automated downloads (403) and has no archive snapshot, so the Windows files
# (MKVCleaver, MKVToolNix, MediaInfo, AutoIt) are taken from the upstream jlesage image, pinned by digest (tag v26.11.2).
# That image is built from MKVCleaver 0802, MKVToolNix 33.1.0 and MediaInfo 26.01.
COPY --from=mkvcleaver-src /opt/mkvcleaver /opt/mkvcleaver
COPY --from=mkvcleaver-src /opt/mkvtoolnix /opt/mkvtoolnix
COPY --from=mkvcleaver-src /opt/autoit /opt/autoit

# Wine prefix is ephemeral (/tmp), recreated each start. The choice is open (plan section 9).
ENV HOME=/config \
  WINEPREFIX=/tmp/wine \
  WINEDEBUG=-all \
  DISPLAY=:0 \
  WINEDLLOVERRIDES="mscoree,mshtml="

USER apps
COPY --chmod=0755 . /

EXPOSE 5800 5900
VOLUME /config
CMD ["/start.sh"]
