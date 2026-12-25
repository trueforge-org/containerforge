FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

# build variables
ARG VERSION
USER root

ENV YARN_CACHE_FOLDER=/tmp/yarn \
    npm_config_cache=/tmp/npm

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    git && \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src && \
  curl -fL \
    "https://github.com/TheConnMan/docker-hub-rss/archive/${VERSION}.tar.gz" | tar xz -C \
    /tmp/src --strip-components=1 && \
  echo "**** install dependencies ****" && \
  cd /tmp/src && \
  yarn install --frozen-lockfile --production && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/yarn \
    /tmp/npm \
    /var/lib/apt/lists/*

############## runtime stage ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

COPY --from=build --chmod=0755 /tmp/src/ /app/docker-hub-rss/
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/docker-hub-rss/LICENSE

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config

WORKDIR /app/docker-hub-rss
