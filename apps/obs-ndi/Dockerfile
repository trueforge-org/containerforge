
# UNVERIFIED digest pin: taken from the draft plan for kasmvnc 1.5.2
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:1231d42b0d4185c21547af4294425a36d62c0be0112adc193c82b0a3eb38a79a

ARG VERSION
ARG OBS_VERSION
ARG OBS_PACKAGE_VERSION
ARG DISTROAV_SHA256
ARG TARGETARCH
USER root

# DistroAV publishes an x86_64 deb only
RUN [ "${TARGETARCH}" = "amd64" ] || (echo "obs-ndi is amd64 only" && exit 1)

# Install OBS from apt (pinned, must match OBS_VERSION) and DistroAV from the release deb (sha256 checked).
# The DistroAV deb was built against the noble Qt names (libqt6gui6t64, libqt6widgets6t64), but Ubuntu 26.04
# ships them as libqt6gui6 and libqt6widgets6, so those two dependencies are renamed before install.
RUN echo "*** Installing OBS Studio and DistroAV ***" && \
  test "${OBS_PACKAGE_VERSION%%-*}" = "${OBS_VERSION}" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    "obs-studio=${OBS_PACKAGE_VERSION}" \
    ca-certificates \
    curl && \
  curl -fsSL -o /tmp/distroav.deb \
    "https://github.com/DistroAV/DistroAV/releases/download/${VERSION}/distroav-${VERSION}-x86_64-linux-gnu.deb" && \
  echo "${DISTROAV_SHA256}  /tmp/distroav.deb" | sha256sum -c - && \
  dpkg-deb -R /tmp/distroav.deb /tmp/distroav && \
  sed -i -e 's/libqt6gui6t64 (>= 6.1.2)/libqt6gui6 (>= 6.1.2)/' -e 's/libqt6widgets6t64 (>= 6.1.2)/libqt6widgets6 (>= 6.1.2)/' /tmp/distroav/DEBIAN/control && \
  dpkg-deb -b --root-owner-group /tmp/distroav /tmp/distroav-ubuntu.deb && \
  apt-get install -y --no-install-recommends /tmp/distroav-ubuntu.deb && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/obs-ndi && \
  curl -fsSL -o /usr/share/licenses/obs-ndi/LICENSE \
    "https://raw.githubusercontent.com/DistroAV/DistroAV/${VERSION}/LICENSE" && \
  cp /usr/share/doc/obs-studio/copyright /usr/share/licenses/obs-ndi/OBS-COPYRIGHT && \
  echo "*** Cleaning Up ***" && \
  apt-get clean && \
  rm -rf /tmp/* /var/lib/apt/lists/*

# The base image's start script is replaced by this app's start.sh, which hands off to it
RUN mv /start.sh /kasmvnc-start.sh

ENV \
  HOME=/config \
  QT_QPA_PLATFORM=xcb \
  XDG_CACHE_HOME=/tmp/.cache \
  LIBGL_ALWAYS_SOFTWARE=1

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 3001

VOLUME /config

WORKDIR /config
