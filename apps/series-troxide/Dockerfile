# buildstage
FROM ghcr.io/trueforge-org/ubuntu:24.04@sha256:fdcc4e24cd12eed53bb1338ab6dd5651f5326bcbb98920aa3e8f0c8f5c9b2458 as buildstage
USER root

# Rust installs into $HOME/.cargo/bin; make sure HOME is /root and PATH sees it.
ENV HOME=/root \
    PATH="/root/.cargo/bin:${PATH}"

RUN \
  echo "**** install build deps ****" && \
  apt-get update && \
  apt-get install -y \
    build-essential \
    libgtk-3-dev \
    libssl-dev \
    openssl \
    pkg-config && \
  echo "**** install rust ****" && \
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs > rustup.sh && \
  sh rustup.sh -y

RUN \
  echo "**** build binary ****" && \
  cargo install series-troxide

# runtime
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:18f6b6d26b0cbdda4757c64767cac4e6091e11df303d2b5632458ccc6f6532ea

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# title
ENV TITLE=Series-Troxie

# copy binary from buildstage
COPY --from=buildstage /root/.cargo/bin/series-troxide /usr/bin/series-troxide

# install runtime deps and apply tweaks (needs root)
RUN \
  echo "**** install runtime deps ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgtk-3-0 \
    mesa-vulkan-drivers && \
  echo "**** openbox tweaks ****" && \
  sed -i \
    's|</applications>|  <application title="Series Troxide" type="normal">\n    <maximized>yes</maximized>\n  </application>\n</applications>|' \
    /etc/xdg/openbox/rc.xml && \
  curl -o \
    /usr/share/icons/hicolor/scalable/apps/series-troxide.svg -L \
    "https://raw.githubusercontent.com/MaarifaMaarifa/series-troxide/main/assets/logos/series-troxide.svg" && \
  echo "**** cleanup ****" && \
  apt-get autoclean && \
  rm -rf \
    /var/lib/apt/lists/* \
    /var/tmp/* \
    /tmp/*

# keep the kasmvnc start script under a new name so our start.sh can chain to it (needs root)
RUN mv /start.sh /usr/local/bin/kasmvnc-start.sh

# add local files (root/ defaults land at /, then app context)
USER apps
COPY --chmod=0755 ./root/ /
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000 3001

VOLUME /config

WORKDIR /config
