FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:a610a86223e782a96f89dacd9a8deed1ba720cf60db70c70cdddf871a01c433d

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# title
ENV TITLE=SteamOS
ENV DEBIAN_FRONTEND=noninteractive

# Preserve the base KasmVNC start script before COPY . / overwrites /start.sh
RUN cp -p /start.sh /usr/local/bin/kasmvnc-start.sh && \
    chmod 0755 /usr/local/bin/kasmvnc-start.sh

# Install packages (Ubuntu base image, apt-get — not Arch's pacman).
# The Intel VA-API drivers below are x86-only: they have no installation
# candidate on arm64, so they are added only on amd64.
RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends \
    firefox \
    konsole \
    kate \
    zenity \
    dmidecode \
    libfuse2 \
    mangohud \
    fonts-noto-cjk \
    libpulse0 \
    xdg-user-dirs \
    xwayland \
    libboost1.81 \
    mesa-vdpau-drivers \
    libvdpau1 \
    libgl1 \
    libegl1 \
    libgoogle-perftools4; \
  case "${TARGETARCH}" in \
    amd64) \
      apt-get install -y --no-install-recommends i965-va-driver intel-media-va-driver; \
      ;; \
  esac; \
  rm -rf /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000 3001

VOLUME /config

WORKDIR /config
