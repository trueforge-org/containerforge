FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
ARG TARGETARCH
USER root

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    autoconf \
    automake \
    build-essential \
    bzip2 \
    cargo \
    cargo-c \
    clang \
    cmake \
    libass-dev \
    libbz2-dev \
    libdrm-dev \
    libfontconfig-dev \
    libfreetype-dev \
    libfribidi-dev \
    libharfbuzz-dev \
    libjansson-dev \
    liblzma-dev \
    libmp3lame-dev \
    libnuma-dev \
    libogg-dev \
    libopus-dev \
    libsamplerate0-dev \
    libspeex-dev \
    libssl-dev \
    libtheora-dev \
    libtool \
    libtool-bin \
    libturbojpeg0-dev \
    libva-dev \
    libvorbis-dev \
    libvpx-dev \
    libx264-dev \
    libxml2-dev \
    llvm \
    m4 \
    meson \
    nasm \
    ninja-build \
    patch \
    pkg-config \
    zlib1g-dev

# Ubuntu only packages an older version, so build the release from source.
RUN \
  echo "**** build handbrake cli ****" && \
  mkdir -p /tmp/handbrake && \
  curl -fsSL -o \
    /tmp/handbrake.tar.bz2 \
    "https://github.com/HandBrake/HandBrake/releases/download/${VERSION}/HandBrake-${VERSION}-source.tar.bz2" && \
  tar xjf \
    /tmp/handbrake.tar.bz2 -C \
    /tmp/handbrake --strip-components=1 && \
  cd /tmp/handbrake && \
  export HOME=/tmp/home CARGO_HOME=/tmp/cargo && \
  case "${TARGETARCH}" in \
    amd64) HW_FLAGS="--enable-qsv" ;; \
    *) HW_FLAGS="" ;; \
  esac && \
  ./configure \
    --prefix=/usr \
    --disable-gtk \
    --enable-nvdec \
    --enable-libdovi \
    ${HW_FLAGS} \
    --launch-jobs="$(nproc)" \
    --launch && \
  install -D -m 0755 build/HandBrakeCLI /out/usr/bin/HandBrakeCLI && \
  strip /out/usr/bin/HandBrakeCLI && \
  install -D -m 0644 COPYING /out/usr/share/licenses/handbrake/copyright


FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
USER root

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache \
    XDG_RUNTIME_DIR=/tmp/.XDG

# The package lists stay out of the image, because they are on a temporary mount.
RUN --mount=type=tmpfs,target=/var/lib/apt/lists \
  echo "**** install runtime libraries ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libass9 \
    libdrm2 \
    libmp3lame0 \
    libnuma1 \
    libopus0 \
    libspeex1 \
    libtheoradec2 \
    libtheoraenc2 \
    libturbojpeg0 \
    libva-drm2 \
    libva2 \
    libvorbis0a \
    libvorbisenc2 \
    libvpx12 \
    libx264-165 && \
  apt-get clean

COPY --from=build /out/ /

# The image must contain the version it is tagged with.
RUN HandBrakeCLI --version 2>/dev/null | grep -Fx "HandBrake ${VERSION}"

# add local files
USER apps
COPY --chmod=0755 . /

# volumes
VOLUME /config
VOLUME /storage
VOLUME /output

WORKDIR /config
