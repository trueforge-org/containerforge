# golang 1.22 matches the upstream go.mod (go 1.22.1); golang 1.27 cgo rejects the pinned libheif v1.16.2 binding
FROM golang:1.22-bookworm@sha256:3d699e4d15d0f8f13c9195c0632a16702b8cbdece2955af1c23b37ae5d55a253 AS build

# build variables
ARG VERSION
USER root

ENV GOCACHE=/tmp/go-cache \
    npm_config_cache=/tmp/npm-cache

RUN \
  echo "**** install build packages ****" && \
  echo "deb http://deb.debian.org/debian bookworm-backports main" > /etc/apt/sources.list.d/bookworm-backports.list && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    libde265-dev \
    libwebp-dev \
    libx265-dev \
    nodejs \
    npm \
    pkg-config && \
  # bookworm's libheif-dev is 1.15.1, which lacks the heif_suberror_Encoder_* names that the pinned
  # go-libheif v1.16.2 binding needs; take libheif >= 1.16 from bookworm-backports (1.19.7).
  apt-get install -y --no-install-recommends -t bookworm-backports libheif-dev && \
  echo "**** fetch source code ****" && \
  mkdir -p /src && \
  curl -fL \
    "https://github.com/DenDianUgerah/reubah/archive/${VERSION}.tar.gz" | tar xz -C \
    /src --strip-components=1 && \
  echo "**** build frontend ****" && \
  cd /src/templates && \
  npm install && \
  npm run build && \
  echo "**** build reubah ****" && \
  cd /src && \
  go mod download && \
  CGO_ENABLED=1 go build -o /out/reubah ./cmd/server && \
  cp -r /src/templates /src/static /out/ && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
USER root

ENV HOME=/tmp \
    PORT=8081

# UNVERIFIED: ubuntu 26.04 package names, and whether the full libreoffice set is needed (plan section 4)
# UNVERIFIED: upstream ships openjdk11-jre; not included until its purpose is confirmed
RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    bash \
    curl \
    fonts-liberation \
    libde265-0 \
    libheif1 \
    libreoffice \
    libwebp7 \
    libx265-215 && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

COPY --from=build --chmod=0755 /out/ /app/
COPY --from=build /src/LICENSE /usr/share/licenses/reubah/LICENSE

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8081
VOLUME /config

WORKDIR /app
