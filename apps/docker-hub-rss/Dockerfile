FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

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
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
